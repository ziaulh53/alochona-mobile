import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../models/meeting.dart';
import '../services/socket_service.dart';
import '../services/webrtc_service.dart';

enum MeetingRoomState { idle, joining, waitingForAdmission, admitted, rejected, inRoom }

class RemotePeer {
  final String socketId;
  final String userId;
  final String userName;
  final RTCVideoRenderer renderer;

  RemotePeer({
    required this.socketId,
    required this.userId,
    required this.userName,
    required this.renderer,
  });
}

class MeetingRoomProvider extends ChangeNotifier {
  final _socket = SocketService();
  final _webrtc = WebRTCService();

  MeetingRoomState _state = MeetingRoomState.idle;
  String? _meetingCode;
  final List<MeetingMessage> _chatMessages = [];
  final List<Map<String, dynamic>> _admitRequests = [];
  final Map<String, RemotePeer> _remotePeers = {};
  RTCVideoRenderer? _localRenderer;
  bool _isHost = false;

  MeetingRoomState get state => _state;
  String? get meetingCode => _meetingCode;
  List<MeetingMessage> get chatMessages => List.unmodifiable(_chatMessages);
  List<Map<String, dynamic>> get admitRequests => List.unmodifiable(_admitRequests);
  Map<String, RemotePeer> get remotePeers => Map.unmodifiable(_remotePeers);
  RTCVideoRenderer? get localRenderer => _localRenderer;
  bool get isHost => _isHost;
  bool get isMicMuted => _webrtc.isMicMuted;
  bool get isCameraOff => _webrtc.isCameraOff;

  Future<void> joinWaitingRoom(String meetingCode, {bool isHost = false}) async {
    _meetingCode = meetingCode;
    _isHost = isHost;
    _state = MeetingRoomState.joining;
    notifyListeners();

    debugPrint('[Meeting] joinWaitingRoom: code=$meetingCode, isHost=$isHost, socketConnected=${_socket.isConnected}');
    _setupSocketListeners();
    _socket.emit('meeting:joinWaitingRoom', {'meetingCode': meetingCode});
  }

  void _setupSocketListeners() {
    _socket.on('meeting:waitingForAdmission', (_) {
      debugPrint('[Meeting] waitingForAdmission received');
      _state = MeetingRoomState.waitingForAdmission;
      notifyListeners();
    });

    _socket.on('meeting:admitted', (_) {
      debugPrint('[Meeting] admitted received');
      _state = MeetingRoomState.admitted;
      notifyListeners();
    });

    _socket.on('meeting:rejected', (_) {
      debugPrint('[Meeting] rejected received');
      _state = MeetingRoomState.rejected;
      notifyListeners();
    });

    _socket.on('meeting:admitRequest', (data) {
      debugPrint('[Meeting] admitRequest received: $data');
      _admitRequests.add(Map<String, dynamic>.from(data));
      notifyListeners();
    });

    _socket.on('meeting:error', (data) {
      debugPrint('[Meeting] error received: $data');
    });

    _socket.on('meeting:existingPeers', (data) async {
      final peers = (data['peers'] as List?) ?? [];
      debugPrint('[Meeting] existingPeers received: ${peers.length} peers');
      for (final peer in peers) {
        final socketId = peer['socketId'] as String;
        final userId = peer['userId'] as String;
        final userName = peer['userName'] as String;
        debugPrint('[Meeting] Creating offer for peer: $userName ($socketId)');

        try {
          final offer = await _webrtc.createOffer(socketId, userId, userName);
          debugPrint('[Meeting] Offer created, sending signal to $socketId');
          _socket.emit('meeting:signal', {
            'meetingCode': _meetingCode,
            'targetSocketId': socketId,
            'signalData': offer,
          });
        } catch (e) {
          debugPrint('[Meeting] Error creating offer: $e');
        }
      }
    });

    _socket.on('meeting:userJoined', (data) {
      debugPrint('[Meeting] User joined: ${data['userName']} (socket: ${data['socketId']})');
    });

    _socket.on('meeting:userLeft', (data) {
      final socketId = data['socketId'] as String;
      debugPrint('[Meeting] User left: $socketId');
      _webrtc.removePeer(socketId);
      final peer = _remotePeers.remove(socketId);
      peer?.renderer.dispose();
      notifyListeners();
    });

    _socket.on('meeting:signal', (data) async {
      final fromSocketId = data['fromSocketId'] as String;
      final fromUserId = data['fromUserId'] as String;
      final fromUserName = data['fromUserName'] as String;
      final signalData = Map<String, dynamic>.from(data['signalData']);
      debugPrint('[Meeting] Signal received from $fromUserName: type=${signalData['type']}');

      try {
        switch (signalData['type']) {
          case 'offer':
            final answer = await _webrtc.handleOffer(
              fromSocketId, fromUserId, fromUserName, signalData,
            );
            debugPrint('[Meeting] Answer created, sending to $fromSocketId');
            _socket.emit('meeting:signal', {
              'meetingCode': _meetingCode,
              'targetSocketId': fromSocketId,
              'signalData': answer,
            });
            break;
          case 'answer':
            debugPrint('[Meeting] Handling answer from $fromSocketId');
            await _webrtc.handleAnswer(fromSocketId, signalData);
            break;
          case 'ice-candidate':
            await _webrtc.handleIceCandidate(fromSocketId, signalData);
            break;
        }
      } catch (e) {
        debugPrint('[Meeting] Error handling signal: $e');
      }
    });

    _socket.on('meeting:chatMessage', (data) {
      _chatMessages.add(MeetingMessage.fromJson(Map<String, dynamic>.from(data)));
      notifyListeners();
    });

    _socket.on('meeting:ended', (_) {
      _state = MeetingRoomState.idle;
      notifyListeners();
      cleanup();
    });
  }

  Future<void> enterRoom() async {
    // Initialize local media
    _localRenderer = RTCVideoRenderer();
    await _localRenderer!.initialize();
    final localStream = await _webrtc.initLocalStream();
    _localRenderer!.srcObject = localStream;

    // Setup WebRTC callbacks
    _webrtc.onRemoteStream = (socketId, userId, userName, stream) async {
      debugPrint('[Meeting] Remote stream received from $userName ($socketId), tracks: ${stream.getTracks().length}');
      final renderer = RTCVideoRenderer();
      await renderer.initialize();
      renderer.srcObject = stream;
      _remotePeers[socketId] = RemotePeer(
        socketId: socketId,
        userId: userId,
        userName: userName,
        renderer: renderer,
      );
      notifyListeners();
    };

    _webrtc.onIceCandidate = (targetSocketId, signalData) {
      _socket.emit('meeting:signal', {
        'meetingCode': _meetingCode,
        'targetSocketId': targetSocketId,
        'signalData': signalData,
      });
    };

    _webrtc.onPeerRemoved = (socketId) {
      final peer = _remotePeers.remove(socketId);
      peer?.renderer.dispose();
      notifyListeners();
    };

    // Join the room
    _socket.emit('meeting:joinRoom', {'meetingCode': _meetingCode});
    _state = MeetingRoomState.inRoom;
    notifyListeners();
  }

  void respondToAdmitRequest(String userId, bool admitted) {
    _socket.emit('meeting:admitResponse', {
      'meetingCode': _meetingCode,
      'targetUserId': userId,
      'admitted': admitted,
    });
    _admitRequests.removeWhere((r) => r['userId'] == userId);
    notifyListeners();
  }

  void sendChatMessage(String content) {
    _socket.emit('meeting:chatMessage', {
      'meetingCode': _meetingCode,
      'content': content,
    });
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

  void leaveRoom() {
    _socket.emit('meeting:leaveRoom', {'meetingCode': _meetingCode});
    cleanup();
  }

  void endMeeting() {
    _socket.emit('meeting:end', {'meetingCode': _meetingCode});
    cleanup();
  }

  Future<void> cleanup() async {
    _socket.off('meeting:waitingForAdmission');
    _socket.off('meeting:admitted');
    _socket.off('meeting:rejected');
    _socket.off('meeting:admitRequest');
    _socket.off('meeting:existingPeers');
    _socket.off('meeting:userJoined');
    _socket.off('meeting:userLeft');
    _socket.off('meeting:signal');
    _socket.off('meeting:chatMessage');
    _socket.off('meeting:ended');

    for (final peer in _remotePeers.values) {
      await peer.renderer.dispose();
    }
    _remotePeers.clear();

    await _localRenderer?.dispose();
    _localRenderer = null;

    await _webrtc.disposeAll();

    _chatMessages.clear();
    _admitRequests.clear();
    _state = MeetingRoomState.idle;
    _meetingCode = null;
    _isHost = false;
    notifyListeners();
  }

  @override
  void dispose() {
    cleanup();
    super.dispose();
  }
}
