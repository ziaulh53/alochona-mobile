import 'enums.dart';
import 'user.dart';

class Contact {
  final String id;
  final String requesterId;
  final User? requester;
  final String addresseeId;
  final User? addressee;
  final ContactStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Contact({
    required this.id,
    required this.requesterId,
    this.requester,
    required this.addresseeId,
    this.addressee,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'] as String,
      requesterId: json['requesterId'] as String,
      requester:
          json['requester'] != null ? User.fromJson(json['requester']) : null,
      addresseeId: json['addresseeId'] as String,
      addressee:
          json['addressee'] != null ? User.fromJson(json['addressee']) : null,
      status: ContactStatusX.fromApi(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  User? otherUser(String currentUserId) {
    if (requesterId == currentUserId) return addressee;
    return requester;
  }
}
