import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/meeting_room_provider.dart';

class BottomControls extends StatelessWidget {
  final VoidCallback onChatTap;
  final VoidCallback onLeaveTap;

  const BottomControls({
    super.key,
    required this.onChatTap,
    required this.onLeaveTap,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<MeetingRoomProvider>(
      builder: (context, room, _) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(25),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ControlButton(
                  icon: room.isMicMuted ? Icons.mic_off : Icons.mic,
                  label: room.isMicMuted ? 'Unmute' : 'Mute',
                  isActive: !room.isMicMuted,
                  onTap: room.toggleMic,
                ),
                _ControlButton(
                  icon: room.isCameraOff ? Icons.videocam_off : Icons.videocam,
                  label: room.isCameraOff ? 'Start Video' : 'Stop Video',
                  isActive: !room.isCameraOff,
                  onTap: room.toggleCamera,
                ),
                _ControlButton(
                  icon: Icons.cameraswitch,
                  label: 'Flip',
                  onTap: room.switchCamera,
                ),
                _ControlButton(
                  icon: Icons.chat,
                  label: 'Chat',
                  onTap: onChatTap,
                ),
                _ControlButton(
                  icon: Icons.call_end,
                  label: 'Leave',
                  isDestructive: true,
                  onTap: onLeaveTap,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  final bool isDestructive;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = true,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? Colors.red
        : isActive
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outline;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDestructive ? Colors.red.withAlpha(25) : color.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
