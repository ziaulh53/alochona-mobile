import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/meeting_room_provider.dart';
import 'video_tile.dart';

class VideoGrid extends StatelessWidget {
  const VideoGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<MeetingRoomProvider, AuthProvider>(
      builder: (context, room, auth, _) {
        final peers = room.remotePeers.values.toList();
        final totalCount = 1 + peers.length; // local + remotes
        final crossAxisCount = totalCount <= 1 ? 1 : (totalCount <= 4 ? 2 : 3);

        return Padding(
          padding: const EdgeInsets.all(4),
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
              childAspectRatio: totalCount <= 2 ? 3 / 4 : 1,
            ),
            itemCount: totalCount,
            itemBuilder: (context, index) {
              if (index == 0) {
                // Local video
                if (room.localRenderer == null) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.videocam_off,
                        color: Colors.white54,
                        size: 48,
                      ),
                    ),
                  );
                }
                return VideoTile(
                  renderer: room.localRenderer!,
                  userName: auth.user?.name ?? 'You',
                  isMuted: room.isMicMuted,
                  isLocal: true,
                );
              }

              final peer = peers[index - 1];
              return VideoTile(
                renderer: peer.renderer,
                userName: peer.userName,
              );
            },
          ),
        );
      },
    );
  }
}
