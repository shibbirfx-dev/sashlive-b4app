import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gift_panel.dart';
import 'package:video_player/video_player.dart';

import '../../auth/controllers/auth_controller.dart';
import '../controllers/vlog_controller.dart';

/// VLOG Screen - Vertical auto-play feed (TikTok-style)
class VlogScreen extends GetView<VlogController> {
  const VlogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title:
            const Text('VLOGs', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => Get.toNamed(AppRoutes.createVlog),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.vlogs.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.vlogs.isEmpty) {
          return const Center(
            child: Text(
              'No vlogs available',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshVlogs,
          child: PageView.builder(
            scrollDirection: Axis.vertical,
            controller: controller.pageController,
            onPageChanged: controller.onPageChanged,
            itemCount: controller.vlogs.length,
            itemBuilder: (context, index) {
              return _VlogItem(
                vlog: controller.vlogs[index],
                index: index,
                controller: controller,
              );
            },
          ),
        );
      }),
    );
  }
}

class _VlogItem extends StatefulWidget {
  final Map<String, dynamic> vlog;
  final int index;
  final VlogController controller;

  const _VlogItem({
    required this.vlog,
    required this.index,
    required this.controller,
  });

  @override
  State<_VlogItem> createState() => _VlogItemState();
}

class _VlogItemState extends State<_VlogItem> {
  VideoPlayerController? _videoController;
  bool _isInitialized = false;
  bool _showControls = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    // In a real app, use actual video URLs
    // For now, we'll simulate video playback
    _isInitialized = true;
    if (mounted) setState(() {});

    // Auto-play if this is the current page
    if (widget.controller.currentIndex.value == widget.index) {
      _playVideo();
    }
  }

  void _playVideo() {
    // Simulate video playing
    _videoController?.play();
  }

  void _pauseVideo() {
    _videoController?.pause();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isCurrentPage =
          widget.controller.currentIndex.value == widget.index;

      // Auto-play/pause based on current page
      if (isCurrentPage && _isInitialized) {
        _playVideo();
      } else {
        _pauseVideo();
      }

      return GestureDetector(
        onTap: () {
          setState(() {
            _showControls = !_showControls;
          });
          // Hide controls after 3 seconds
          if (_showControls) {
            Future.delayed(const Duration(seconds: 3), () {
              if (mounted) {
                setState(() {
                  _showControls = false;
                });
              }
            });
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video background (simulated with image)
            Image.network(
              widget.vlog['thumbnail'] as String,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.surface,
                child: const Center(
                  child: Icon(
                    Icons.video_library,
                    color: AppColors.grey,
                    size: 64,
                  ),
                ),
              ),
            ),

            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.3),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),

            // Play/Pause overlay
            if (_showControls)
              Center(
                child: Icon(
                  _videoController?.value.isPlaying ?? false
                      ? Icons.pause_circle_outline
                      : Icons.play_circle_outline,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 80,
                ),
              ),

            // Right action buttons
            Positioned(
              right: 12,
              bottom: 100,
              child: _buildActionButtons(),
            ),

            // Bottom info
            Positioned(
              left: 12,
              right: 80,
              bottom: 80,
              child: _buildBottomInfo(),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildActionButtons() {
    final vlog = widget.vlog;
    final isLiked = widget.controller.isVlogLiked(vlog['id'] as String);

    return Column(
      children: [
        // Like
        _ActionButton(
          icon: isLiked ? Icons.favorite : Icons.favorite_border,
          label: _formatCount(vlog['likes'] as int),
          color: isLiked ? AppColors.error : Colors.white,
          onTap: () => widget.controller.toggleLike(vlog['id'] as String),
        ),
        const SizedBox(height: 20),

        // Comment
        _ActionButton(
          icon: Icons.comment_outlined,
          label: _formatCount((vlog['comments'] as int?) ?? 0),
          onTap: () => _showComments(),
        ),
        const SizedBox(height: 20),

        // Share
        _ActionButton(
          icon: Icons.share_outlined,
          label: _formatCount((vlog['shares'] as int?) ?? 0),
          onTap: () => widget.controller.shareVlog(vlog['id'] as String),
        ),
        const SizedBox(height: 20),

        // Gift
        _ActionButton(
          icon: Icons.card_giftcard_rounded,
          label: 'Gift',
          color: AppColors.giftPink,
          onTap: () => _showGiftPanel(),
        ),
      ],
    );
  }

  Widget _buildBottomInfo() {
    final vlog = widget.vlog;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // User info
        Row(
          children: [
            GestureDetector(
              onTap: () => Get.toNamed(
                AppRoutes.userProfile,
                arguments: {'userId': vlog['userId'] as String},
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(vlog['userAvatar'] as String),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vlog['userName'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    (vlog['timestamp'] as String?) ?? 'Just now',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            // Follow button
            Obx(() {
              final isFollowing =
                  widget.controller.isUserFollowing(vlog['userId'] as String);
              if (isFollowing) return const SizedBox();

              return GestureDetector(
                onTap: () =>
                    widget.controller.followUser(vlog['userId'] as String),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
              );
            }),
          ],
        ),
        const SizedBox(height: 12),

        // Caption
        Text(
          vlog['title'] as String,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),

        // Hashtags
        if (vlog['hashtags'] != null)
          Wrap(
            spacing: 8,
            children: (vlog['hashtags'] as List)
                .take(3)
                .map(
                  (tag) => Text(
                    '#$tag',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  void _showComments() {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.7,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text(
                    'Comments',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.grey),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.border, height: 1),

            // Comments list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 10,
                itemBuilder: (_, i) => _buildCommentItem(i),
              ),
            ),

            // Comment input
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      style: const TextStyle(color: AppColors.white),
                      decoration: InputDecoration(
                        hintText: 'Add a comment...',
                        hintStyle:
                            const TextStyle(color: AppColors.textSecondary),
                        filled: true,
                        fillColor: AppColors.inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(
                      Icons.send_rounded,
                      color: AppColors.primary,
                    ),
                    onPressed: () {
                      Get.back();
                      Get.snackbar(
                        'Comment Posted!',
                        'Your comment has been added.',
                        backgroundColor: AppColors.success,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                        duration: const Duration(seconds: 2),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildCommentItem(int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundImage:
                NetworkImage('https://i.pravatar.cc/150?img=$index'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'User ${index + 1}',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'This is a sample comment. Great vlog!',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Text(
                      '2h ago',
                      style: TextStyle(
                        color: AppColors.grey,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: () {
                        Get.snackbar(
                          'Reply',
                          'Replying to User ${index + 1}...',
                          backgroundColor: AppColors.primary,
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                          duration: const Duration(seconds: 1),
                        );
                      },
                      child: const Text(
                        'Reply',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.favorite_border,
              color: AppColors.grey,
              size: 18,
            ),
            onPressed: () {
              final reel = widget.vlog;
              widget.controller.toggleLike(reel['id'] as String);
            },
          ),
        ],
      ),
    );
  }

  void _showGiftPanel() {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;

    Get.bottomSheet(
      GiftPanel(
        userCoins: user?.coins,
        onGiftSelected: (gift) {
          widget.controller.sendGift(widget.vlog['id'] as String, gift);
          Get.back();
        },
        onClose: () => Get.back(),
      ),
      isScrollControlled: true,
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.color = Colors.white,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              shadows: [
                Shadow(
                  color: Colors.black,
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
