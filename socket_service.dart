import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketService {
  SocketService._internal();
  static final SocketService instance = SocketService._internal();

  io.Socket? _socket;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  void connect(
    String serverUrl, {
    void Function(Map<String, dynamic>)? onNewRide,
    void Function(Map<String, dynamic>)? onOfferReceived,
    void Function(Map<String, dynamic>)? onOfferAccepted,
    void Function(Map<String, dynamic>)? onStatusUpdated,
  }) {
    if (serverUrl.trim().isEmpty) return;

    try {
      _socket?.dispose();
      _socket = io.io(
        serverUrl.trim(),
        io.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .build(),
      );

      _socket?.onConnect((_) {
        _isConnected = true;
        debugPrint('Socket connected to $serverUrl');
      });

      _socket?.onDisconnect((_) {
        _isConnected = false;
      });

      _socket?.on('ride:new', (data) {
        if (data is Map) {
          onNewRide?.call(Map<String, dynamic>.from(data));
        }
      });

      _socket?.on('ride:offer_received', (data) {
        if (data is Map) {
          onOfferReceived?.call(Map<String, dynamic>.from(data));
        }
      });

      _socket?.on('ride:offer_accepted', (data) {
        if (data is Map) {
          onOfferAccepted?.call(Map<String, dynamic>.from(data));
        }
      });

      _socket?.on('ride:status_updated', (data) {
        if (data is Map) {
          onStatusUpdated?.call(Map<String, dynamic>.from(data));
        }
      });

      _socket?.connect();
    } catch (e) {
      _isConnected = false;
      debugPrint('Socket connection error: $e');
    }
  }

  void emitEvent(String event, Map<String, dynamic> payload) {
    if (_socket != null && _isConnected) {
      _socket!.emit(event, payload);
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _isConnected = false;
  }
}
