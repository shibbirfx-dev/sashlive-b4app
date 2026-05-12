import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/services/social_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../auth/controllers/auth_controller.dart';
import '../controllers/feed_controller.dart';

// ── Comment model ──────────────────────────────────────────────────────────────

class _Comment {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String text;
  final DateTime time;
  final List<_Comment> replies;
  final Map<String, int> reactions; // emoji → count
  bool isLiked = false;
  int likeCount;

  _Comment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.text,
    required this.time,
    this.replies = const [],
    Map<String, int>? reactions,
    this.likeCount = 0,
  }) : reactions = reactions ?? {};
}

// ── Screen ─────────────────────────────────────────────────────────────────────

class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _parseRepo = ParseRepository.to;
  final _commentCtrl = TextEditingController();
  bool _isLiked = false;
  bool _isSaved = false;
  final bool _isSubmitting = false;
  String? _replyingToId;
  String? _replyingToName;
  final FocusNode _focusNode = FocusNode();

  late List<_Comment> _comments;

  @override
  void initState() {
    super.initState();
    _comments = _buildMockComments();
  }

  List<_Comment> _buildMockComments() => [
        _Comment(
          id: 'c1',
          userId: 'user_002',
          userName: 'Luna Star ⭐',
          userAvatar: 'https://i.pravatar.cc/150?img=5',
          text: 'Amazing post! 🔥',
          time: DateTime.now().subtract(const Duration(minutes: 5)),
          likeCount: 12,
          replies: [
            _Comment(
              id: 'c1r1',
              userId: 'user_003',
              userName: 'Alex Gamer',
              userAvatar: 'https://i.pravatar.cc/150?img=8',
              text: 'Totally agree! 💯',
              time: DateTime.now().subtract(const Duration(minutes: 3)),
              likeCount: 4,
            ),
          ],
        ),
        _Comment(
          id: 'c2',
          userId: 'user_004',
          userName: 'Sofia 🌸',
          userAvatar: 'https://i.pravatar.cc/150?img=9',
          text: 'Love this content, keep it up! 💕',
          time: DateTime.now().subtract(const Duration(minutes: 12)),
          likeCount: 8,
          replies: [],
        ),
        _Comment(
          id: 'c3',
          userId: 'user_005',
          userName: 'Kai 🎮',
          userAvatar: 'https://i.pravatar.cc/150?img=12',
          text: 'So beautiful 😍',
          time: DateTime.now().subtract(const Duration(hours: 1)),
          likeCount: 3,
          replies: [],
        ),
      ];

  @override
  void dispose() {
    _commentCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ── Actions ──────────────────────────────────────────────────────────────────

  Future<void> _submitComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;

    final user = Get.find<AuthController>().currentUser.value;
    final newComment = _Comment(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      userId: user?.uid ?? 'me',
      userName: user?.displayName ?? 'You',
      userAvatar: user?.avatar ?? '',
      text: text,
      time: DateTime.now(),
    );

    setState(() {
      if (_replyingToId != null) {
        // Add as reply
        final idx = _comments.indexWhere((c) => c.id == _replyingToId);
        if (idx != -1) {
          _comments[idx].replies.add(newComment);
        }
        _replyingToId = null;
        _replyingToName = null;
      } else {
        _comments.insert(0, newComment);
      }
      _commentCtrl.clear();
    });

    // Persist to Parse in production
    if (!MockService.enabled) {
      final raw = Get.arguments;
      final post = raw is PostModel
          ? raw
          : (raw is Map<String, dynamic> ? PostModel.fromMap(raw) : null);
      if (post != null) {
        await _parseRepo.create('post_comments', {
          'postId': post.id,
          'userId': user?.uid ?? '',
          'userName': user?.displayName ?? '',
          'userAvatar': user?.avatar ?? '',
          'text': text,
          'parentId': _replyingToId,
          'likeCount': 0,
          'createdAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        });
      }
    }

    HapticFeedback.lightImpact();
  }

  void _startReply(_Comment comment) {
    setState(() {
      _replyingToId = comment.id;
      _replyingToName = comment.userName;
    });
    _focusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _replyingToId = null;
      _replyingToName = null;
    });
    _focusNode.unfocus();
  }

  void _toggleCommentLike(_Comment comment) {
    setState(() {
      comment.isLiked = !comment.isLiked;
      comment.likeCount += comment.isLiked ? 1 : -1;
    });
    HapticFeedback.lightImpact();
  }

  void _showCommentOptions(_Comment comment) {
    final user = Get.find<AuthController>().currentUser.value;
    final isOwn = comment.userId == user?.uid;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            if (isOwn)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.error),
                title: const Text('Delete Comment',
                    style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Get.back();
                  setState(
                      () => _comments.removeWhere((c) => c.id == comment.id));
                },
              ),
            ListTile(
              leading: const Icon(Icons.reply_rounded, color: AppColors.white),
              title:
                  const Text('Reply', style: TextStyle(color: AppColors.white)),
              onTap: () {
                Get.back();
                _startReply(comment);
              },
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined, color: AppColors.grey),
              title:
                  const Text('Report', style: TextStyle(color: AppColors.grey)),
              onTap: () {
                Get.back();
                Get.toNamed(AppRoutes.reportUser, arguments: {
                  'targetId': comment.id,
                  'targetType': 'comment',
                  'userName': comment.userName,
                });
              },
            ),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Accept both a PostModel directly and a Map (e.g. from deep-link service)
    final raw = Get.arguments;
    final PostModel? post = raw is PostModel
        ? raw
        : (raw is Map<String, dynamic> ? PostModel.fromMap(raw) : null);

    if (post == null) {
      return const Scaffold(body: Center(child: Text('Post not found')));
    }

    final totalComments = _comments.fold<int>(
      0,
      (sum, c) => sum + 1 + c.replies.length,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Post'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              if (Get.isRegistered<SocialService>()) {
                Get.find<SocialService>().sharePost(post);
              }
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            color: AppColors.surface,
            onSelected: (v) {
              if (v == 'save') {
                setState(() => _isSaved = !_isSaved);
                Get.snackbar(
                  _isSaved ? '🔖 Saved' : 'Unsaved',
                  _isSaved ? 'Post saved to your collection' : 'Post removed',
                  backgroundColor: AppColors.success,
                  colorText: Colors.white,
                );
              } else if (v == 'report') {
                Get.toNamed(AppRoutes.reportUser, arguments: {
                  'targetId': post.id,
                  'targetType': 'post',
                  'userName': post.userName,
                });
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'save',
                child: Row(children: [
                  Icon(
                      _isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: AppColors.white,
                      size: 18),
                  const SizedBox(width: 8),
                  Text(_isSaved ? 'Unsave Post' : 'Save Post',
                      style: const TextStyle(color: AppColors.white)),
                ]),
              ),
              const PopupMenuItem(
                value: 'report',
                child: Row(children: [
                  Icon(Icons.flag_outlined, color: AppColors.error, size: 18),
                  SizedBox(width: 8),
                  Text('Report', style: TextStyle(color: AppColors.error)),
                ]),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                // ── Post content ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // User header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => Get.toNamed(AppRoutes.userProfile,
                                  arguments: {'userId': post.userId}),
                              child: UserAvatar(url: post.userAvatar, size: 44),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(post.userName,
                                      style: const TextStyle(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15)),
                                  Text(timeago.format(post.createdAt),
                                      style: const TextStyle(
                                          color: AppColors.grey, fontSize: 12)),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {},
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text('Follow',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Caption
                      if (post.caption.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(post.caption,
                              style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 15,
                                  height: 1.5)),
                        ),

                      // Media
                      if (post.mediaUrls.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 300,
                          child: PageView.builder(
                            itemCount: post.mediaUrls.length,
                            itemBuilder: (_, i) => CachedNetworkImage(
                              imageUrl: post.mediaUrls[i],
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                color: AppColors.surface,
                                child: const Center(
                                    child: CircularProgressIndicator(
                                        color: AppColors.primary)),
                              ),
                              errorWidget: (_, __, ___) => Container(
                                color: AppColors.surface,
                                child: const Icon(Icons.image_rounded,
                                    color: AppColors.grey, size: 48),
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 12),

                      // Action bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          children: [
                            _ActionBtn(
                              icon: _isLiked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              label: '${post.likes + (_isLiked ? 1 : 0)}',
                              color:
                                  _isLiked ? AppColors.error : AppColors.grey,
                              onTap: () {
                                setState(() => _isLiked = !_isLiked);
                                HapticFeedback.lightImpact();
                                Get.find<FeedController>().likePost(post.id);
                              },
                            ),
                            const SizedBox(width: 20),
                            _ActionBtn(
                              icon: Icons.chat_bubble_outline_rounded,
                              label: '$totalComments',
                              onTap: () => _focusNode.requestFocus(),
                            ),
                            const SizedBox(width: 20),
                            _ActionBtn(
                              icon: Icons.card_giftcard_rounded,
                              label: '${post.gifts}',
                              color: AppColors.giftPink,
                              onTap: () {},
                            ),
                            const SizedBox(width: 20),
                            _ActionBtn(
                              icon: Icons.send_rounded,
                              label: '${post.shares}',
                              onTap: () {
                                Get.find<FeedController>().sharePost(post.id);
                                if (Get.isRegistered<SocialService>()) {
                                  Get.find<SocialService>().sharePost(post);
                                }
                              },
                            ),
                            const Spacer(),
                            _ActionBtn(
                              icon: _isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              label: '',
                              color:
                                  _isSaved ? AppColors.primary : AppColors.grey,
                              onTap: () => setState(() => _isSaved = !_isSaved),
                            ),
                          ],
                        ),
                      ),

                      const Divider(color: AppColors.divider, height: 24),

                      // Comments header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          children: [
                            Text('$totalComments Comments',
                                style: const TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15)),
                            const Spacer(),
                            // Sort button
                            GestureDetector(
                              onTap: () {},
                              child: const Row(children: [
                                Icon(Icons.sort_rounded,
                                    color: AppColors.grey, size: 16),
                                SizedBox(width: 4),
                                Text('Top',
                                    style: TextStyle(
                                        color: AppColors.grey, fontSize: 12)),
                              ]),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),

                // ── Comments list ─────────────────────────────────────────
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      if (i >= _comments.length) {
                        return const SizedBox(height: 100);
                      }
                      return _CommentThread(
                        comment: _comments[i],
                        onLike: () => _toggleCommentLike(_comments[i]),
                        onReply: () => _startReply(_comments[i]),
                        onLongPress: () => _showCommentOptions(_comments[i]),
                        onReplyLike: (reply) => _toggleCommentLike(reply),
                        onReplyLongPress: (reply) => _showCommentOptions(reply),
                      );
                    },
                    childCount: _comments.length + 1,
                  ),
                ),
              ],
            ),
          ),

          // ── Comment input ─────────────────────────────────────────────────
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Reply indicator
                if (_replyingToId != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                          onTap: _cancelReply,
                          child: const Icon(Icons.close_rounded,
                              color: AppColors.grey, size: 16),
                        ),
                      ],
                    ),
                  ),

                // Input row
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      12, 8, 12, MediaQuery.of(context).viewInsets.bottom + 16),
                  child: Row(
                    children: [
                      Obx(() {
                        final user =
                            Get.find<AuthController>().currentUser.value;
                        return UserAvatar(url: user?.avatar ?? '', size: 34);
                      }),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.inputFill,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: TextField(
                            controller: _commentCtrl,
                            focusNode: _focusNode,
                            style: const TextStyle(
                                color: AppColors.white, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: _replyingToId != null
                                  ? 'Write a reply...'
                                  : 'Add a comment...',
                              hintStyle:
                                  const TextStyle(color: AppColors.hintText),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                            ),
                            onSubmitted: (_) => _submitComment(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _isSubmitting ? null : _submitComment,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: _isSubmitting
                                ? null
                                : AppColors.primaryGradient,
                            color: _isSubmitting ? AppColors.border : null,
                            shape: BoxShape.circle,
                          ),
                          child: _isSubmitting
                              ? const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.send_rounded,
                                  color: Colors.white, size: 18),
                        ),
                      ),
                    ],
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

// ── Comment Thread (with replies) ─────────────────────────────────────────────

class _CommentThread extends StatefulWidget {
  final _Comment comment;
  final VoidCallback onLike;
  final VoidCallback onReply;
  final VoidCallback onLongPress;
  final Function(_Comment) onReplyLike;
  final Function(_Comment) onReplyLongPress;

  const _CommentThread({
    required this.comment,
    required this.onLike,
    required this.onReply,
    required this.onLongPress,
    required this.onReplyLike,
    required this.onReplyLongPress,
  });

  @override
  State<_CommentThread> createState() => _CommentThreadState();
}

class _CommentThreadState extends State<_CommentThread> {
  bool _showReplies = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.comment;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main comment
          _CommentBubble(
            comment: c,
            onLike: widget.onLike,
            onReply: widget.onReply,
            onLongPress: widget.onLongPress,
          ),

          // Replies toggle
          if (c.replies.isNotEmpty) ...[
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () => setState(() => _showReplies = !_showReplies),
              child: Padding(
                padding: const EdgeInsets.only(left: 44),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 1,
                      color: AppColors.border,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _showReplies
                          ? 'Hide replies'
                          : 'View ${c.replies.length} repl${c.replies.length == 1 ? 'y' : 'ies'}',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      _showReplies
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.primary,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Replies list
          if (_showReplies && c.replies.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...c.replies.map((reply) => Padding(
                  padding: const EdgeInsets.only(left: 44, bottom: 10),
                  child: _CommentBubble(
                    comment: reply,
                    isReply: true,
                    onLike: () => widget.onReplyLike(reply),
                    onReply: widget.onReply,
                    onLongPress: () => widget.onReplyLongPress(reply),
                  ),
                )),
          ],
        ],
      ),
    );
  }
}

// ── Comment Bubble ─────────────────────────────────────────────────────────────

class _CommentBubble extends StatelessWidget {
  final _Comment comment;
  final bool isReply;
  final VoidCallback onLike;
  final VoidCallback onReply;
  final VoidCallback onLongPress;

  const _CommentBubble({
    required this.comment,
    this.isReply = false,
    required this.onLike,
    required this.onReply,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.userProfile,
                arguments: {'userId': comment.userId}),
            child: UserAvatar(url: comment.userAvatar, size: isReply ? 28 : 34),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comment.userName,
                        style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        comment.text,
                        style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      timeago.format(comment.time),
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 11),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: onLike,
                      child: Row(children: [
                        Icon(
                          comment.isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: comment.isLiked
                              ? AppColors.error
                              : AppColors.grey,
                          size: 14,
                        ),
                        if (comment.likeCount > 0) ...[
                          const SizedBox(width: 3),
                          Text(
                            '${comment.likeCount}',
                            style: TextStyle(
                                color: comment.isLiked
                                    ? AppColors.error
                                    : AppColors.grey,
                                fontSize: 11),
                          ),
                        ],
                      ]),
                    ),
                    if (!isReply) ...[
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: onReply,
                        child: const Text(
                          'Reply',
                          style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 11,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Action button ──────────────────────────────────────────────────────────────

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    this.color = AppColors.grey,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(label, style: TextStyle(color: color, fontSize: 13)),
            ],
          ],
        ),
      );
}
