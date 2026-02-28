import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/contact_provider.dart';
import '../../providers/messenger_provider.dart';
import '../../widgets/avatar_widget.dart';

class NewConversationScreen extends StatefulWidget {
  const NewConversationScreen({super.key});

  @override
  State<NewConversationScreen> createState() => _NewConversationScreenState();
}

class _NewConversationScreenState extends State<NewConversationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContactProvider>().loadContacts();
    });
  }

  Future<void> _startConversation(String contactUserId, String contactName) async {
    final messenger = context.read<MessengerProvider>();
    final conv = await messenger.createConversation(memberIds: [contactUserId]);

    if (!mounted || conv == null) return;

    Navigator.of(context).pushReplacementNamed(
      AppRoutes.chat,
      arguments: {
        'conversationId': conv.id,
        'title': contactName,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('New Conversation')),
      body: Consumer<ContactProvider>(
        builder: (context, contactProvider, _) {
          if (contactProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (contactProvider.contacts.isEmpty) {
            return const Center(
              child: Text('Add contacts first to start a conversation'),
            );
          }

          return ListView.builder(
            itemCount: contactProvider.contacts.length,
            itemBuilder: (context, index) {
              final contact = contactProvider.contacts[index];
              final otherUser = contact.otherUser(auth.user?.id ?? '');
              if (otherUser == null) return const SizedBox.shrink();

              return ListTile(
                leading: AvatarWidget(name: otherUser.name, imageUrl: otherUser.picture),
                title: Text(otherUser.name),
                subtitle: Text(otherUser.email ?? ''),
                onTap: () => _startConversation(otherUser.id, otherUser.name),
              );
            },
          );
        },
      ),
    );
  }
}
