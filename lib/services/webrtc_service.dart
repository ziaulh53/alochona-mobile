import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../config/app_config.dart';

class PeerInfo {
  final String socketId;
  final String userId;
  final String userName;
  final RTCPeerConnection connection;
  MediaStream? remoteStream;

  PeerInfo({
    required this.socketId,
    required this.userId,
    required this.userName,
    required this.connection,
    this.remoteStream,
  });
}

typedef OnRemoteStream = void Function(String socketId, String userId, String userName, MediaStream stream);
typedef OnIceCandidate = void Function(String targetSocketId, Map<String, dynamic> signalData);
typedef OnPeerRemoved = void Function(String socketId);

class WebRTCService {
  final Map<String, PeerInfo> _peers = {};
  MediaStream? _localStream;
  bool _isMicMuted = false;
  bool _isCameraOff = false;

  OnRemoteStream? onRemoteStream;
  OnIceCandidate? onIceCandidate;
  OnPeerRemoved? onPeerRemoved;

  Map<String, PeerInfo> get peers => Map.unmodifiable(_peers);
  MediaStream? get localStream => _localStream;
  bool get isMicMuted => _isMicMuted;
  bool get isCameraOff => _isCameraOff;

  final Map<String, dynamic> _iceConfig = {
    'iceServers': AppConfig.iceServers.map((s) => {'urls': s['urls']}).toList(),
  };

  Future<MediaStream> initLocalStream({bool video = true, bool audio = true}) async {
    _localStream = await navigator.mediaDevices.getUserMedia({
      'audio': audio,
      'video': video ? {'facingMode': 'user'} : false,
    });
    return _localStream!;
  }

  Future<RTCPeerConnection> _createPeer(String socketId, String userId, String userName) async {
    if (_peers.containsKey(socketId)) {
      return _peers[socketId]!.connection;
    }

    final pc = await createPeerConnection(_iceConfig);

    // Add local tracks
    if (_localStream != null) {
      for (final track in _localStream!.getTracks()) {
        await pc.addTrack(track, _localStream!);
      }
    }

    pc.onIceCandidate = (candidate) {
      onIceCandidate?.call(socketId, {
        'type': 'ice-candidate',
        'candidate': candidate.toMap(),
      });
    };

    pc.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        _peers[socketId]?.remoteStream = event.streams[0];
        onRemoteStream?.call(socketId, userId, userName, event.streams[0]);
      }
    };

    pc.onConnectionState = (state) {
      debugPrint('Peer $socketId connection state: $state');
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          state == RTCPeerConnectionState.RTCPeerConnectionStateDisconnected) {
        removePeer(socketId);
      }
    };

    _peers[socketId] = PeerInfo(
      socketId: socketId,
      userId: userId,
      userName: userName,
      connection: pc,
    );

    return pc;
  }

  Future<Map<String, dynamic>> createOffer(String socketId, String userId, String userName) async {
    final pc = await _createPeer(socketId, userId, userName);
    final offer = await pc.createOffer();
    await pc.setLocalDescription(offer);
    return {
      'type': 'offer',
      'sdp': offer.toMap(),
    };
  }

  Future<Map<String, dynamic>> handleOffer(
    String socketId,
    String userId,
    String userName,
    Map<String, dynamic> offer,
  ) async {
    final pc = await _createPeer(socketId, userId, userName);
    final sdp = offer['sdp'] is Map ? offer['sdp'] : offer;
    await pc.setRemoteDescription(
      RTCSessionDescription(sdp['sdp'], sdp['type']),
    );
    final answer = await pc.createAnswer();
    await pc.setLocalDescription(answer);
    return {
      'type': 'answer',
      'sdp': answer.toMap(),
    };
  }

  Future<void> handleAnswer(String socketId, Map<String, dynamic> answer) async {
    final pc = _peers[socketId]?.connection;
    if (pc != null) {
      final sdp = answer['sdp'] is Map ? answer['sdp'] : answer;
      await pc.setRemoteDescription(
        RTCSessionDescription(sdp['sdp'], sdp['type']),
      );
    }
  }

  Future<void> handleIceCandidate(String socketId, Map<String, dynamic> candidate) async {
    final pc = _peers[socketId]?.connection;
    if (pc != null) {
      final c = candidate['candidate'] is Map ? candidate['candidate'] : candidate;
      await pc.addCandidate(
        RTCIceCandidate(c['candidate'], c['sdpMid'], c['sdpMLineIndex']),
      );
    }
  }

  void toggleMic() {
    if (_localStream == null) return;
    _isMicMuted = !_isMicMuted;
    for (final track in _localStream!.getAudioTracks()) {
      track.enabled = !_isMicMuted;
    }
  }

  void toggleCamera() {
    if (_localStream == null) return;
    _isCameraOff = !_isCameraOff;
    for (final track in _localStream!.getVideoTracks()) {
      track.enabled = !_isCameraOff;
    }
  }

  Future<void> switchCamera() async {
    if (_localStream == null) return;
    final videoTracks = _localStream!.getVideoTracks();
    if (videoTracks.isNotEmpty) {
      await Helper.switchCamera(videoTracks.first);
    }
  }

  void removePeer(String socketId) {
    final peer = _peers.remove(socketId);
    if (peer != null) {
      peer.connection.close();
      peer.remoteStream?.dispose();
      onPeerRemoved?.call(socketId);
    }
  }

  Future<void> disposeAll() async {
    for (final peer in _peers.values) {
      await peer.connection.close();
      peer.remoteStream?.dispose();
    }
    _peers.clear();

    if (_localStream != null) {
      for (final track in _localStream!.getTracks()) {
        await track.stop();
      }
      await _localStream!.dispose();
      _localStream = null;
    }

    _isMicMuted = false;
    _isCameraOff = false;
  }
}
