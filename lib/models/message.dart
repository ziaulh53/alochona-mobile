import 'enums.dart';
import 'user.dart';

class Message {
  final String id;
  final String conversationId;
  final String senderId;
  final User? sender;
  final String content;
  final MessageType type;
  final String? replyToId;
  final MessageReply? replyTo;
  final bool isEdited;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<MessageRead>? reads;

  Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    this.sender,
    required this.content,
    this.type = MessageType.text,
    this.replyToId,
    this.replyTo,
    this.isEdited = false,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
    this.reads,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      senderId: json['senderId'] as String,
      sender: json['sender'] != null ? User.fromJson(json['sender']) : null,
      content: json['content'] as String,
      type: MessageTypeX.fromApi(json['type'] as String? ?? 'TEXT'),
      replyToId: json['replyToId'] as String?,
      replyTo: json['replyTo'] != null
          ? MessageReply.fromJson(json['replyTo'])
          : null,
      isEdited: json['isEdited'] as bool? ?? false,
      deletedAt: json['deletedAt'] != null
          ? DateTime.parse(json['deletedAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      reads: (json['reads'] as List?)
          ?.map((e) => MessageRead.fromJson(e))
          .toList(),
    );
  }

  bool get isDeleted => deletedAt != null;
}

class MessageReply {
  final String id;
  final String content;
  final String? senderName;

  MessageReply({
    required this.id,
    required this.content,
    this.senderName,
  });

  factory MessageReply.fromJson(Map<String, dynamic> json) {
    return MessageReply(
      id: json['id'] as String,
      content: json['content'] as String,
      senderName: json['sender'] is Map
          ? json['sender']['name'] as String?
          : json['senderName'] as String?,
    );
  }
}

class MessageRead {
  final String id;
  final String messageId;
  final String userId;
  final DateTime readAt;

  MessageRead({
    required this.id,
    required this.messageId,
    required this.userId,
    required this.readAt,
  });

  factory MessageRead.fromJson(Map<String, dynamic> json) {
    return MessageRead(
      id: json['id'] as String,
      messageId: json['messageId'] as String,
      userId: json['userId'] as String,
      readAt: DateTime.parse(json['readAt'] as String),
    );
  }
}
