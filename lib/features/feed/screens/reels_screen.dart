import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gift_panel.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import '../controllers/feed_controller.dart';

// This file is a feed-embedded reels widget; the routable ReelsScreen
// lives in features/reels/screens/reels_screen.dart.
class FeedReelsTabWidget extends StatefulWidget {
  const FeedReelsTabWidget({super.key});

  @override
  State<FeedReelsTabWidget> createState() => _FeedReelsTabWidgetState();
}

class _FeedReelsTabWidgetState extends State<FeedReelsTabWidget> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FeedController>();
    return Obx(() {
      if (controller.reels.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.video_library_outlined,
                size: 64,
                color: AppColors.border,
              ),
              SizedBox(height: 16),
              Text(
                'No reels yet',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        );
      }
      return PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemCount: controller.reels.length,
        itemBuilder: (context, index) => _ReelItem(
          post: controller.reels[index],
          isActive: index == _currentIndex,
        ),
      );
    });
  }
}

class _ReelItem extends StatefulWidget {
  final PostModel post;
  final bool isActive;

  const _ReelItem({required this.post, required this.isActive});

  @override
  State<_ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<_ReelItem> {
  bool _isLiked = false;
  bool _isFollowing = false;
  bool _showGiftPanel = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Video placeholder (mock mode - no video_player package)
        Container(
          color: AppColors.surface,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.play_circle_outline_rounded,
                  color: AppColors.primary,
                  size: 80,
                ),
                const SizedBox(height: 12),
                Text(
                  widget.post.caption.isNotEmpty ? widget.post.caption : 'Reel',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),

        // Gradient overlay
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, Color(0xCC000000)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        // Right side actions
        Positioned(
          right: 12,
          bottom: 120,
          child: Column(
            children: [
              _ActionBtn(
                icon: _isLiked
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                label: _formatCount(widget.post.likes + (_isLiked ? 1 : 0)),
                color: _isLiked ? AppColors.error : AppColors.white,
                onTap: () {
                  setState(() => _isLiked = !_isLiked);
                  Get.find<FeedController>().likePost(widget.post.id);
                },
              ),
              const SizedBox(height: 20),
              _ActionBtn(
                icon: Icons.chat_bubble_outline_rounded,
                label: _formatCount(widget.post.comments),
                onTap: () =>
                    Get.toNamed(AppRoutes.postDetail, arguments: widget.post),
              ),
              const SizedBox(height: 20),
              _ActionBtn(
                icon: Icons.card_giftcard_rounded,
                label: 'Gift',
                color: AppColors.giftPink,
                onTap: () => setState(() => _showGiftPanel = !_showGiftPanel),
              ),
              const SizedBox(height: 20),
              _ActionBtn(
                icon: Icons.share_rounded,
                label: 'Share',
                onTap: () {},
              ),
              const SizedBox(height: 20),
              _ActionBtn(
                icon: Icons.people_rounded,
                label: 'Duet',
                color: AppColors.secondary,
                onTap: () => Get.toNamed(AppRoutes.duetReel),
              ),
              const SizedBox(height: 20),
              // Music disc
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                  color: AppColors.surface,
                ),
                child: const Icon(
                  Icons.music_note_rounded,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ),

        // Bottom info
        Positioned(
          bottom: 0,
          left: 0,
          right: 80,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    UserAvatar(url: widget.post.userAvatar, size: 36),
                    const SizedBox(width: 10),
                    Text(
                      widget.post.userName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => setState(() => _isFollowing = !_isFollowing),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _isFollowing
                                ? AppColors.primary
                                : AppColors.white,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          color: _isFollowing
                              ? AppColors.primary.withValues(alpha: 0.15)
                              : Colors.transparent,
                        ),
                        child: Text(
                          _isFollowing ? 'Following' : 'Follow',
                          style: TextStyle(
                            color: _isFollowing
                                ? AppColors.primary
                                : AppColors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.post.caption,
                  style: const TextStyle(color: AppColors.white, fontSize: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.post.musicName != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.music_note_rounded,
                        color: AppColors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.post.musicName!,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),

        // Gift panel
        if (_showGiftPanel)
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: GiftPanel(
              onGiftSelected: (gift) => setState(() => _showGiftPanel = false),
              onClose: () => setState(() => _showGiftPanel = false),
            ),
          ),
      ],
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    this.color = AppColors.white,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
