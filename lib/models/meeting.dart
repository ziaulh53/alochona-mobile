import 'enums.dart';
import 'user.dart';

class Meeting {
  final String id;
  final String code;
  final String? title;
  final String hostId;
  final User? host;
  final MeetingStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? endedAt;
  final List<MeetingParticipant>? participants;
  final List<MeetingMessage>? messages;

  Meeting({
    required this.id,
    required this.code,
    this.title,
    required this.hostId,
    this.host,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.endedAt,
    this.participants,
    this.messages,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) {
    return Meeting(
      id: json['id'] as String,
      code: json['code'] as String,
      title: json['title'] as String?,
      hostId: json['hostId'] as String,
      host: json['host'] != null ? User.fromJson(json['host']) : null,
      status: MeetingStatusX.fromApi(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      endedAt: json['endedAt'] != null
          ? DateTime.parse(json['endedAt'] as String)
          : null,
      participants: (json['participants'] as List?)
          ?.map((e) => MeetingParticipant.fromJson(e))
          .toList(),
      messages: (json['messages'] as List?)
          ?.map((e) => MeetingMessage.fromJson(e))
          .toList(),
    );
  }
}

class MeetingParticipant {
  final String id;
  final String meetingId;
  final String userId;
  final User? user;
  final ParticipantRole role;
  final ParticipantStatus status;
  final DateTime? joinedAt;
  final DateTime? leftAt;

  MeetingParticipant({
    required this.id,
    required this.meetingId,
    required this.userId,
    this.user,
    required this.role,
    required this.status,
    this.joinedAt,
    this.leftAt,
  });

  factory MeetingParticipant.fromJson(Map<String, dynamic> json) {
    return MeetingParticipant(
      id: json['id'] as String,
      meetingId: json['meetingId'] as String,
      userId: json['userId'] as String,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      role: ParticipantRoleX.fromApi(json['role'] as String),
      status: ParticipantStatusX.fromApi(json['status'] as String),
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'] as String)
          : null,
      leftAt: json['leftAt'] != null
          ? DateTime.parse(json['leftAt'] as String)
          : null,
    );
  }
}

class MeetingMessage {
  final String id;
  final String meetingId;
  final String userId;
  final User? user;
  final String content;
  final DateTime createdAt;

  MeetingMessage({
    required this.id,
    required this.meetingId,
    required this.userId,
    this.user,
    required this.content,
    required this.createdAt,
  });

  factory MeetingMessage.fromJson(Map<String, dynamic> json) {
    return MeetingMessage(
      id: json['id'] as String,
      meetingId: json['meetingId'] ?? '',
      userId: json['userId'] ?? json['user']?['id'] ?? '',
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
