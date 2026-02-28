import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/call_provider.dart';

class CallControls extends StatelessWidget {
  final VoidCallback onEndCall;

  const CallControls({super.key, required this.onEndCall});

  @override
  Widget build(BuildContext context) {
    return Consumer<CallProvider>(
      builder: (context, provider, _) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CircleButton(
                icon: provider.isMicMuted ? Icons.mic_off : Icons.mic,
                label: provider.isMicMuted ? 'Unmute' : 'Mute',
                color: provider.isMicMuted ? Colors.red : Colors.white,
                backgroundColor: provider.isMicMuted ? Colors.white24 : Colors.white24,
                onTap: provider.toggleMic,
              ),
              _CircleButton(
                icon: provider.isCameraOff ? Icons.videocam_off : Icons.videocam,
                label: provider.isCameraOff ? 'Camera On' : 'Camera Off',
                color: provider.isCameraOff ? Colors.red : Colors.white,
                backgroundColor: Colors.white24,
                onTap: provider.toggleCamera,
              ),
              _CircleButton(
                icon: Icons.cameraswitch,
                label: 'Flip',
                color: Colors.white,
                backgroundColor: Colors.white24,
                onTap: provider.switchCamera,
              ),
              _CircleButton(
                icon: Icons.call_end,
                label: 'End',
                color: Colors.white,
                backgroundColor: Colors.red,
                onTap: onEndCall,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _CircleButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
}
