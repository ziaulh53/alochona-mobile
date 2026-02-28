import 'package:flutter/foundation.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../services/conversation_service.dart';
import '../services/socket_service.dart';
import '../services/api_service.dart';

class MessengerProvider extends ChangeNotifier {
  final _conversationService = ConversationService();
  final _socket = SocketService();

  List<Conversation> _conversations = [];
  final Map<String, List<Message>> _messages = {};
  final Map<String, bool> _hasMore = {};
  final Map<String, String?> _cursors = {};
  final Set<String> _typingUsers = {};
  bool _isLoading = false;
  String? _error;

  List<Conversation> get conversations => _conversations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Message> getMessages(String conversationId) =>
      _messages[conversationId] ?? [];

  bool hasMore(String conversationId) =>
      _hasMore[conversationId] ?? true;

  Set<String> get typingUsers => _typingUsers;

  void setupSocketListeners(String currentUserId) {
    _socket.on('messenger:newMessage', (data) {
      final msg = Message.fromJson(Map<String, dynamic>.from(data));
      final convId = msg.conversationId;

      if (_messages.containsKey(convId)) {
        _messages[convId]!.add(msg);
      }

      // Move conversation to top
      final idx = _conversations.indexWhere((c) => c.id == convId);
      if (idx > 0) {
        final conv = _conversations.removeAt(idx);
        _conversations.insert(0, conv);
      }

      notifyListeners();
    });

    _socket.on('messenger:messageEdited', (data) {
      final edited = Message.fromJson(Map<String, dynamic>.from(data));
      final convId = edited.conversationId;
      final list = _messages[convId];
      if (list != null) {
        final idx = list.indexWhere((m) => m.id == edited.id);
        if (idx >= 0) {
          list[idx] = edited;
          notifyListeners();
        }
      }
    });

    _socket.on('messenger:messageDeleted', (data) {
      final msgId = data['messageId'] as String;
      final convId = data['conversationId'] as String;
      final list = _messages[convId];
      if (list != null) {
        list.removeWhere((m) => m.id == msgId);
        notifyListeners();
      }
    });

    _socket.on('messenger:typing', (data) {
      final userId = data['userId'] as String;
      if (userId != currentUserId) {
        _typingUsers.add(data['userName'] as String? ?? userId);
        notifyListeners();
      }
    });

    _socket.on('messenger:stopTyping', (data) {
      final userId = data['userId'] as String;
      _typingUsers.removeWhere((name) => name == userId);
      notifyListeners();
    });

    _socket.on('messenger:read', (data) {
      // Handle read receipts
      notifyListeners();
    });

    _socket.on('messenger:online', (data) {
      notifyListeners();
    });

    _socket.on('messenger:offline', (data) {
      notifyListeners();
    });
  }

  void removeSocketListeners() {
    _socket.off('messenger:newMessage');
    _socket.off('messenger:messageEdited');
    _socket.off('messenger:messageDeleted');
    _socket.off('messenger:typing');
    _socket.off('messenger:stopTyping');
    _socket.off('messenger:read');
    _socket.off('messenger:online');
    _socket.off('messenger:offline');
  }

  Future<void> loadConversations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _conversations = await _conversationService.getConversations();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load conversations';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMessages(String conversationId, {bool loadMore = false}) async {
    if (loadMore && !(_hasMore[conversationId] ?? true)) return;

    try {
      final cursor = loadMore ? _cursors[conversationId] : null;
      final messages = await _conversationService.getMessages(
        conversationId,
        cursor: cursor,
      );

      if (loadMore) {
        _messages[conversationId]?.insertAll(0, messages);
      } else {
        _messages[conversationId] = messages;
      }

      _hasMore[conversationId] = messages.length >= 50;
      if (messages.isNotEmpty) {
        _cursors[conversationId] = messages.first.id;
      }
    } catch (e) {
      debugPrint('Failed to load messages: $e');
    }

    notifyListeners();
  }

  Future<Conversation?> createConversation({
    required List<String> memberIds,
    String type = 'PRIVATE',
    String? name,
  }) async {
    try {
      final conv = await _conversationService.createConversation(
        memberIds: memberIds,
        type: type,
        name: name,
      );
      _conversations.insert(0, conv);
      notifyListeners();
      return conv;
    } catch (e) {
      _error = 'Failed to create conversation';
      notifyListeners();
      return null;
    }
  }

  void sendMessage(String conversationId, String content, {String? replyToId}) {
    _socket.emit('messenger:sendMessage', {
      'conversationId': conversationId,
      'content': content,
      'type': 'TEXT',
      if (replyToId != null) 'replyToId': replyToId,
    });
  }

  void editMessage(String messageId, String content) {
    _socket.emit('messenger:editMessage', {
      'messageId': messageId,
      'content': content,
    });
  }

  void deleteMessage(String messageId) {
    _socket.emit('messenger:deleteMessage', {
      'messageId': messageId,
    });
  }

  void startTyping(String conversationId) {
    _socket.emit('messenger:typing', {'conversationId': conversationId});
  }

  void stopTyping(String conversationId) {
    _socket.emit('messenger:stopTyping', {'conversationId': conversationId});
  }

  void markRead(String conversationId, List<String> messageIds) {
    _socket.emit('messenger:markRead', {
      'conversationId': conversationId,
      'messageIds': messageIds,
    });
  }
}
