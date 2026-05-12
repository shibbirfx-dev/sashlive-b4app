import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gift_panel.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:video_player/video_player.dart';

import '../../auth/controllers/auth_controller.dart';
import '../controllers/reels_controller.dart';

/// Reels Screen - Full-screen vertical reel feed (Instagram Reels style)
class ReelsScreen extends GetView<ReelsController> {
  const ReelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Reels',
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            onPressed: () => Get.toNamed(AppRoutes.createReel),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.reels.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.reels.isEmpty) {
          return const Center(
            child: Text(
              'No reels available',
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshReels,
          child: PageView.builder(
            scrollDirection: Axis.vertical,
            controller: controller.pageController,
            onPageChanged: controller.onPageChanged,
            itemCount: controller.reels.length,
            itemBuilder: (context, index) {
              return _ReelItem(
                reel: controller.reels[index],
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

class _ReelItem extends StatefulWidget {
  final PostModel reel;
  final int index;
  final ReelsController controller;

  const _ReelItem({
    required this.reel,
    required this.index,
    required this.controller,
  });

  @override
  State<_ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<_ReelItem> {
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
              widget.reel.mediaUrls.isNotEmpty
                  ? widget.reel.mediaUrls.first
                  : 'https://picsum.photos/seed/reel_placeholder/400/700',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF0D0D0D),
                child: const Center(
                  child: Icon(
                    Icons.play_circle_outline_rounded,
                    color: Colors.white24,
                    size: 80,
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
                    Colors.black.withValues(alpha: 0.4),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.8),
                  ],
                  stops: const [0.0, 0.4, 1.0],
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
                  color: Colors.white.withValues(alpha: 0.9),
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

            // Music indicator
            if (widget.reel.caption.isNotEmpty)
              Positioned(
                bottom: 20,
                left: 12,
                right: 80,
                child: _buildMusicIndicator(),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildActionButtons() {
    final reel = widget.reel;
    final isLiked = widget.controller.isReelLiked(reel.id);

    return Column(
      children: [
        // Profile avatar
        GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.userProfile,
              arguments: {'userId': reel.userId}),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  image: DecorationImage(
                    image: NetworkImage(reel.userAvatar),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              // Follow button
              Obx(() {
                final isFollowing =
                    widget.controller.isUserFollowing(reel.userId);
                if (isFollowing) return const SizedBox();

                return Positioned(
                  bottom: -4,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child:
                          const Icon(Icons.add, color: Colors.white, size: 14),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Like
        _ActionButton(
          icon: isLiked ? Icons.favorite : Icons.favorite_border,
          label: _formatCount(reel.likes),
          color: isLiked ? AppColors.error : Colors.white,
          onTap: () => widget.controller.toggleLike(reel.id),
        ),
        const SizedBox(height: 20),

        // Comment
        _ActionButton(
          icon: Icons.comment_outlined,
          label: _formatCount(reel.comments),
          onTap: () => _showComments(),
        ),
        const SizedBox(height: 20),

        // Share
        _ActionButton(
          icon: Icons.share_outlined,
          label: _formatCount(reel.shares),
          onTap: () => widget.controller.shareReel(reel.id),
        ),
        const SizedBox(height: 20),

        // Gift
        _ActionButton(
          icon: Icons.card_giftcard_rounded,
          label: 'Gift',
          color: AppColors.giftPink,
          onTap: () => _showGiftPanel(),
        ),
        const SizedBox(height: 20),

        // More options
        _ActionButton(
          icon: Icons.more_vert_rounded,
          label: '',
          onTap: () => _showMoreOptions(),
        ),
      ],
    );
  }

  Widget _buildBottomInfo() {
    final reel = widget.reel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // User info
        Row(
          children: [
            Text(
              '@${reel.userName}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            // Follow button
            Obx(() {
              final isFollowing =
                  widget.controller.isUserFollowing(reel.userId);
              if (isFollowing) return const SizedBox();

              return GestureDetector(
                onTap: () => widget.controller.followUser(reel.userId),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 1.5),
                    borderRadius: BorderRadius.circular(4),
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
        const SizedBox(height: 8),

        // Caption
        Text(
          reel.caption,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),

        // Hashtags
        if (reel.tags.isNotEmpty)
          Wrap(
            spacing: 8,
            children: reel.tags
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

  Widget _buildMusicIndicator() {
    final reel = widget.reel;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.music_note_rounded, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              reel.caption.isNotEmpty ? reel.caption : 'Original Audio',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showComments() {
    Get.bottomSheet(
      _ReelCommentsSheet(reelId: widget.reel.id),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showGiftPanel() {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;

    Get.bottomSheet(
      GiftPanel(
        userCoins: user?.coins,
        onGiftSelected: (gift) {
          widget.controller.sendGift(widget.reel.id, gift);
          Get.back();
        },
        onClose: () => Get.back(),
      ),
      isScrollControlled: true,
    );
  }

  void _showMoreOptions() {
    final reel = widget.reel;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _OptionItem(
              icon: Icons.bookmark_border_rounded,
              label: 'Save',
              onTap: () {
                Get.back();
                Get.snackbar('Saved', 'Reel saved to your collection',
                    backgroundColor: AppColors.success,
                    colorText: Colors.white);
              },
            ),
            _OptionItem(
              icon: Icons.link_rounded,
              label: 'Copy Link',
              onTap: () {
                Get.back();
                Get.snackbar('Copied', 'Link copied to clipboard',
                    backgroundColor: AppColors.surface,
                    colorText: Colors.white);
              },
            ),
            _OptionItem(
              icon: Icons.report_outlined,
              label: 'Report',
              onTap: () {
                Get.back();
                widget.controller.reportReel(reel.id);
              },
            ),
            _OptionItem(
              icon: Icons.block_outlined,
              label: 'Not Interested',
              onTap: () {
                Get.back();
                Get.snackbar('Noted', 'We will show you less like this',
                    backgroundColor: AppColors.surface,
                    colorText: Colors.white);
              },
            ),
          ],
        ),
      ),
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(32),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              if (label.isNotEmpty) ...[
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
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _OptionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.white),
      title: Text(label, style: const TextStyle(color: AppColors.white)),
      onTap: onTap,
    );
  }
}

// ── Reel Comments Sheet ────────────────────────────────────────────────────────

class _ReelCommentsSheet extends StatefulWidget {
  final String reelId;
  const _ReelCommentsSheet({required this.reelId});

  @override
  State<_ReelCommentsSheet> createState() => _ReelCommentsSheetState();
}

class _ReelCommentsSheetState extends State<_ReelCommentsSheet> {
  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();
  String? _replyingToId;
  String? _replyingToName;

  final List<Map<String, dynamic>> _comments = [
    {
      'id': 'rc1',
      'userId': 'user_002',
      'userName': 'Luna Star ⭐',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'text': 'This reel is 🔥🔥🔥',
      'time': DateTime.now().subtract(const Duration(minutes: 8)),
      'likes': 24,
      'isLiked': false,
      'replies': <Map<String, dynamic>>[],
    },
    {
      'id': 'rc2',
      'userId': 'user_003',
      'userName': 'Alex Gamer 🎮',
      'avatar': 'https://i.pravatar.cc/150?img=8',
      'text': 'Incredible moves! How long did this take?',
      'time': DateTime.now().subtract(const Duration(minutes: 22)),
      'likes': 11,
      'isLiked': false,
      'replies': <Map<String, dynamic>>[],
    },
    {
      'id': 'rc3',
      'userId': 'user_004',
      'userName': 'Sofia 🌸',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'text': 'Followed! More content please 💕',
      'time': DateTime.now().subtract(const Duration(hours: 1)),
      'likes': 7,
      'isLiked': false,
      'replies': <Map<String, dynamic>>[],
    },
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;

    final user = Get.find<AuthController>().currentUser.value;
    final newComment = {
      'id': 'rc_${DateTime.now().millisecondsSinceEpoch}',
      'userId': user?.uid ?? 'me',
      'userName': user?.displayName ?? 'You',
      'avatar': user?.avatar ?? '',
      'text': text,
      'time': DateTime.now(),
      'likes': 0,
      'isLiked': false,
      'replies': <Map<String, dynamic>>[],
    };

    setState(() {
      if (_replyingToId != null) {
        final idx = _comments.indexWhere((c) => c['id'] == _replyingToId);
        if (idx != -1) {
          (_comments[idx]['replies'] as List).add(newComment);
        }
        _replyingToId = null;
        _replyingToName = null;
      } else {
        _comments.insert(0, newComment);
      }
      _ctrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Get.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                Text(
                  '${_comments.length} Comments',
                  style: const TextStyle(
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              itemCount: _comments.length,
              itemBuilder: (_, i) {
                final c = _comments[i];
                final replies =
                    (c['replies'] as List).cast<Map<String, dynamic>>();
                return _ReelCommentItem(
                  comment: c,
                  replies: replies,
                  onLike: () => setState(() {
                    c['isLiked'] = !(c['isLiked'] as bool);
                    c['likes'] =
                        (c['likes'] as int) + ((c['isLiked'] as bool) ? 1 : -1);
                  }),
                  onReply: () {
                    setState(() {
                      _replyingToId = c['id'] as String;
                      _replyingToName = c['userName'] as String;
                    });
                    _focusNode.requestFocus();
                  },
                );
              },
            ),
          ),

          // Reply indicator
          if (_replyingToId != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.primary.withValues(alpha: 0.08),
              child: Row(
                children: [
                  const Icon(Icons.reply_rounded,
                      color: AppColors.primary, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Replying to $_replyingToName',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() {
                      _replyingToId = null;
                      _replyingToName = null;
                    }),
                    child: const Icon(Icons.close_rounded,
                        color: AppColors.grey, size: 16),
                  ),
                ],
              ),
            ),

          // Input
          Container(
            padding: EdgeInsets.fromLTRB(
                12, 8, 12, MediaQuery.of(context).viewInsets.bottom + 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Obx(() {
                  final user = Get.find<AuthController>().currentUser.value;
                  return UserAvatar(url: user?.avatar ?? '', size: 32);
                }),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    focusNode: _focusNode,
                    style:
                        const TextStyle(color: AppColors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: _replyingToId != null
                          ? 'Write a reply...'
                          : 'Add a comment...',
                      hintStyle:
                          const TextStyle(color: AppColors.textSecondary),
                      filled: true,
                      fillColor: AppColors.inputFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _submit,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReelCommentItem extends StatefulWidget {
  final Map<String, dynamic> comment;
  final List<Map<String, dynamic>> replies;
  final VoidCallback onLike;
  final VoidCallback onReply;

  const _ReelCommentItem({
    required this.comment,
    required this.replies,
    required this.onLike,
    required this.onReply,
  });

  @override
  State<_ReelCommentItem> createState() => _ReelCommentItemState();
}

class _ReelCommentItemState extends State<_ReelCommentItem> {
  bool _showReplies = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.comment;
    final time = c['time'] as DateTime;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundImage: NetworkImage(c['avatar'] as String),
                backgroundColor: AppColors.surface,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c['userName'] as String,
                        style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text(c['text'] as String,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(timeago.format(time),
                            style: const TextStyle(
                                color: AppColors.grey, fontSize: 11)),
                        const SizedBox(width: 14),
                        GestureDetector(
                          onTap: widget.onReply,
                          child: const Text('Reply',
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: widget.onLike,
                child: Column(
                  children: [
                    Icon(
                      (c['isLiked'] as bool)
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: (c['isLiked'] as bool)
                          ? AppColors.error
                          : AppColors.grey,
                      size: 16,
                    ),
                    if ((c['likes'] as int) > 0)
                      Text('${c['likes']}',
                          style: const TextStyle(
                              color: AppColors.grey, fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),

          // Replies toggle
          if (widget.replies.isNotEmpty) ...[
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () => setState(() => _showReplies = !_showReplies),
              child: Padding(
                padding: const EdgeInsets.only(left: 42),
                child: Row(children: [
                  Container(width: 20, height: 1, color: AppColors.border),
                  const SizedBox(width: 6),
                  Text(
                    _showReplies
                        ? 'Hide replies'
                        : 'View ${widget.replies.length} repl${widget.replies.length == 1 ? 'y' : 'ies'}',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                ]),
              ),
            ),
          ],

          if (_showReplies)
            ...widget.replies.map((r) => Padding(
                  padding: const EdgeInsets.only(left: 42, top: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundImage: NetworkImage(r['avatar'] as String),
                        backgroundColor: AppColors.surface,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r['userName'] as String,
                                style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                            Text(r['text'] as String,
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }
}
