import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/call.dart';
import '../../../models/enums.dart';
import '../../../widgets/avatar_widget.dart';

class CallTile extends StatelessWidget {
  final Call call;
  final String currentUserId;
  final VoidCallback? onTap;

  const CallTile({
    super.key,
    required this.call,
    required this.currentUserId,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isOutgoing = call.initiatorId == currentUserId;
    final otherParticipants = call.participants
        ?.where((p) => p.userId != currentUserId)
        .toList();
    final otherUser = otherParticipants?.isNotEmpty == true
        ? otherParticipants!.first.user
        : call.initiator;

    final statusIcon = switch (call.status) {
      CallStatus.active => const Icon(Icons.call, color: Colors.green, size: 16),
      CallStatus.ended => Icon(
          isOutgoing ? Icons.call_made : Icons.call_received,
          color: Colors.grey,
          size: 16,
        ),
      CallStatus.missed => const Icon(Icons.call_missed, color: Colors.red, size: 16),
      CallStatus.rejected => const Icon(Icons.call_missed, color: Colors.orange, size: 16),
      CallStatus.ringing => const Icon(Icons.ring_volume, color: Colors.blue, size: 16),
    };

    return ListTile(
      onTap: onTap,
      leading: AvatarWidget(
        name: otherUser?.name ?? 'Unknown',
        imageUrl: otherUser?.picture,
      ),
      title: Text(otherUser?.name ?? 'Unknown'),
      subtitle: Row(
        children: [
          statusIcon,
          const SizedBox(width: 4),
          Text(
            DateFormat('MMM d, h:mm a').format(call.createdAt),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.call),
        onPressed: onTap,
      ),
    );
  }
}
