import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/meeting.dart';
import '../../../models/enums.dart';

class MeetingHistoryTile extends StatelessWidget {
  final Meeting meeting;
  final VoidCallback? onTap;

  const MeetingHistoryTile({
    super.key,
    required this.meeting,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (meeting.status) {
      MeetingStatus.active => Colors.green,
      MeetingStatus.waiting => Colors.orange,
      MeetingStatus.ended => Colors.grey,
    };

    final statusText = switch (meeting.status) {
      MeetingStatus.active => 'Active',
      MeetingStatus.waiting => 'Waiting',
      MeetingStatus.ended => 'Ended',
    };

    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: statusColor.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(Icons.video_call, color: statusColor),
      ),
      title: Text(
        meeting.title ?? 'Meeting ${meeting.code}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        DateFormat('MMM d, yyyy - h:mm a').format(meeting.createdAt),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: statusColor.withAlpha(25),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          statusText,
          style: TextStyle(
            color: statusColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
