import 'package:flutter/material.dart';
import '../../../models/contact.dart';
import '../../../widgets/avatar_widget.dart';

class ContactRequestTile extends StatelessWidget {
  final Contact request;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const ContactRequestTile({
    super.key,
    required this.request,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final user = request.requester;

    return ListTile(
      leading: AvatarWidget(
        name: user?.name ?? 'Unknown',
        imageUrl: user?.picture,
      ),
      title: Text(user?.name ?? 'Unknown'),
      subtitle: Text(user?.email ?? ''),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: onDecline,
          ),
          const SizedBox(width: 4),
          IconButton.filled(
            icon: const Icon(Icons.check),
            onPressed: onAccept,
          ),
        ],
      ),
    );
  }
}
