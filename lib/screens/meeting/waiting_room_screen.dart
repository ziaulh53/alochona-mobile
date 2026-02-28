import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../providers/meeting_room_provider.dart';

class WaitingRoomScreen extends StatefulWidget {
  final String meetingCode;

  const WaitingRoomScreen({super.key, required this.meetingCode});

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  bool _isEnteringRoom = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<MeetingRoomProvider>();
    provider.addListener(_onStateChange);
  }

  void _onStateChange() {
    if (!mounted) return;
    final provider = context.read<MeetingRoomProvider>();

    if (provider.state == MeetingRoomState.admitted) {
      provider.removeListener(_onStateChange);
      _enterRoom();
    } else if (provider.state == MeetingRoomState.rejected) {
      provider.removeListener(_onStateChange);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your request to join was declined')),
      );
    } else if (provider.state == MeetingRoomState.idle) {
      provider.removeListener(_onStateChange);
      Navigator.of(context).pop();
    }
  }

  Future<void> _enterRoom() async {
    if (_isEnteringRoom) return;
    _isEnteringRoom = true;

    final provider = context.read<MeetingRoomProvider>();
    await provider.enterRoom();

    if (!mounted) return;

    Navigator.of(context).pushReplacementNamed(
      AppRoutes.meetingRoom,
      arguments: {'meetingCode': widget.meetingCode},
    );
  }

  @override
  void dispose() {
    final provider = context.read<MeetingRoomProvider>();
    provider.removeListener(_onStateChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waiting Room'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            context.read<MeetingRoomProvider>().cleanup();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Consumer<MeetingRoomProvider>(
        builder: (context, provider, _) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 24),
                Text(
                  provider.state == MeetingRoomState.waitingForAdmission
                      ? 'Waiting for the host to let you in...'
                      : 'Joining meeting...',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Meeting: ${widget.meetingCode}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
