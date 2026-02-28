enum ContactStatus { pending, accepted, blocked }

enum MeetingStatus { waiting, active, ended }

enum ParticipantRole { host, participant }

enum ParticipantStatus { waiting, admitted, rejected, left }

enum ConversationType { private_, group }

enum MemberRole { admin, member }

enum MessageType { text, image, file, system }

enum CallType { private_, group }

enum CallStatus { ringing, active, ended, missed, rejected }

enum CallParticipantStatus { ringing, joined, left, declined }

// Helpers to convert between API string values and enums
extension ContactStatusX on ContactStatus {
  String toApi() => name.toUpperCase();
  static ContactStatus fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'PENDING': return ContactStatus.pending;
      case 'ACCEPTED': return ContactStatus.accepted;
      case 'BLOCKED': return ContactStatus.blocked;
      default: return ContactStatus.pending;
    }
  }
}

extension MeetingStatusX on MeetingStatus {
  String toApi() => name.toUpperCase();
  static MeetingStatus fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'WAITING': return MeetingStatus.waiting;
      case 'ACTIVE': return MeetingStatus.active;
      case 'ENDED': return MeetingStatus.ended;
      default: return MeetingStatus.waiting;
    }
  }
}

extension ParticipantRoleX on ParticipantRole {
  String toApi() => name.toUpperCase();
  static ParticipantRole fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'HOST': return ParticipantRole.host;
      case 'PARTICIPANT': return ParticipantRole.participant;
      default: return ParticipantRole.participant;
    }
  }
}

extension ParticipantStatusX on ParticipantStatus {
  String toApi() => name.toUpperCase();
  static ParticipantStatus fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'WAITING': return ParticipantStatus.waiting;
      case 'ADMITTED': return ParticipantStatus.admitted;
      case 'REJECTED': return ParticipantStatus.rejected;
      case 'LEFT': return ParticipantStatus.left;
      default: return ParticipantStatus.waiting;
    }
  }
}

extension ConversationTypeX on ConversationType {
  String toApi() => this == ConversationType.private_ ? 'PRIVATE' : 'GROUP';
  static ConversationType fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'PRIVATE': return ConversationType.private_;
      case 'GROUP': return ConversationType.group;
      default: return ConversationType.private_;
    }
  }
}

extension MemberRoleX on MemberRole {
  String toApi() => name.toUpperCase();
  static MemberRole fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'ADMIN': return MemberRole.admin;
      case 'MEMBER': return MemberRole.member;
      default: return MemberRole.member;
    }
  }
}

extension MessageTypeX on MessageType {
  String toApi() => name.toUpperCase();
  static MessageType fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'TEXT': return MessageType.text;
      case 'IMAGE': return MessageType.image;
      case 'FILE': return MessageType.file;
      case 'SYSTEM': return MessageType.system;
      default: return MessageType.text;
    }
  }
}

extension CallTypeX on CallType {
  String toApi() => this == CallType.private_ ? 'PRIVATE' : 'GROUP';
  static CallType fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'PRIVATE': return CallType.private_;
      case 'GROUP': return CallType.group;
      default: return CallType.private_;
    }
  }
}

extension CallStatusX on CallStatus {
  String toApi() => name.toUpperCase();
  static CallStatus fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'RINGING': return CallStatus.ringing;
      case 'ACTIVE': return CallStatus.active;
      case 'ENDED': return CallStatus.ended;
      case 'MISSED': return CallStatus.missed;
      case 'REJECTED': return CallStatus.rejected;
      default: return CallStatus.ringing;
    }
  }
}

extension CallParticipantStatusX on CallParticipantStatus {
  String toApi() => name.toUpperCase();
  static CallParticipantStatus fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'RINGING': return CallParticipantStatus.ringing;
      case 'JOINED': return CallParticipantStatus.joined;
      case 'LEFT': return CallParticipantStatus.left;
      case 'DECLINED': return CallParticipantStatus.declined;
      default: return CallParticipantStatus.ringing;
    }
  }
}
