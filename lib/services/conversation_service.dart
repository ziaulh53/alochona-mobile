import '../models/conversation.dart';
import '../models/message.dart';
import 'api_service.dart';

class ConversationService {
  final _api = ApiService();

  Future<List<Conversation>> getConversations() async {
    final data = await _api.get('/conversations');
    final list = data['conversations'] as List;
    return list.map((e) {
      final conv = Map<String, dynamic>.from(e);
      // Flatten the last message from the messages array
      if (conv['messages'] is List && (conv['messages'] as List).isNotEmpty) {
        conv['lastMessage'] = conv['messages'][0];
      }
      return Conversation.fromJson(conv);
    }).toList();
  }

  Future<Conversation> createConversation({
    required List<String> memberIds,
    String type = 'PRIVATE',
    String? name,
  }) async {
    final data = await _api.post('/conversations', body: {
      'type': type,
      'memberIds': memberIds,
      if (name != null) 'name': name,
    });
    return Conversation.fromJson(data['conversation']);
  }

  Future<List<Message>> getMessages(
    String conversationId, {
    String? cursor,
    int limit = 50,
  }) async {
    var path = '/conversations/$conversationId/messages?limit=$limit';
    if (cursor != null) path += '&cursor=$cursor';

    final data = await _api.get(path);
    final list = data['messages'] as List;
    return list.map((e) => Message.fromJson(e)).toList();
  }
}
