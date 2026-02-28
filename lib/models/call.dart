import 'enums.dart';
import 'user.dart';

class Call {
  final String id;
  final CallType type;
  final String? conversationId;
  final String initiatorId;
  final User? initiator;
  final CallStatus status;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final DateTime createdAt;
  final List<CallParticipant>? participants;

  Call({
    required this.id,
    required this.type,
    this.conversationId,
    required this.initiatorId,
    this.initiator,
    required this.status,
    this.startedAt,
    this.endedAt,
    required this.createdAt,
    this.participants,
  });

  factory Call.fromJson(Map<String, dynamic> json) {
    return Call(
      id: json['id'] as String,
      type: CallTypeX.fromApi(json['type'] as String),
      conversationId: json['conversationId'] as String?,
      initiatorId: json['initiatorId'] as String,
      initiator:
          json['initiator'] != null ? User.fromJson(json['initiator']) : null,
      status: CallStatusX.fromApi(json['status'] as String),
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'] as String)
          : null,
      endedAt: json['endedAt'] != null
          ? DateTime.parse(json['endedAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      participants: (json['participants'] as List?)
          ?.map((e) => CallParticipant.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toApi(),
      'conversationId': conversationId,
      'initiatorId': initiatorId,
      if (initiator != null) 'initiator': initiator!.toJson(),
      'status': status.toApi(),
      'startedAt': startedAt?.toIso8601String(),
      'endedAt': endedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class CallParticipant {
  final String id;
  final String callId;
  final String userId;
  final User? user;
  final CallParticipantStatus status;
  final DateTime? joinedAt;
  final DateTime? leftAt;

  CallParticipant({
    required this.id,
    required this.callId,
    required this.userId,
    this.user,
    required this.status,
    this.joinedAt,
    this.leftAt,
  });

  factory CallParticipant.fromJson(Map<String, dynamic> json) {
    return CallParticipant(
      id: json['id'] as String,
      callId: json['callId'] as String,
      userId: json['userId'] as String,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      status: CallParticipantStatusX.fromApi(json['status'] as String),
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'] as String)
          : null,
      leftAt: json['leftAt'] != null
          ? DateTime.parse(json['leftAt'] as String)
          : null,
    );
  }
}
