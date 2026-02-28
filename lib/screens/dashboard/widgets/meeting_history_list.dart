import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/routes.dart';
import '../../../models/enums.dart';
import '../../../providers/meeting_provider.dart';
import '../../../widgets/empty_state.dart';
import 'meeting_history_tile.dart';

class MeetingHistoryList extends StatelessWidget {
  const MeetingHistoryList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MeetingProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.meetings.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.meetings.isEmpty) {
          return const EmptyState(
            icon: Icons.video_call_outlined,
            title: 'No meetings yet',
            subtitle: 'Create or join a meeting to get started',
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: provider.meetings.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final meeting = provider.meetings[index];
            return MeetingHistoryTile(
              meeting: meeting,
              onTap: () {
                if (meeting.status == MeetingStatus.active ||
                    meeting.status == MeetingStatus.waiting) {
                  Navigator.of(context).pushNamed(
                    AppRoutes.meetingEntry,
                    arguments: {'meetingCode': meeting.code},
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}
