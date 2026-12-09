import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ride_models.dart';
import 'socket_service.dart';

class RideController extends ChangeNotifier {
  RideController._internal();
  static final RideController instance = RideController._internal();

  static const String _walletKey = 'qenaride_v4_wallet';
  static const String _historyKey = 'qenaride_v4_history';
  static const String _favoritesKey = 'qenaride_v4_favorites';
  static const String _notificationsKey = 'qenaride_v4_notifications';
  static const String _profileNameKey = 'qenaride_v4_profile_name';
  static const String _profilePhoneKey = 'qenaride_v4_profile_phone';
  static const String _gpsAutoKey = 'qenaride_v4_gps_auto';
  static const String _serverUrlKey = 'qenaride_v4_server_url';
  static const String _licensePathKey = 'qenaride_v4_driver_license';

  static const List<QenaLandmark> landmarks = [
    QenaLandmark(
      name: 'منطقة المفارق - نجع حمادي',
      area: 'نجع حمادي',
      coords: LatLng(26.0492, 32.2414),
    ),
    QenaLandmark(
      name: 'محطة قطار نجع حمادي',
      area: 'نجع حمادي',
      coords: LatLng(26.0468, 32.2389),
    ),
    QenaLandmark(
      name: 'مجمع الألومنيوم',
      area: 'نجع حمادي',
      coords: LatLng(25.9985, 32.3120),
    ),
    QenaLandmark(
      name: 'قرية هو',
      area: 'نجع حمادي',
      coords: LatLng(26.0185, 32.2852),
    ),
    QenaLandmark(
      name: 'موقف فرشوط العمومي',
      area: 'فرشوط',
      coords: LatLng(26.0548, 32.1625),
    ),
    QenaLandmark(
      name: 'مدينة أبو تشت',
      area: 'أبو تشت',
      coords: LatLng(26.1154, 32.0942),
    ),
    QenaLandmark(
      name: 'مدينة قنا - ميدان المحطة',
      area: 'قنا',
      coords: LatLng(26.1642, 32.7267),
    ),
    QenaLandmark(
      name: 'مدينة قوص',
      area: 'قوص',
      coords: LatLng(25.9142, 32.7634),
    ),
  ];

  String _userName = 'أحمد الحداد';
  String _userPhone = '01099887766';
  String _serverUrl = '';
  String? _driverLicensePath;
  bool _autoDetectGps = true;
  double _driverWalletBalance = 250.0;
  RideOrder? _activeRide;
  RideOrder? _lastCompletedReceipt;

  final List<RideOrder> _completedHistory = [
    RideOrder(
      id: 'QR-101',
      clientName: 'محمد عادل',
      clientPhone: '01000000001',
      pickupAddress: 'فرشوط',
      pickupCoords: const LatLng(26.0548, 32.1625),
      dropoffAddress: 'محطة نجع حمادي',
      dropoffCoords: const LatLng(26.0468, 32.2389),
      vehicleType: 'عربية',
      distanceKm: 8.4,
      suggestedPrice: 35.0,
      isCashCollected: true,
      clientRating: 5.0,
      status: RideStatus.completed,
    ),
  ];

  final List<FavoritePlace> _favorites = [
    const FavoritePlace(
      id: 'FAV-1',
      title: 'منطقة المفارق',
      subtitle: 'نجع حمادي - نقطة الانطلاق الرئيسية',
      lat: 26.0492,
      lng: 32.2414,
    ),
    const FavoritePlace(
      id: 'FAV-2',
      title: 'مجمع الألومنيوم',
      subtitle: 'نجع حمادي',
      lat: 25.9985,
      lng: 32.3120,
    ),
  ];

  final List<AppNotificationItem> _notifications = [
    AppNotificationItem(
      id: 'NOTIF-1',
      title: 'مرحباً بك في QenaRide',
      body: 'نظام المشاوير الذكية لمركز نجع حمادي وقراها ومراكز قنا جاهز للعمل.',
      isRead: false,
    ),
  ];

  String get userName => _userName;
  String get userPhone => _userPhone;
  String get serverUrl => _serverUrl;
  String? get driverLicensePath => _driverLicensePath;
  bool get autoDetectGps => _autoDetectGps;
  double get driverWalletBalance => _driverWalletBalance;
  RideOrder? get activeRide => _activeRide;
  RideOrder? get lastCompletedReceipt => _lastCompletedReceipt;
  List<RideOrder> get completedHistory => List.unmodifiable(_completedHistory);
  List<FavoritePlace> get favorites => List.unmodifiable(_favorites);
  List<AppNotificationItem> get notifications =>
      List.unmodifiable(_notifications);

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  double get totalCashCollected =>
      _completedHistory.fold(0.0, (sum, item) => sum + item.finalFare);

  Future<void> initFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _userName = prefs.getString(_profileNameKey) ?? _userName;
      _userPhone = prefs.getString(_profilePhoneKey) ?? _userPhone;
      _serverUrl = prefs.getString(_serverUrlKey) ?? _serverUrl;
      _driverLicensePath = prefs.getString(_licensePathKey);
      _autoDetectGps = prefs.getBool(_gpsAutoKey) ?? _autoDetectGps;

      final savedWallet = prefs.getDouble(_walletKey);
      if (savedWallet != null) {
        _driverWalletBalance = savedWallet;
      }

      final historyStr = prefs.getString(_historyKey);
      if (historyStr != null && historyStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(historyStr);
        _completedHistory
          ..clear()
          ..addAll(decoded.map((e) => RideOrder.fromJson(e)));
      }

      final favStr = prefs.getString(_favoritesKey);
      if (favStr != null && favStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(favStr);
        _favorites
          ..clear()
          ..addAll(decoded.map((e) => FavoritePlace.fromJson(e)));
      }

      final notifStr = prefs.getString(_notificationsKey);
      if (notifStr != null && notifStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(notifStr);
        _notifications
          ..clear()
          ..addAll(decoded.map((e) => AppNotificationItem.fromJson(e)));
      }

      if (_serverUrl.isNotEmpty) {
        _connectToSocket(_serverUrl);
      }

      notifyListeners();
    } catch (_) {
      // Safe fallback to defaults
    }
  }

  void _connectToSocket(String url) {
    SocketService.instance.connect(
      url,
      onNewRide: (data) {
        _activeRide = RideOrder.fromJson(data);
        notifyListeners();
      },
      onOfferReceived: (data) {
        if (_activeRide != null && data['rideId'] == _activeRide!.id) {
          final offer = CaptainOffer.fromJson(data['offer']);
          _activeRide!.offers.removeWhere((o) => o.id == offer.id);
          _activeRide!.offers.insert(0, offer);
          notifyListeners();
        }
      },
      onOfferAccepted: (data) {
        if (_activeRide != null && data['rideId'] == _activeRide!.id) {
          _activeRide!.selectedOffer = CaptainOffer.fromJson(data['offer']);
          _activeRide!.status = RideStatus.accepted;
          notifyListeners();
        }
      },
      onStatusUpdated: (data) {
        if (_activeRide != null && data['rideId'] == _activeRide!.id) {
          final statusName = data['status'] as String?;
          if (statusName != null) {
            final parsed = RideStatus.values.firstWhere(
              (e) => e.name == statusName,
              orElse: () => _activeRide!.status,
            );
            updateRideStatus(parsed, fromRemote: true);
          }
        }
      },
    );
  }

  Future<void> _persistAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_profileNameKey, _userName);
      await prefs.setString(_profilePhoneKey, _userPhone);
      await prefs.setString(_serverUrlKey, _serverUrl);
      if (_driverLicensePath != null) {
        await prefs.setString(_licensePathKey, _driverLicensePath!);
      }
      await prefs.setBool(_gpsAutoKey, _autoDetectGps);
      await prefs.setDouble(_walletKey, _driverWalletBalance);
      await prefs.setString(
        _historyKey,
        jsonEncode(_completedHistory.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(
        _favoritesKey,
        jsonEncode(_favorites.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(
        _notificationsKey,
        jsonEncode(_notifications.map((e) => e.toJson()).toList()),
      );
    } catch (_) {
      // Ignore storage write failures
    }
  }

  Future<void> setDriverLicensePath(String path) async {
    _driverLicensePath = path;
    await _persistAll();
    notifyListeners();
  }

  Future<void> updateServerUrl(String url) async {
    _serverUrl = url.trim();
    if (_serverUrl.isNotEmpty) {
      _connectToSocket(_serverUrl);
    } else {
      SocketService.instance.disconnect();
    }
    await _persistAll();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required bool autoGps,
  }) async {
    if (name.trim().isNotEmpty) _userName = name.trim();
    if (phone.trim().isNotEmpty) _userPhone = phone.trim();
    _autoDetectGps = autoGps;
    await _persistAll();
    notifyListeners();
  }

  Future<void> addFavoritePlace({
    required String title,
    required String subtitle,
    required LatLng coords,
  }) async {
    if (title.trim().isEmpty) return;
    _favorites.insert(
      0,
      FavoritePlace(
        id: 'FAV-${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        subtitle: subtitle.trim().isEmpty ? 'موقع محفوظ' : subtitle.trim(),
        lat: coords.latitude,
        lng: coords.longitude,
      ),
    );
    await _persistAll();
    notifyListeners();
  }

  Future<void> removeFavoritePlace(String id) async {
    _favorites.removeWhere((f) => f.id == id);
    await _persistAll();
    notifyListeners();
  }

  Future<void> addNotification(String title, String body) async {
    _notifications.insert(
      0,
      AppNotificationItem(
        id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        isRead: false,
      ),
    );
    await _persistAll();
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    for (final item in _notifications) {
      item.isRead = true;
    }
    await _persistAll();
    notifyListeners();
  }

  double calculateDistanceKm(LatLng start, LatLng end) {
    const distance = Distance();
    final meters = distance.as(LengthUnit.Meter, start, end);
    return double.parse((meters / 1000).clamp(1.0, 120.0).toStringAsFixed(1));
  }

  double estimatePrice(String vehicleType, double distanceKm) {
    switch (vehicleType) {
      case 'توك توك':
        return (10 + distanceKm * 2.5).roundToDouble();
      case 'موتوسيكل':
        return (12 + distanceKm * 3.0).roundToDouble();
      case 'عربية':
      default:
        return (20 + distanceKm * 4.5).roundToDouble();
    }
  }

  RideOrder createRide({
    required String clientName,
    required String clientPhone,
    required String pickupAddress,
    required LatLng pickupCoords,
    required String dropoffAddress,
    required LatLng dropoffCoords,
    required String vehicleType,
    String paymentMethod = 'كاش (نقدي عند الوصول)',
    String notes = '',
  }) {
    final dist = calculateDistanceKm(pickupCoords, dropoffCoords);
    final basePrice = estimatePrice(vehicleType, dist);

    final defaultOffers = <CaptainOffer>[
      CaptainOffer(
        id: 'OFF-1',
        captainName: 'كابتن محمود حسن',
        phone: '01012345678',
        vehicleType: vehicleType,
        plateNumber: 'ص أ ق 4821',
        rating: 4.9,
        etaMinutes: 3,
        price: basePrice,
      ),
      CaptainOffer(
        id: 'OFF-2',
        captainName: 'كابتن سيد أحمد',
        phone: '01123456789',
        vehicleType: vehicleType,
        plateNumber: 'ص أ ق 9150',
        rating: 4.8,
        etaMinutes: 5,
        price: (basePrice - 2).clamp(10, 500).toDouble(),
      ),
    ];

    _lastCompletedReceipt = null;
    _activeRide = RideOrder(
      id: 'QR-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      clientName: clientName,
      clientPhone: clientPhone,
      pickupAddress: pickupAddress,
      pickupCoords: pickupCoords,
      dropoffAddress: dropoffAddress,
      dropoffCoords: dropoffCoords,
      vehicleType: vehicleType,
      paymentMethod: paymentMethod,
      notes: notes,
      distanceKm: dist,
      suggestedPrice: basePrice,
      status: RideStatus.searching,
      offers: defaultOffers,
    );

    SocketService.instance.emitEvent('ride:create', _activeRide!.toJson());

    addNotification(
      'طلب مشوار جديد',
      'تم إرسال طلبك من $pickupAddress إلى $dropoffAddress ($vehicleType).',
    );
    notifyListeners();
    return _activeRide!;
  }

  void submitCaptainOffer({
    required String captainName,
    required String phone,
    required String vehicleType,
    required double price,
    int etaMinutes = 2,
  }) {
    if (_activeRide == null || _activeRide!.status != RideStatus.searching) {
      return;
    }

    final offer = CaptainOffer(
      id: 'OFF-${DateTime.now().millisecondsSinceEpoch}',
      captainName: captainName,
      phone: phone,
      vehicleType: vehicleType,
      plateNumber: 'ص أ ق 7734',
      rating: 5.0,
      etaMinutes: etaMinutes,
      price: price,
    );

    _activeRide!.offers.removeWhere((o) => o.captainName == captainName);
    _activeRide!.offers.insert(0, offer);

    SocketService.instance.emitEvent('ride:offer', {
      'rideId': _activeRide!.id,
      'offer': offer.toJson(),
    });

    notifyListeners();
  }

  void acceptOffer(CaptainOffer offer) {
    if (_activeRide == null) return;
    _activeRide!.selectedOffer = offer;
    _activeRide!.status = RideStatus.accepted;

    SocketService.instance.emitEvent('ride:accept_offer', {
      'rideId': _activeRide!.id,
      'offer': offer.toJson(),
    });

    addNotification(
      'تم قبول عرض الكابتن',
      'تم تأكيد المشوار مع ${offer.captainName} بأجرة ${offer.price.toInt()} ج.م كاش.',
    );
    notifyListeners();
  }

  void clearLastReceipt() {
    _lastCompletedReceipt = null;
    notifyListeners();
  }

  Future<void> rateLastCompletedRide({
    required double rating,
    String? feedback,
  }) async {
    if (_lastCompletedReceipt == null) return;
    _lastCompletedReceipt!.clientRating = rating;
    _lastCompletedReceipt!.clientFeedback = feedback;

    final idx = _completedHistory
        .indexWhere((r) => r.id == _lastCompletedReceipt!.id);
    if (idx != -1) {
      _completedHistory[idx].clientRating = rating;
      _completedHistory[idx].clientFeedback = feedback;
    }

    await _persistAll();
    notifyListeners();
  }

  Future<void> updateRideStatus(
    RideStatus newStatus, {
    bool fromRemote = false,
  }) async {
    if (_activeRide == null) return;
    final rideId = _activeRide!.id;
    _activeRide!.status = newStatus;

    if (!fromRemote) {
      SocketService.instance.emitEvent('ride:status', {
        'rideId': rideId,
        'status': newStatus.name,
      });
    }

    if (newStatus == RideStatus.completed) {
      _activeRide!.isCashCollected = true;
      final fare = _activeRide!.finalFare;
      _driverWalletBalance += fare;
      _lastCompletedReceipt = _activeRide;
      _completedHistory.insert(0, _activeRide!);
      _activeRide = null;
      await addNotification(
        'تم إتمام المشوار وتحصيل الكاش',
        'تم تحصيل ${fare.toInt()} ج.م كاش وإضافتها إلى محفظة الكابتن.',
      );
      await _persistAll();
    } else if (newStatus == RideStatus.cancelled) {
      _activeRide = null;
    }

    notifyListeners();
  }
}
