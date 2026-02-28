import 'package:flutter/foundation.dart';
import '../services/socket_service.dart';

class SocketProvider extends ChangeNotifier {
  final _socketService = SocketService();
  bool _isConnected = false;

  bool get isConnected => _isConnected;
  SocketService get service => _socketService;

  Future<void> connect() async {
    await _socketService.connect();
    _isConnected = _socketService.isConnected;
    debugPrint('[Socket] connect() completed, isConnected=$_isConnected');
    _socketService.socket?.on('connect', (_) {
      _isConnected = true;
      notifyListeners();
    });
    _socketService.socket?.on('disconnect', (_) {
      _isConnected = false;
      notifyListeners();
    });
    notifyListeners();
  }

  void disconnect() {
    _socketService.disconnect();
    _isConnected = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _socketService.disconnect();
    super.dispose();
  }
}
