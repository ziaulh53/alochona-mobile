import 'package:flutter/material.dart';

class TypingIndicator extends StatelessWidget {
  final Set<String> typingUsers;

  const TypingIndicator({super.key, required this.typingUsers});

  @override
  Widget build(BuildContext context) {
    if (typingUsers.isEmpty) return const SizedBox.shrink();

    final names = typingUsers.toList();
    String text;
    if (names.length == 1) {
      text = '${names[0]} is typing...';
    } else if (names.length == 2) {
      text = '${names[0]} and ${names[1]} are typing...';
    } else {
      text = 'Several people are typing...';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: Theme.of(context).colorScheme.outline,
            ),
      ),
    );
  }
}
