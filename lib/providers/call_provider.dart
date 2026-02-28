import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../models/call.dart';
import '../services/call_service.dart';
import '../services/socket_service.dart';
import '../services/webrtc_service.dart';
import '../services/api_service.dart';

enum ActiveCallState { idle, ringing, inCall }

class CallProvider extends ChangeNotifier {
  final _callService = CallService();
  final _socket = SocketService();
  final _webrtc = WebRTCService();

  List<Call> _calls = [];
  bool _isLoading = false;
  String? _error;

  // Active call state
  ActiveCallState _activeCallState = ActiveCallState.idle;
  Call? _activeCall;
  Call? _incomingCall;
  RTCVideoRenderer? _localRenderer;
  final Map<String, RTCVideoRenderer> _remoteRenderers = {};

  List<Call> get calls => _calls;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ActiveCallState get activeCallState => _activeCallState;
  Call? get activeCall => _activeCall;
  Call? get incomingCall => _incomingCall;
  RTCVideoRenderer? get localRenderer => _localRenderer;
  Map<String, RTCVideoRenderer> get remoteRenderers => Map.unmodifiable(_remoteRenderers);
  bool get isMicMuted => _webrtc.isMicMuted;
  bool get isCameraOff => _webrtc.isCameraOff;

  Future<void> loadCalls() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _calls = await _callService.getCalls();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load call history';
    }

    _isLoading = false;
    notifyListeners();
  }

  void setupSocketListeners() {
    _socket.on('call:incoming', (data) {
      _incomingCall = Call.fromJson(Map<String, dynamic>.from(data));
      notifyListeners();
    });

    _socket.on('call:accepted', (data) async {
      final socketId = data['socketId'] as String;
      final userId = data['userId'] as String;
      final userName = data['userName'] as String;

      _activeCallState = ActiveCallState.inCall;
      notifyListeners();

      // Create offer to the accepted user
      final offer = await _webrtc.createOffer(socketId, userId, userName);
      _socket.emit('call:signal', {
        'callId': _activeCall?.id,
        'targetSocketId': socketId,
        'signalData': offer,
      });
    });

    _socket.on('call:declined', (data) {
      notifyListeners();
    });

    _socket.on('call:signal', (data) async {
      final fromSocketId = data['fromSocketId'] as String;
      final fromUserId = data['fromUserId'] as String;
      final signalData = Map<String, dynamic>.from(data['signalData']);

      switch (signalData['type']) {
        case 'offer':
          final answer = await _webrtc.handleOffer(
            fromSocketId, fromUserId, '', signalData,
          );
          _socket.emit('call:signal', {
            'callId': _activeCall?.id ?? data['callId'],
            'targetSocketId': fromSocketId,
            'signalData': answer,
          });
          break;
        case 'answer':
          await _webrtc.handleAnswer(fromSocketId, signalData);
          break;
        case 'ice-candidate':
          await _webrtc.handleIceCandidate(fromSocketId, signalData);
          break;
      }
    });

    _socket.on('call:ended', (data) {
      endCallCleanup();
    });
  }

  void removeSocketListeners() {
    _socket.off('call:incoming');
    _socket.off('call:accepted');
    _socket.off('call:declined');
    _socket.off('call:signal');
    _socket.off('call:ended');
  }

  Future<void> initiateCall(String conversationId, List<String> targetUserIds) async {
    // Init local media
    _localRenderer = RTCVideoRenderer();
    await _localRenderer!.initialize();
    final localStream = await _webrtc.initLocalStream();
    _localRenderer!.srcObject = localStream;

    _webrtc.onRemoteStream = (socketId, userId, userName, stream) async {
      final renderer = RTCVideoRenderer();
      await renderer.initialize();
      renderer.srcObject = stream;
      _remoteRenderers[socketId] = renderer;
      notifyListeners();
    };

    _webrtc.onIceCandidate = (targetSocketId, signalData) {
      _socket.emit('call:signal', {
        'callId': _activeCall?.id,
        'targetSocketId': targetSocketId,
        'signalData': signalData,
      });
    };

    _socket.emit('call:initiate', {
      'conversationId': conversationId,
      'type': 'PRIVATE',
      'targetUserIds': targetUserIds,
    });

    _activeCallState = ActiveCallState.ringing;
    notifyListeners();
  }

  Future<void> acceptCall(String callId) async {
    // Init local media
    _localRenderer = RTCVideoRenderer();
    await _localRenderer!.initialize();
    final localStream = await _webrtc.initLocalStream();
    _localRenderer!.srcObject = localStream;

    _webrtc.onRemoteStream = (socketId, userId, userName, stream) async {
      final renderer = RTCVideoRenderer();
      await renderer.initialize();
      renderer.srcObject = stream;
      _remoteRenderers[socketId] = renderer;
      notifyListeners();
    };

    _webrtc.onIceCandidate = (targetSocketId, signalData) {
      _socket.emit('call:signal', {
        'callId': callId,
        'targetSocketId': targetSocketId,
        'signalData': signalData,
      });
    };

    _activeCall = _incomingCall;
    _incomingCall = null;
    _activeCallState = ActiveCallState.inCall;
    notifyListeners();

    _socket.emit('call:accept', {'callId': callId});
  }

  void declineCall(String callId) {
    _socket.emit('call:decline', {'callId': callId});
    _incomingCall = null;
    notifyListeners();
  }

  void endCall() {
    if (_activeCall != null) {
      _socket.emit('call:end', {'callId': _activeCall!.id});
    }
    endCallCleanup();
  }

  void toggleMic() {
    _webrtc.toggleMic();
    notifyListeners();
  }

  void toggleCamera() {
    _webrtc.toggleCamera();
    notifyListeners();
  }

  Future<void> switchCamera() async {
    await _webrtc.switchCamera();
  }

  Future<void> endCallCleanup() async {
    for (final renderer in _remoteRenderers.values) {
      await renderer.dispose();
    }
    _remoteRenderers.clear();

    await _localRenderer?.dispose();
    _localRenderer = null;

    await _webrtc.disposeAll();

    _activeCall = null;
    _incomingCall = null;
    _activeCallState = ActiveCallState.idle;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
