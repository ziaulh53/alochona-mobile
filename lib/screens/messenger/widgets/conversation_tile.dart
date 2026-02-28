import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/conversation.dart';
import '../../../widgets/avatar_widget.dart';

class ConversationTile extends StatelessWidget {
  final Conversation conversation;
  final String currentUserId;
  final VoidCallback onTap;

  const ConversationTile({
    super.key,
    required this.conversation,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = conversation.displayName(currentUserId);
    final lastMsg = conversation.lastMessage;

    String? otherPicture;
    bool isOnline = false;
    if (conversation.members != null) {
      final other = conversation.members!
          .where((m) => m.userId != currentUserId)
          .toList();
      if (other.isNotEmpty) {
        otherPicture = other.first.user?.picture;
        isOnline = other.first.user?.isOnline ?? false;
      }
    }

    return ListTile(
      onTap: onTap,
      leading: AvatarWidget(
        name: displayName,
        imageUrl: conversation.avatarUrl ?? otherPicture,
        radius: 24,
        showOnlineIndicator: true,
        isOnline: isOnline,
      ),
      title: Text(
        displayName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: lastMsg != null
          ? Text(
              '${lastMsg.sender?.name ?? ''}: ${lastMsg.content}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            )
          : null,
      trailing: lastMsg != null
          ? Text(
              _formatTime(conversation.updatedAt),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            )
          : null,
    );
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return DateFormat('h:mm a').format(date);
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return DateFormat('EEE').format(date);
    } else {
      return DateFormat('MMM d').format(date);
    }
  }
}
