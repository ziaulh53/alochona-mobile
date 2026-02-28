import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/socket_provider.dart';
import '../../providers/meeting_room_provider.dart';
import '../../models/meeting.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/error_dialog.dart';

class MeetingEntryScreen extends StatefulWidget {
  final String? meetingCode;

  const MeetingEntryScreen({super.key, this.meetingCode});

  @override
  State<MeetingEntryScreen> createState() => _MeetingEntryScreenState();
}

class _MeetingEntryScreenState extends State<MeetingEntryScreen> {
  Meeting? _meeting;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMeeting();
  }

  Future<void> _loadMeeting() async {
    if (widget.meetingCode == null) {
      setState(() {
        _isLoading = false;
        _error = 'No meeting code provided';
      });
      return;
    }

    try {
      final meeting = await context.read<MeetingProvider>().getMeeting(widget.meetingCode!);
      setState(() {
        _meeting = meeting;
        _isLoading = false;
        if (meeting == null) _error = 'Meeting not found';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to load meeting';
      });
    }
  }

  Future<void> _joinMeeting() async {
    if (_meeting == null) return;

    final auth = context.read<AuthProvider>();
    final socketProvider = context.read<SocketProvider>();
    final roomProvider = context.read<MeetingRoomProvider>();

    // Ensure socket is connected
    if (!socketProvider.isConnected) {
      await socketProvider.connect();
    }

    final isHost = _meeting!.hostId == auth.user?.id;
    await roomProvider.joinWaitingRoom(_meeting!.code, isHost: isHost);

    if (!mounted) return;

    Navigator.of(context).pushReplacementNamed(
      AppRoutes.waitingRoom,
      arguments: {'meetingCode': _meeting!.code},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join Meeting')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Theme.of(context).colorScheme.error),
                      const SizedBox(height: 16),
                      Text(_error!, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 24),
                      CustomButton(
                        label: 'Go Back',
                        isOutlined: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Icon(
                                Icons.video_call,
                                size: 48,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _meeting!.title ?? 'Meeting',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Code: ${_meeting!.code}',
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          color: Theme.of(context).colorScheme.outline,
                                        ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.copy, size: 18),
                                    onPressed: () {
                                      Clipboard.setData(ClipboardData(text: _meeting!.code));
                                      showErrorSnackBar(context, 'Meeting code copied!');
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Host: ${_meeting!.host?.name ?? "Unknown"}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      CustomButton(
                        label: 'Join Meeting',
                        onPressed: _joinMeeting,
                        icon: Icons.video_call,
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        label: 'Cancel',
                        isOutlined: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
    );
  }
}
