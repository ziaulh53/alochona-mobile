import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/meeting_room_provider.dart';
import 'widgets/video_grid.dart';
import 'widgets/bottom_controls.dart';
import 'widgets/admit_banner.dart';
import 'widgets/meeting_chat_panel.dart';

class MeetingRoomScreen extends StatefulWidget {
  final String meetingCode;

  const MeetingRoomScreen({super.key, required this.meetingCode});

  @override
  State<MeetingRoomScreen> createState() => _MeetingRoomScreenState();
}

class _MeetingRoomScreenState extends State<MeetingRoomScreen> {
  @override
  void initState() {
    super.initState();
    final room = context.read<MeetingRoomProvider>();
    room.addListener(_onMeetingEnded);
  }

  void _onMeetingEnded() {
    final room = context.read<MeetingRoomProvider>();
    if (room.state == MeetingRoomState.idle && mounted) {
      room.removeListener(_onMeetingEnded);
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _showChat() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<MeetingRoomProvider>(),
        child: const SizedBox(
          height: double.infinity,
          child: MeetingChatPanel(),
        ),
      ),
    );
  }

  void _showLeaveDialog() {
    final room = context.read<MeetingRoomProvider>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave Meeting'),
        content: Text(
          room.isHost
              ? 'As the host, you can end the meeting for everyone or just leave.'
              : 'Are you sure you want to leave?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          if (room.isHost)
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                room.endMeeting();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('End for all', style: TextStyle(color: Colors.red)),
            ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              room.leaveRoom();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    context.read<MeetingRoomProvider>().removeListener(_onMeetingEnded);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showLeaveDialog();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              const AdmitBanner(),
              const Expanded(child: VideoGrid()),
              BottomControls(
                onChatTap: _showChat,
                onLeaveTap: _showLeaveDialog,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
