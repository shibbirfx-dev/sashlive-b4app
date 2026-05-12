import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/features/live/controllers/live_controller.dart';
import '../theme/app_colors.dart';
import 'user_avatar.dart';

/// Live stream video view widget
///
/// Displays the live stream video with overlays for:
/// - Host/viewer video
/// - Viewer count
/// - Like animations
/// - Gift animations
/// - Comments
class LiveStreamView extends StatelessWidget {
  final bool isHost;
  final VoidCallback? onClose;

  const LiveStreamView({
    super.key,
    this.isHost = false,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LiveController>();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Video view
          _buildVideoView(controller),

          // Top bar
          _buildTopBar(controller),

          // Bottom controls
          if (isHost) _buildHostControls(controller),

          // Comments overlay
          _buildCommentsOverlay(controller),

          // Gift panel (shown when tapped)
          // Implement gift panel separately
        ],
      ),
    );
  }

  /// Build video view
  Widget _buildVideoView(LiveController controller) {
    return Obx(() {
      if (!controller.isLive.value) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      return Stack(
        children: [
          // Main video (host or remote user)
          if (isHost)
            AgoraVideoView(
              controller: VideoViewController(
                rtcEngine: controller.engine!,
                canvas: const VideoCanvas(uid: 0),
              ),
            )
          else if (controller.remoteUids.isNotEmpty)
            AgoraVideoView(
              controller: VideoViewController.remote(
                rtcEngine: controller.engine!,
                canvas: VideoCanvas(uid: controller.remoteUids.first),
                connection: RtcConnection(
                  channelId: controller.currentLive.value!.agoraChannel,
                ),
              ),
            ),

          // PK battle split view (if applicable)
          // Implement PK view separately
        ],
      );
    });
  }

  /// Build top bar with host info and viewer count
  Widget _buildTopBar(LiveController controller) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.6),
                Colors.transparent,
              ],
            ),
          ),
          child: Row(
            children: [
              // Host info
              Expanded(
                child: Obx(() {
                  final live = controller.currentLive.value;
                  if (live == null) return const SizedBox();

                  return Row(
                    children: [
                      UserAvatar(
                        url: live.hostAvatar,
                        size: 40,
                        isLive: true,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              live.hostName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(
                                  Icons.remove_red_eye,
                                  color: Colors.white70,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Obx(() => Text(
                                      '${controller.viewerCount.value}',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),

              const SizedBox(width: 8),

              // Follow button (if not host)
              if (!isHost)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Follow',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

              const SizedBox(width: 8),

              // Close button
              GestureDetector(
                onTap: onClose ?? () => Get.back(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build host controls (mute, camera, flip, end)
  Widget _buildHostControls(LiveController controller) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withValues(alpha: 0.6),
                Colors.transparent,
              ],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Mute button
              Obx(() => _buildControlButton(
                    icon: controller.isMuted.value ? Icons.mic_off : Icons.mic,
                    onTap: controller.toggleMute,
                    isActive: !controller.isMuted.value,
                  ),),

              // Camera button
              Obx(() => _buildControlButton(
                    icon: controller.isCameraOff.value
                        ? Icons.videocam_off
                        : Icons.videocam,
                    onTap: controller.toggleCamera,
                    isActive: !controller.isCameraOff.value,
                  ),),

              // Flip camera button
              _buildControlButton(
                icon: Icons.flip_camera_ios,
                onTap: controller.switchCamera,
              ),

              // End live button
              _buildControlButton(
                icon: Icons.call_end,
                onTap: () async {
                  final confirm = await Get.dialog<bool>(
                    AlertDialog(
                      title: const Text('End Live Stream?'),
                      content: const Text(
                        'Are you sure you want to end this live stream?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Get.back(result: false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Get.back(result: true),
                          child: const Text('End'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await controller.endLive();
                  }
                },
                color: Colors.red,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build control button
  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isActive = true,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color ?? (isActive ? AppColors.primary : Colors.grey),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (color ?? AppColors.primary).withValues(alpha: 0.3),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  /// Build comments overlay
  Widget _buildCommentsOverlay(LiveController controller) {
    return Positioned(
      bottom: isHost ? 100 : 20,
      left: 16,
      right: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Comments list
          Obx(() {
            final comments = controller.comments.take(5).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: comments.map((comment) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${comment.senderName}: ',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          comment.content,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          }),

          // Comment input (if not host)
          if (!isHost) const SizedBox(height: 8),
          if (!isHost)
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Say something...',
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (text) {
                        if (text.trim().isNotEmpty) {
                          controller.sendComment(text);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    // Show gift panel
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.card_giftcard,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

