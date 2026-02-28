import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/messenger_provider.dart';
import 'widgets/message_bubble.dart';
import 'widgets/typing_indicator.dart';
import 'widgets/message_input.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;
  final String title;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.title,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scrollController = ScrollController();
  final _inputKey = GlobalKey<MessageInputState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MessengerProvider>().loadMessages(widget.conversationId);
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels <= 50) {
      context.read<MessengerProvider>().loadMessages(
            widget.conversationId,
            loadMore: true,
          );
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final currentUserId = auth.user?.id ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Consumer<MessengerProvider>(
        builder: (context, messenger, _) {
          final messages = messenger.getMessages(widget.conversationId);

          // Auto-scroll to bottom when new messages arrive
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (messages.isNotEmpty) _scrollToBottom();
          });

          // Mark messages as read
          if (messages.isNotEmpty) {
            final unread = messages
                .where((m) => m.senderId != currentUserId)
                .map((m) => m.id)
                .toList();
            if (unread.isNotEmpty) {
              messenger.markRead(widget.conversationId, unread);
            }
          }

          return Column(
            children: [
              Expanded(
                child: messages.isEmpty
                    ? const Center(child: Text('No messages yet'))
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[index];
                          final isMe = msg.senderId == currentUserId;

                          return MessageBubble(
                            message: msg,
                            isMe: isMe,
                            onReply: () {
                              _inputKey.currentState?.setReplyTo(msg);
                            },
                            onEdit: isMe
                                ? () => _showEditDialog(context, messenger, msg)
                                : null,
                            onDelete: isMe
                                ? () => messenger.deleteMessage(msg.id)
                                : null,
                          );
                        },
                      ),
              ),
              TypingIndicator(typingUsers: messenger.typingUsers),
              MessageInput(
                key: _inputKey,
                conversationId: widget.conversationId,
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    MessengerProvider messenger,
    dynamic msg,
  ) {
    final controller = TextEditingController(text: msg.content);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Message'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          minLines: 1,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty && text != msg.content) {
                messenger.editMessage(msg.id, text);
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
