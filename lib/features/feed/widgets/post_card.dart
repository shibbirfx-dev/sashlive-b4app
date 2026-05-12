import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/services/social_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../auth/controllers/auth_controller.dart';
import '../controllers/feed_controller.dart';

class PostCard extends StatefulWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard>
    with SingleTickerProviderStateMixin {
  bool _showReactionPicker = false;
  String? _selectedReaction;
  bool _isSaved = false;
  late AnimationController _likeCtrl;
  late Animation<double> _likeScale;

  @override
  void initState() {
    super.initState();
    _likeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _likeScale = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _likeCtrl, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _likeCtrl.dispose();
    super.dispose();
  }

  void _handleLike() {
    HapticFeedback.lightImpact();
    final controller = Get.find<FeedController>();
    controller.likePost(widget.post.id);
    if (_selectedReaction == null) {
      setState(() => _selectedReaction = '❤️');
      _likeCtrl.forward().then((_) => _likeCtrl.reverse());
    } else {
      setState(() => _selectedReaction = null);
    }
  }

  void _onReactionSelect(String emoji) {
    setState(() {
      _selectedReaction = emoji;
      _showReactionPicker = false;
    });
    HapticFeedback.mediumImpact();
    _likeCtrl.forward().then((_) => _likeCtrl.reverse());
    Get.find<FeedController>()
        .likePost(widget.post.id); // Or a specific react method
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final isLiked = post.likedBy
        .contains(Get.find<AuthController>().currentUser.value?.uid);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.userProfile,
                      arguments: {'userId': post.userId}),
                  child: UserAvatar(url: post.userAvatar, size: 40),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.userName,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        timeago.format(post.createdAt),
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_horiz_rounded,
                      color: AppColors.grey),
                  onPressed: () => _showOptionsSheet(context),
                ),
              ],
            ),
          ),

          // Caption
          if (post.caption.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                post.caption,
                style: const TextStyle(color: AppColors.white, fontSize: 14),
              ),
            ),

          // Media
          if (post.mediaUrls.isNotEmpty)
            GestureDetector(
              onDoubleTap: _handleLike,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 400),
                width: double.infinity,
                child: CachedNetworkImage(
                  imageUrl: post.mediaUrls.first,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 200,
                    color: AppColors.card,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 200,
                    color: AppColors.card,
                    child:
                        const Icon(Icons.error_outline, color: AppColors.grey),
                  ),
                ),
              ),
            ),

          // Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Row(
                  children: [
                    ScaleTransition(
                      scale: _likeScale,
                      child: IconButton(
                        icon: Icon(
                          _selectedReaction != null || isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: _selectedReaction != null || isLiked
                              ? AppColors.error
                              : AppColors.white,
                        ),
                        onPressed: _handleLike,
                        onLongPress: () =>
                            setState(() => _showReactionPicker = true),
                      ),
                    ),
                    Text(
                      '${post.likes}',
                      style:
                          const TextStyle(color: AppColors.white, fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline_rounded,
                          color: AppColors.white),
                      onPressed: () =>
                          Get.toNamed(AppRoutes.postDetail, arguments: post),
                    ),
                    Text(
                      '${post.comments}',
                      style:
                          const TextStyle(color: AppColors.white, fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.send_rounded,
                          color: AppColors.white),
                      onPressed: () {
                        Get.find<FeedController>().sharePost(widget.post.id);
                        if (Get.isRegistered<SocialService>()) {
                          Get.find<SocialService>().sharePost(widget.post);
                        }
                      },
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        _isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: _isSaved ? AppColors.primary : AppColors.white,
                      ),
                      onPressed: () {
                        setState(() => _isSaved = !_isSaved);
                        Get.snackbar(
                          _isSaved ? '🔖 Saved' : 'Unsaved',
                          _isSaved
                              ? 'Post saved to your collection'
                              : 'Post removed from collection',
                          backgroundColor:
                              _isSaved ? AppColors.success : AppColors.surface,
                          colorText: AppColors.white,
                          duration: const Duration(seconds: 2),
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                    ),
                  ],
                ),
                if (_showReactionPicker)
                  Positioned(
                    bottom: 45,
                    left: 10,
                    child: _ReactionPicker(
                      onSelect: _onReactionSelect,
                      onDismiss: () =>
                          setState(() => _showReactionPicker = false),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showOptionsSheet(BuildContext context) {
    final user = Get.find<AuthController>().currentUser.value;
    final isOwn = widget.post.userId == user?.uid;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2))),
          if (isOwn)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              title: const Text('Delete Post',
                  style: TextStyle(color: AppColors.error)),
              onTap: () {
                Get.back();
                Get.find<FeedController>().deletePost(widget.post.id);
              },
            ),
          if (!isOwn) ...[
            ListTile(
              leading: const Icon(Icons.report_gmailerrorred_rounded,
                  color: AppColors.error),
              title: const Text('Report Post',
                  style: TextStyle(color: AppColors.white)),
              onTap: () {
                Get.back();
                Get.find<FeedController>()
                    .reportPost(widget.post.id, 'inappropriate');
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_remove_rounded,
                  color: AppColors.white),
              title: const Text('Unfollow User',
                  style: TextStyle(color: AppColors.white)),
              onTap: () => Get.back(),
            ),
          ],
          ListTile(
            leading: const Icon(Icons.bookmark_border_rounded,
                color: AppColors.white),
            title: Text(_isSaved ? 'Unsave Post' : 'Save Post',
                style: const TextStyle(color: AppColors.white)),
            onTap: () {
              Get.back();
              setState(() => _isSaved = !_isSaved);
              Get.snackbar(
                _isSaved ? '🔖 Saved' : 'Unsaved',
                _isSaved
                    ? 'Post saved to your collection'
                    : 'Post removed from collection',
                backgroundColor:
                    _isSaved ? AppColors.success : AppColors.surface,
                colorText: AppColors.white,
                duration: const Duration(seconds: 2),
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _ReactionPicker extends StatelessWidget {
  final Function(String) onSelect;
  final VoidCallback onDismiss;

  const _ReactionPicker({required this.onSelect, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final emojis = ['❤️', '😂', '😮', '😢', '🔥', '👏'];
    return GestureDetector(
      onTap: onDismiss,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 10,
                spreadRadius: 2),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: emojis
              .map(
                (e) => GestureDetector(
                  onTap: () => onSelect(e),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(e, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
