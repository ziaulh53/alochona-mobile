import 'package:flutter/material.dart';
import '../../../models/user.dart';
import '../../../widgets/avatar_widget.dart';

class ContactTile extends StatelessWidget {
  final User user;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  const ContactTile({
    super.key,
    required this.user,
    this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: AvatarWidget(
        name: user.name,
        imageUrl: user.picture,
        showOnlineIndicator: true,
        isOnline: user.isOnline,
      ),
      title: Text(user.name),
      subtitle: Text(user.email ?? ''),
      trailing: onRemove != null
          ? IconButton(
              icon: const Icon(Icons.person_remove),
              onPressed: onRemove,
            )
          : null,
    );
  }
}
