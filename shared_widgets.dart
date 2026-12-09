import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/ride_models.dart';
import '../theme/app_theme.dart';

class RideRouteMapWidget extends StatelessWidget {
  final MapController? mapController;
  final LatLng center;
  final double zoom;
  final LatLng pickup;
  final LatLng? dropoff;
  final double height;
  final String? helperBadge;
  final void Function(TapPosition, LatLng)? onTap;

  const RideRouteMapWidget({
    super.key,
    this.mapController,
    required this.center,
    this.zoom = 13.5,
    required this.pickup,
    this.dropoff,
    this.height = 230,
    this.helperBadge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: zoom,
              onTap: onTap,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.qenaride.app',
              ),
              if (dropoff != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [pickup, dropoff!],
                      color: AppColors.primaryBlue,
                      strokeWidth: 4.5,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: pickup,
                    width: 44,
                    height: 44,
                    child: const Icon(
                      Icons.my_location,
                      color: AppColors.primaryBlue,
                      size: 32,
                    ),
                  ),
                  if (dropoff != null)
                    Marker(
                      point: dropoff!,
                      width: 46,
                      height: 46,
                      child: const Icon(
                        Icons.location_on,
                        color: AppColors.warmGold,
                        size: 38,
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (helperBadge != null)
            Positioned(
              bottom: 10,
              right: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  helperBadge!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBlue,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CashReceiptCard extends StatefulWidget {
  final RideOrder receipt;
  final VoidCallback onNewRide;
  final Future<void> Function(double rating, String? feedback) onSubmitRating;

  const CashReceiptCard({
    super.key,
    required this.receipt,
    required this.onNewRide,
    required this.onSubmitRating,
  });

  @override
  State<CashReceiptCard> createState() => _CashReceiptCardState();
}

class _CashReceiptCardState extends State<CashReceiptCard> {
  double _rating = 5.0;
  final TextEditingController _feedbackCtrl = TextEditingController();
  bool _submittedRating = false;

  @override
  void initState() {
    super.initState();
    if (widget.receipt.clientRating != null) {
      _rating = widget.receipt.clientRating!;
      _submittedRating = true;
    }
  }

  @override
  void dispose() {
    _feedbackCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.successGreen, width: 2),
          ),
          child: Column(
            children: [
              const Icon(Icons.receipt_long,
                  color: AppColors.successGreen, size: 46),
              const SizedBox(height: 8),
              const Text(
                'إيصال رحلة QenaRide • تم الدفع كاش',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBlue,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'رقم الرحلة: ${widget.receipt.id}',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const Divider(height: 22),
              _row('من:', widget.receipt.pickupAddress),
              _row('إلى:', widget.receipt.dropoffAddress),
              _row('الوسيلة:', widget.receipt.vehicleType),
              _row('المسافة:', '${widget.receipt.distanceKm} كم'),
              _row('طريقة الدفع:', widget.receipt.paymentMethod),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'إجمالي الأجرة المدفوعة:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Text(
                    '${widget.receipt.finalFare.toInt()} ج.م',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.successGreen,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              if (!_submittedRating) ...[
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'قيّم تجربتك مع الكابتن:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Slider(
                  value: _rating,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: '$_rating ★',
                  activeColor: AppColors.warmGold,
                  onChanged: (v) => setState(() => _rating = v),
                ),
                TextField(
                  controller: _feedbackCtrl,
                  decoration: InputDecoration(
                    hintText: 'ملاحظات إضافية (اختياري)',
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      await widget.onSubmitRating(
                        _rating,
                        _feedbackCtrl.text.trim().isEmpty
                            ? null
                            : _feedbackCtrl.text.trim(),
                      );
                      if (mounted) setState(() => _submittedRating = true);
                    },
                    child: const Text('حفظ التقييم'),
                  ),
                ),
              ] else
                Text(
                  'شكراً لتقييمك (${_rating.toStringAsFixed(1)} ★)',
                  style: const TextStyle(
                    color: AppColors.successGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: widget.onNewRide,
                  child: const Text('طلب مشوار جديد'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textMuted, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.left,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
