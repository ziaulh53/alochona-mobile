import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/meeting_room_provider.dart';

class AdmitBanner extends StatelessWidget {
  const AdmitBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MeetingRoomProvider>(
      builder: (context, room, _) {
        if (room.admitRequests.isEmpty || !room.isHost) {
          return const SizedBox.shrink();
        }

        return Container(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: room.admitRequests.map((request) {
              final userName = request['userName'] as String? ?? 'Someone';
              final userId = request['userId'] as String;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$userName wants to join',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () => room.respondToAdmitRequest(userId, false),
                      child: const Text('Deny'),
                    ),
                    const SizedBox(width: 4),
                    FilledButton(
                      onPressed: () => room.respondToAdmitRequest(userId, true),
                      child: const Text('Admit'),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
