import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:provider/provider.dart';
import '../../providers/call_provider.dart';
import 'widgets/call_controls.dart';

class CallScreen extends StatefulWidget {
  final String callId;

  const CallScreen({super.key, required this.callId});

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  @override
  void initState() {
    super.initState();
    final provider = context.read<CallProvider>();
    provider.addListener(_onCallStateChange);
  }

  void _onCallStateChange() {
    final provider = context.read<CallProvider>();
    if (provider.activeCallState == ActiveCallState.idle && mounted) {
      provider.removeListener(_onCallStateChange);
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    context.read<CallProvider>().removeListener(_onCallStateChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.read<CallProvider>().endCall();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Consumer<CallProvider>(
            builder: (context, provider, _) {
              return Stack(
                children: [
                  // Remote video (full screen)
                  if (provider.remoteRenderers.isNotEmpty)
                    RTCVideoView(
                      provider.remoteRenderers.values.first,
                      objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                    )
                  else
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.person, color: Colors.white54, size: 80),
                          const SizedBox(height: 16),
                          Text(
                            provider.activeCallState == ActiveCallState.ringing
                                ? 'Calling...'
                                : 'Connected',
                            style: const TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ],
                      ),
                    ),

                  // Local video (picture-in-picture)
                  if (provider.localRenderer != null)
                    Positioned(
                      top: 16,
                      right: 16,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 100,
                          height: 140,
                          child: RTCVideoView(
                            provider.localRenderer!,
                            mirror: true,
                            objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                          ),
                        ),
                      ),
                    ),

                  // Controls at bottom
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: CallControls(
                      onEndCall: () {
                        provider.endCall();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
