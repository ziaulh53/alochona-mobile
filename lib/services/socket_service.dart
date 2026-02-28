import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/app_config.dart';
import 'storage_service.dart';

class SocketService {
  static final SocketService _instance = SocketService._();
  factory SocketService() => _instance;
  SocketService._();

  io.Socket? _socket;
  final _storage = StorageService();

  bool get isConnected => _socket?.connected ?? false;
  io.Socket? get socket => _socket;

  Future<void> connect() async {
    if (_socket != null && _socket!.connected) return;

    final token = await _storage.getAccessToken();
    if (token == null) return;

    // Dispose existing socket if any
    _socket?.dispose();

    final completer = Completer<void>();

    _socket = io.io(
      AppConfig.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .disableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      debugPrint('Socket connected');
      if (!completer.isCompleted) completer.complete();
    });

    _socket!.onDisconnect((_) {
      debugPrint('Socket disconnected');
    });

    _socket!.onConnectError((data) {
      debugPrint('Socket connect error: $data');
      if (!completer.isCompleted) completer.completeError('Connection failed: $data');
    });

    _socket!.connect();

    // Wait for actual connection (with timeout)
    try {
      await completer.future.timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Socket connection timeout or error: $e');
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  void emit(String event, [dynamic data]) {
    _socket?.emit(event, data);
  }

  void on(String event, Function(dynamic) handler) {
    _socket?.on(event, handler);
  }

  void off(String event) {
    _socket?.off(event);
  }
}
