import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/messenger_provider.dart';
import '../../widgets/empty_state.dart';
import 'widgets/conversation_tile.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MessengerProvider>().loadConversations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.newConversation),
        child: const Icon(Icons.edit),
      ),
      body: Consumer<MessengerProvider>(
        builder: (context, messenger, _) {
          if (messenger.isLoading && messenger.conversations.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (messenger.conversations.isEmpty) {
            return const EmptyState(
              icon: Icons.chat_outlined,
              title: 'No conversations yet',
              subtitle: 'Start a new conversation',
            );
          }

          return RefreshIndicator(
            onRefresh: () => messenger.loadConversations(),
            child: ListView.separated(
              itemCount: messenger.conversations.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
              itemBuilder: (context, index) {
                final conv = messenger.conversations[index];
                return ConversationTile(
                  conversation: conv,
                  currentUserId: auth.user?.id ?? '',
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.chat,
                      arguments: {
                        'conversationId': conv.id,
                        'title': conv.displayName(auth.user?.id ?? ''),
                      },
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
