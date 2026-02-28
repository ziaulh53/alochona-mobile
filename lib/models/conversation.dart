import 'enums.dart';
import 'user.dart';
import 'message.dart';

class Conversation {
  final String id;
  final ConversationType type;
  final String? name;
  final String? avatarUrl;
  final String createdById;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ConversationMember>? members;
  final Message? lastMessage;
  final int unreadCount;

  Conversation({
    required this.id,
    required this.type,
    this.name,
    this.avatarUrl,
    required this.createdById,
    required this.createdAt,
    required this.updatedAt,
    this.members,
    this.lastMessage,
    this.unreadCount = 0,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      type: ConversationTypeX.fromApi(json['type'] as String),
      name: json['name'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      createdById: json['createdById'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      members: (json['members'] as List?)
          ?.map((e) => ConversationMember.fromJson(e))
          .toList(),
      lastMessage: json['lastMessage'] != null
          ? Message.fromJson(json['lastMessage'])
          : null,
      unreadCount: json['unreadCount'] as int? ?? 0,
    );
  }

  String displayName(String currentUserId) {
    if (name != null && name!.isNotEmpty) return name!;
    if (type == ConversationType.private_ && members != null) {
      final other = members!.where((m) => m.userId != currentUserId).toList();
      if (other.isNotEmpty) return other.first.user?.name ?? 'Unknown';
    }
    return 'Conversation';
  }
}

class ConversationMember {
  final String id;
  final String conversationId;
  final String userId;
  final User? user;
  final MemberRole role;
  final DateTime joinedAt;
  final DateTime? leftAt;
  final bool isMuted;

  ConversationMember({
    required this.id,
    required this.conversationId,
    required this.userId,
    this.user,
    required this.role,
    required this.joinedAt,
    this.leftAt,
    this.isMuted = false,
  });

  factory ConversationMember.fromJson(Map<String, dynamic> json) {
    return ConversationMember(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      userId: json['userId'] as String,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      role: MemberRoleX.fromApi(json['role'] as String),
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      leftAt: json['leftAt'] != null
          ? DateTime.parse(json['leftAt'] as String)
          : null,
      isMuted: json['isMuted'] as bool? ?? false,
    );
  }
}
