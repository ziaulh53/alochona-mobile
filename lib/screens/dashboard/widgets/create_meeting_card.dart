import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/routes.dart';
import '../../../providers/meeting_provider.dart';
import '../../../widgets/error_dialog.dart';

class CreateMeetingCard extends StatelessWidget {
  const CreateMeetingCard({super.key});

  Future<void> _createMeeting(BuildContext context) async {
    final provider = context.read<MeetingProvider>();
    final meeting = await provider.createMeeting();

    if (!context.mounted) return;

    if (meeting != null) {
      Navigator.of(context).pushNamed(
        AppRoutes.meetingEntry,
        arguments: {'meetingCode': meeting.code},
      );
    } else if (provider.error != null) {
      showErrorSnackBar(context, provider.error!);
      provider.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => _createMeeting(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.video_call,
                  size: 28,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New Meeting',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Create and share a meeting link',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Theme.of(context).colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
