import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gift_panel.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import 'package:sashlive/features/feed/controllers/feed_controller.dart';

// --- Mock data ----------------------------------------------------------------
const _stories = [
  {
    'uid': 'mock_user_002',
    'name': 'Luna Star',
    'avatar': 'https://i.pravatar.cc/150?img=5',
    'hasNew': true,
    'isLive': true,
  },
  {
    'uid': 'mock_user_004',
    'name': 'Sofia',
    'avatar': 'https://i.pravatar.cc/150?img=9',
    'hasNew': true,
    'isLive': false,
  },
  {
    'uid': 'mock_user_005',
    'name': 'Kai',
    'avatar': 'https://i.pravatar.cc/150?img=12',
    'hasNew': true,
    'isLive': true,
  },
  {
    'uid': 'mock_user_003',
    'name': 'Alex',
    'avatar': 'https://i.pravatar.cc/150?img=8',
    'hasNew': false,
    'isLive': false,
  },
  {
    'uid': 'mock_user_006',
    'name': 'Mia',
    'avatar': 'https://i.pravatar.cc/150?img=47',
    'hasNew': true,
    'isLive': false,
  },
  {
    'uid': 'mock_user_007',
    'name': 'Jake',
    'avatar': 'https://i.pravatar.cc/150?img=33',
    'hasNew': false,
    'isLive': false,
  },
  {
    'uid': 'mock_user_008',
    'name': 'Zara',
    'avatar': 'https://i.pravatar.cc/150?img=44',
    'hasNew': true,
    'isLive': false,
  },
];

const _hotTopics = [
  '#DailyLife',
  '#LiveStreaming',
  '#Dance',
  '#Gaming',
  '#Music',
  '#Travel',
  '#Fashion',
  '#Fitness',
  '#Food',
  '#Art',
  '#Comedy',
  '#Pets',
];

const _trendingHashtags = [
  {'tag': '#DailyLife', 'posts': '128K', 'emoji': '🌟'},
  {'tag': '#LiveStreaming', 'posts': '95K', 'emoji': '🎥'},
  {'tag': '#Dance', 'posts': '87K', 'emoji': '💃'},
  {'tag': '#Gaming', 'posts': '76K', 'emoji': '🎮'},
  {'tag': '#Music', 'posts': '64K', 'emoji': '🎵'},
  {'tag': '#Travel', 'posts': '52K', 'emoji': '✈️'},
];

const _topCreators = [
  {
    'name': 'Luna Star',
    'avatar': 'https://i.pravatar.cc/150?img=5',
    'followers': '2.4M',
    'isLive': true,
    'vipLevel': 5,
  },
  {
    'name': 'Alex Gamer',
    'avatar': 'https://i.pravatar.cc/150?img=8',
    'followers': '1.8M',
    'isLive': false,
    'vipLevel': 4,
  },
  {
    'name': 'Sofia',
    'avatar': 'https://i.pravatar.cc/150?img=9',
    'followers': '1.2M',
    'isLive': true,
    'vipLevel': 3,
  },
  {
    'name': 'Kai',
    'avatar': 'https://i.pravatar.cc/150?img=12',
    'followers': '980K',
    'isLive': false,
    'vipLevel': 3,
  },
  {
    'name': 'Mia Rose',
    'avatar': 'https://i.pravatar.cc/150?img=15',
    'followers': '750K',
    'isLive': false,
    'vipLevel': 2,
  },
];

const _reactions = ['❤️', '😂', '😮', '😢', '😡', '😍'];

// --- Screen -------------------------------------------------------------------
class SquareScreen extends StatefulWidget {
  const SquareScreen({super.key});
  @override
  State<SquareScreen> createState() => _SquareScreenState();
}

class _SquareScreenState extends State<SquareScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _searchCtrl = TextEditingController();
  bool _showSearch = false;
  String _searchQuery = '';
  String? _activeHashtag;
  final Set<String> _savedPosts = {};
  // Track reactions per post: postId -> emoji
  final Map<String, String> _postReactions = {};
  // Track coin tips per post
  final Map<String, int> _postTips = {};
  // Activity feed unread count (kept for future use)
  // int _activityCount = 3;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 5, vsync: this, initialIndex: 1);
    _tabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<PostModel> get _filteredPosts {
    var posts = List<PostModel>.from(Get.find<FeedController>().feedPosts);
    if (_activeHashtag != null) {
      final tag = _activeHashtag!.replaceAll('#', '').toLowerCase();
      posts = posts
          .where((p) => p.tags.any((t) => t.toLowerCase() == tag))
          .toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      posts = posts
          .where(
            (p) =>
                p.caption.toLowerCase().contains(q) ||
                p.userName.toLowerCase().contains(q) ||
                p.tags.any((t) => t.toLowerCase().contains(q)),
          )
          .toList();
    }
    switch (_tabCtrl.index) {
      case 0:
        break; // Following
      case 1: // Video — filter to video/reel posts
        posts = posts
            .where((p) => p.type == PostType.reel || p.type == PostType.video)
            .toList();
        break;
      case 2: // Square — shuffle for discovery
        posts.shuffle(math.Random(42));
        break;
      case 3: // Hot
        posts.sort(
          (a, b) => (b.likes + b.comments * 3 + b.shares * 2)
              .compareTo(a.likes + a.comments * 3 + a.shares * 2),
        );
        break;
      case 4: // New
        posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }
    return posts;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            floating: true,
            snap: true,
            pinned: false,
            elevation: 0,
            titleSpacing: 0,
            title: _showSearch
                ? _SearchBar(
                    ctrl: _searchCtrl,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    onClose: () => setState(() {
                      _showSearch = false;
                      _searchQuery = '';
                      _searchCtrl.clear();
                    }),
                  )
                : _AppBarTitle(
                    activeHashtag: _activeHashtag,
                    onClearHashtag: () => setState(() => _activeHashtag = null),
                  ),
            actions: [
              if (!_showSearch) ...[
                // Search icon (matching reference)
                IconButton(
                  icon: const Icon(
                    Icons.search_rounded,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                  ),
                  onPressed: () => setState(() => _showSearch = true),
                ),
                // Camera icon (matching reference — for creating content)
                IconButton(
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                  ),
                  onPressed: () => Get.toNamed(AppRoutes.createPost),
                  onLongPress: () => Get.bottomSheet(
                    const _ActivitySheet(),
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                  ),
                ),
              ],
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(44),
              child: _TabBar(ctrl: _tabCtrl),
            ),
          ),
        ],
        body: Obx(() => TabBarView(
              controller: _tabCtrl,
              children: List.generate(5, (tabIdx) {
                // New tab order: Following=0, Video=1, Square=2, Hot=3, New=4
                if (tabIdx == 1) {
                  // Video tab → full-screen TikTok-style vertical video feed (DEFAULT)
                  return _VideoFeedBody(
                    posts: _filteredPosts
                        .where((p) =>
                            p.type == PostType.reel || p.type == PostType.video)
                        .toList(),
                    savedPosts: _savedPosts,
                    onSave: _toggleSave,
                  );
                }
                if (tabIdx == 3) {
                  // Hot tab → show trending section first
                  return _HotFeedBody(
                    posts: _filteredPosts,
                    savedPosts: _savedPosts,
                    postReactions: _postReactions,
                    postTips: _postTips,
                    onSave: _toggleSave,
                    onReact: _onReact,
                    onTip: _onTip,
                    onHashtagTap: (tag) => setState(() => _activeHashtag = tag),
                    stories: _stories,
                    hotTopics: _hotTopics,
                    trendingHashtags: _trendingHashtags,
                    topCreators: _topCreators,
                  );
                }
                return _FeedBody(
                  posts: _filteredPosts,
                  savedPosts: _savedPosts,
                  postReactions: _postReactions,
                  postTips: _postTips,
                  onSave: _toggleSave,
                  onReact: _onReact,
                  onTip: _onTip,
                  onHashtagTap: (tag) => setState(() => _activeHashtag = tag),
                  stories: _stories,
                  hotTopics: _hotTopics,
                  showStories: tabIdx == 0,
                  showTopics: tabIdx <= 2,
                  showTopCreators: tabIdx == 0,
                );
              }),
            )),
      ),
      floatingActionButton: _CreateFab(),
    );
  }

  void _toggleSave(String id) => setState(() {
        _savedPosts.contains(id) ? _savedPosts.remove(id) : _savedPosts.add(id);
      });

  void _onReact(String postId, String emoji) => setState(() {
        if (emoji.isEmpty) {
          _postReactions.remove(postId);
        } else {
          _postReactions[postId] = emoji;
        }
      });

  void _onTip(String postId, int coins) {
    final mock = MockService.enabled ? Get.find<MockService>() : null;
    if (mock != null && !mock.spendCoins(coins)) {
      Get.snackbar(
        'Not Enough Coins',
        'You need $coins coins',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return;
    }
    setState(() => _postTips[postId] = (_postTips[postId] ?? 0) + coins);
    Get.snackbar(
      'Tip Sent!',
      'You tipped $coins coins',
      backgroundColor: AppColors.coinGold.withValues(alpha: 0.9),
      colorText: Colors.black,
      duration: const Duration(seconds: 2),
    );
  }
}

// --- App Bar Title ------------------------------------------------------------
class _AppBarTitle extends StatelessWidget {
  final String? activeHashtag;
  final VoidCallback onClearHashtag;
  const _AppBarTitle({this.activeHashtag, required this.onClearHashtag});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
            child: const Text(
              'Square',
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ),
          if (activeHashtag != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onClearHashtag,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activeHashtag!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.close_rounded,
                        color: Colors.white, size: 14),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// --- Tab Bar ------------------------------------------------------------------
class _TabBar extends StatelessWidget {
  final TabController ctrl;
  const _TabBar({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: ctrl,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      // White indicator for video-overlay style (matches reference)
      indicatorColor: Colors.white,
      indicatorWeight: 2.5,
      indicatorSize: TabBarIndicatorSize.label,
      labelColor: Colors.white,
      unselectedLabelColor: Colors.white60,
      labelStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        fontFamily: 'Poppins',
        shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        fontFamily: 'Poppins',
        shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      tabs: const [
        Tab(text: 'Following'),
        Tab(text: 'Video'),
        Tab(text: 'Square'),
        Tab(text: 'Hot'),
        Tab(text: 'New'),
      ],
    );
  }
}

// --- Search Bar ---------------------------------------------------------------
class _SearchBar extends StatelessWidget {
  final TextEditingController ctrl;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;
  const _SearchBar({
    required this.ctrl,
    required this.onChanged,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(18),
              ),
              child: TextField(
                controller: ctrl,
                autofocus: true,
                style: const TextStyle(color: AppColors.white, fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'Search posts, users, hashtags...',
                  hintStyle: TextStyle(color: AppColors.hintText, fontSize: 13),
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search_rounded,
                      color: AppColors.grey, size: 18),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onChanged: onChanged,
              ),
            ),
          ),
          TextButton(
            onPressed: onClose,
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.primary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Video Feed Body (TikTok-style full-screen vertical scroll) ---------------
class _VideoFeedBody extends StatefulWidget {
  final List<PostModel> posts;
  final Set<String> savedPosts;
  final ValueChanged<String> onSave;

  const _VideoFeedBody({
    required this.posts,
    required this.savedPosts,
    required this.onSave,
  });

  @override
  State<_VideoFeedBody> createState() => _VideoFeedBodyState();
}

class _VideoFeedBodyState extends State<_VideoFeedBody> {
  final PageController _pageCtrl = PageController();
  final Map<int, bool> _likedPosts = {};
  final Map<int, int> _likeCounts = {};

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  List<PostModel> get _videoPosts {
    if (widget.posts.isNotEmpty) return widget.posts;
    return Get.find<FeedController>().reels;
  }

  @override
  Widget build(BuildContext context) {
    final posts = _videoPosts;
    if (posts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.play_circle_outline_rounded,
                size: 64, color: AppColors.grey),
            SizedBox(height: 16),
            Text('No videos yet',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
            SizedBox(height: 8),
            Text('Follow creators to see their videos here',
                style: TextStyle(color: AppColors.grey, fontSize: 13)),
          ],
        ),
      );
    }

    return PageView.builder(
      controller: _pageCtrl,
      scrollDirection: Axis.vertical,
      onPageChanged: (i) => setState(() {}),
      itemCount: posts.length,
      itemBuilder: (_, i) {
        final post = posts[i];
        final isLiked = _likedPosts[i] ?? false;
        final likeCount = _likeCounts[i] ?? post.likes;

        return _VideoItem(
          post: post,
          isLiked: isLiked,
          likeCount: likeCount,
          isSaved: widget.savedPosts.contains(post.id),
          onLike: () => setState(() {
            _likedPosts[i] = !isLiked;
            _likeCounts[i] = likeCount + (isLiked ? -1 : 1);
          }),
          onSave: () => widget.onSave(post.id),
          onComment: () => _showComments(post),
          onShare: () => Get.snackbar(
            '🔗 Shared!',
            'Video link copied to clipboard',
            backgroundColor: AppColors.surface,
            colorText: AppColors.white,
          ),
          onGift: () => _showGiftPanel(post),
          onFollow: () => Get.snackbar(
            '✅ Following',
            'You are now following @${post.userName}',
            backgroundColor: AppColors.success,
            colorText: AppColors.white,
          ),
          onTranslate: () => Get.snackbar(
            '🌐 Translation',
            'Translation feature coming soon',
            backgroundColor: AppColors.surface,
            colorText: AppColors.white,
          ),
        );
      },
    );
  }

  void _showComments(PostModel post) {
    Get.bottomSheet(
      _VideoCommentsSheet(post: post),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showGiftPanel(PostModel post) {
    Get.bottomSheet(
      GiftPanel(
        onGiftSelected: (gift) {
          Get.back();
          Get.snackbar(
            '🎁 Gift Sent!',
            'You sent ${gift.name} to @${post.userName}',
            backgroundColor: AppColors.giftPink.withValues(alpha: 0.9),
            colorText: Colors.white,
          );
        },
        onClose: () => Get.back(),
      ),
      isScrollControlled: true,
    );
  }
}

// --- Video Item (single full-screen video card) --------------------------------
class _VideoItem extends StatelessWidget {
  final PostModel post;
  final bool isLiked;
  final int likeCount;
  final bool isSaved;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onGift;
  final VoidCallback onFollow;
  final VoidCallback onTranslate;

  const _VideoItem({
    required this.post,
    required this.isLiked,
    required this.likeCount,
    required this.isSaved,
    required this.onLike,
    required this.onSave,
    required this.onComment,
    required this.onShare,
    required this.onGift,
    required this.onFollow,
    required this.onTranslate,
  });

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Video background (thumbnail)
        post.mediaUrls.isNotEmpty
            ? Image.network(
                post.mediaUrls.first,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1A0A2E), Color(0xFF0D0D1A)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.play_circle_outline_rounded,
                        color: Colors.white24, size: 80),
                  ),
                ),
              )
            : Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A0A2E), Color(0xFF0D0D1A)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.play_circle_outline_rounded,
                      color: Colors.white24, size: 80),
                ),
              ),

        // Gradient overlays
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.3),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.85),
              ],
              stops: const [0.0, 0.4, 1.0],
            ),
          ),
        ),

        // Top-right: Red envelope gift button with ×close + +5 badge
        // Matches reference image exactly
        Positioned(
          top: 56,
          right: 12,
          child: Column(
            children: [
              // Close button (×)
              GestureDetector(
                onTap: () {}, // dismiss gift prompt
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white30, width: 0.5),
                  ),
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 12),
                ),
              ),
              const SizedBox(height: 2),
              // Red envelope
              GestureDetector(
                onTap: onGift,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE53935),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFFE53935).withValues(alpha: 0.5),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.card_giftcard_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    // +5 badge at bottom
                    Positioned(
                      bottom: -6,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.coinGold,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                          child: const Text(
                            '+5',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Right action column — matches reference: like, three-dots, gift, share
        Positioned(
          right: 12,
          bottom: 130,
          child: Column(
            children: [
              // Like (heart)
              _VideoActionBtn(
                icon: isLiked ? Icons.favorite_rounded : Icons.favorite_border,
                label: _fmt(likeCount),
                color: isLiked ? AppColors.error : Colors.white,
                onTap: onLike,
              ),
              const SizedBox(height: 22),
              // Three dots (more options) + count
              _VideoActionBtn(
                icon: Icons.more_horiz_rounded,
                label: _fmt(post.comments),
                onTap: onComment,
              ),
              const SizedBox(height: 22),
              // Pink gift icon + count
              _VideoActionBtn(
                icon: Icons.card_giftcard_rounded,
                label: _fmt(post.gifts),
                color: const Color(0xFFFF4D8D),
                onTap: onGift,
              ),
              const SizedBox(height: 22),
              // Share arrow (reply icon)
              _VideoActionBtn(
                icon: Icons.reply_rounded,
                label: '',
                onTap: onShare,
              ),
            ],
          ),
        ),

        // Bottom info
        Positioned(
          left: 12,
          right: 80,
          bottom: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Hashtag pill (# #JustSway style from reference) ──────────
              if (post.tags.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5C6BC0), // indigo/blue pill
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '# ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '#${post.tags.first}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

              // ── User row ──────────────────────────────────────────────────
              Row(
                children: [
                  // Avatar
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: ClipOval(
                      child: Image.network(
                        post.userAvatar,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.surface,
                          child: const Icon(Icons.person_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Name
                  Expanded(
                    child: Text(
                      '🌺 ${post.userName}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        shadows: [
                          Shadow(color: Colors.black54, blurRadius: 4),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Follow button — blue pill matching reference
                  GestureDetector(
                    onTap: onFollow,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2196F3),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Text(
                        'Follow',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Caption with hashtags
              Text(
                post.caption,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (post.tags.isNotEmpty) ...[
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  children: post.tags
                      .take(4)
                      .map((t) => Text(
                            '#$t',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              shadows: [
                                Shadow(color: Colors.black54, blurRadius: 4)
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 6),
              // Translation button
              GestureDetector(
                onTap: onTranslate,
                child: const Text(
                  'Translation',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Trending banner at bottom
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: Colors.black.withValues(alpha: 0.5),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department_rounded,
                    color: AppColors.error, size: 14),
                const SizedBox(width: 4),
                const Text(
                  'Trending · Yesterday\'s Top 19',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.trending),
                  child: const Text(
                    'See more >',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Music indicator
        if (post.musicName != null && post.musicName!.isNotEmpty)
          Positioned(
            bottom: 10,
            left: 12,
            right: 80,
            child: Row(
              children: [
                const Icon(Icons.music_note_rounded,
                    color: Colors.white70, size: 14),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    post.musicName!,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// --- Video Action Button -------------------------------------------------------
class _VideoActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _VideoActionBtn({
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
          Icon(icon,
              color: color,
              size: 30,
              shadows: const [Shadow(color: Colors.black54, blurRadius: 4)]),
          if (label.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// --- Video Comments Sheet -----------------------------------------------------
class _VideoCommentsSheet extends StatefulWidget {
  final PostModel post;
  const _VideoCommentsSheet({required this.post});

  @override
  State<_VideoCommentsSheet> createState() => _VideoCommentsSheetState();
}

class _VideoCommentsSheetState extends State<_VideoCommentsSheet> {
  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();

  final List<Map<String, dynamic>> _comments = [
    {
      'name': 'Luna Star ⭐',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'text': 'Amazing content! 🔥',
      'likes': 24,
      'isLiked': false,
    },
    {
      'name': 'Alex Gamer 🎮',
      'avatar': 'https://i.pravatar.cc/150?img=8',
      'text': 'Love this! Keep it up 💪',
      'likes': 11,
      'isLiked': false,
    },
    {
      'name': 'Sofia 💃',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'text': 'Followed! More please 💕',
      'likes': 7,
      'isLiked': false,
    },
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Get.height * 0.7,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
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
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              itemCount: _comments.length,
              itemBuilder: (_, i) {
                final c = _comments[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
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
                            Text(c['name'] as String,
                                style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 3),
                            Text(c['text'] as String,
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() {
                          c['isLiked'] = !(c['isLiked'] as bool);
                          c['likes'] = (c['likes'] as int) +
                              ((c['isLiked'] as bool) ? 1 : -1);
                        }),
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
                            Text('${c['likes']}',
                                style: const TextStyle(
                                    color: AppColors.grey, fontSize: 10)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
                12, 8, 12, MediaQuery.of(context).viewInsets.bottom + 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    focusNode: _focusNode,
                    style:
                        const TextStyle(color: AppColors.white, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'Add a comment...',
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                      filled: true,
                      fillColor: AppColors.inputFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(24)),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    if (_ctrl.text.trim().isEmpty) return;
                    setState(() {
                      _comments.insert(0, {
                        'name': 'You',
                        'avatar': 'https://i.pravatar.cc/150?img=1',
                        'text': _ctrl.text.trim(),
                        'likes': 0,
                        'isLiked': false,
                      });
                      _ctrl.clear();
                    });
                  },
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

// --- Standard Feed Body -------------------------------------------------------
class _FeedBody extends StatelessWidget {
  final List<PostModel> posts;
  final Set<String> savedPosts;
  final Map<String, String> postReactions;
  final Map<String, int> postTips;
  final ValueChanged<String> onSave;
  final Function(String, String) onReact;
  final Function(String, int) onTip;
  final ValueChanged<String> onHashtagTap;
  final List<Map<String, dynamic>> stories;
  final List<String> hotTopics;
  final bool showStories;
  final bool showTopics;
  final bool showTopCreators;

  const _FeedBody({
    required this.posts,
    required this.savedPosts,
    required this.postReactions,
    required this.postTips,
    required this.onSave,
    required this.onReact,
    required this.onTip,
    required this.onHashtagTap,
    required this.stories,
    required this.hotTopics,
    this.showStories = false,
    this.showTopics = true,
    this.showTopCreators = false,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () async {
        HapticFeedback.lightImpact();
        await Future.delayed(const Duration(milliseconds: 800));
      },
      child: CustomScrollView(
        slivers: [
          if (showStories)
            SliverToBoxAdapter(child: _StoriesRow(stories: stories)),
          if (showTopCreators)
            const SliverToBoxAdapter(
              child: _TopCreatorsStrip(creators: _topCreators),
            ),
          if (showTopics)
            SliverToBoxAdapter(
              child: _HotTopicsRow(topics: hotTopics, onTap: onHashtagTap),
            ),
          if (posts.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('📭', style: TextStyle(fontSize: 48)),
                    SizedBox(height: 12),
                    Text(
                      'No posts yet',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  if (i >= posts.length) return null;
                  final post = posts[i];
                  // Insert sponsored post every 5 items (before the post)
                  if (i > 0 && i % 5 == 0) {
                    return Column(
                      children: [
                        _SponsoredPostCard(onHashtagTap: onHashtagTap),
                        _PostCard(
                          post: post,
                          isSaved: savedPosts.contains(post.id),
                          reaction: postReactions[post.id],
                          tipTotal: postTips[post.id] ?? 0,
                          onSave: () => onSave(post.id),
                          onReact: (e) => onReact(post.id, e),
                          onTip: (c) => onTip(post.id, c),
                          onHashtagTap: onHashtagTap,
                        ),
                      ],
                    );
                  }
                  return _PostCard(
                    post: post,
                    isSaved: savedPosts.contains(post.id),
                    reaction: postReactions[post.id],
                    tipTotal: postTips[post.id] ?? 0,
                    onSave: () => onSave(post.id),
                    onReact: (e) => onReact(post.id, e),
                    onTip: (c) => onTip(post.id, c),
                    onHashtagTap: onHashtagTap,
                  );
                },
                childCount: posts.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}

// --- Hot Feed Body (with trending section) ------------------------------------
class _HotFeedBody extends StatelessWidget {
  final List<PostModel> posts;
  final Set<String> savedPosts;
  final Map<String, String> postReactions;
  final Map<String, int> postTips;
  final ValueChanged<String> onSave;
  final Function(String, String) onReact;
  final Function(String, int) onTip;
  final ValueChanged<String> onHashtagTap;
  final List<Map<String, dynamic>> stories;
  final List<String> hotTopics;
  final List<Map<String, dynamic>> trendingHashtags;
  final List<Map<String, dynamic>> topCreators;

  const _HotFeedBody({
    required this.posts,
    required this.savedPosts,
    required this.postReactions,
    required this.postTips,
    required this.onSave,
    required this.onReact,
    required this.onTip,
    required this.onHashtagTap,
    required this.stories,
    required this.hotTopics,
    required this.trendingHashtags,
    required this.topCreators,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () async =>
          await Future.delayed(const Duration(milliseconds: 800)),
      child: CustomScrollView(
        slivers: [
          // Trending hashtags section
          SliverToBoxAdapter(
            child: _TrendingHashtagsSection(
              hashtags: trendingHashtags,
              onTap: onHashtagTap,
            ),
          ),
          // Top creators leaderboard
          SliverToBoxAdapter(
            child: _TopCreatorsLeaderboard(creators: topCreators),
          ),
          // Hot topics chips
          SliverToBoxAdapter(
            child: _HotTopicsRow(topics: hotTopics, onTap: onHashtagTap),
          ),
          // Posts
          if (posts.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Text(
                  'No hot posts yet',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  if (i >= posts.length) return null;
                  return _PostCard(
                    post: posts[i],
                    isSaved: savedPosts.contains(posts[i].id),
                    reaction: postReactions[posts[i].id],
                    tipTotal: postTips[posts[i].id] ?? 0,
                    onSave: () => onSave(posts[i].id),
                    onReact: (e) => onReact(posts[i].id, e),
                    onTip: (c) => onTip(posts[i].id, c),
                    onHashtagTap: onHashtagTap,
                    showHotBadge: i < 3,
                    hotRank: i + 1,
                  );
                },
                childCount: posts.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}

// --- Stories Row -------------------------------------------------------------
class _StoriesRow extends StatelessWidget {
  final List<Map<String, dynamic>> stories;
  const _StoriesRow({required this.stories});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      color: AppColors.surface,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: stories.length + 1,
        itemBuilder: (_, i) {
          if (i == 0) {
            return GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.createVlog),
              child: Container(
                width: 64,
                margin: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.inputFill,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border, width: 2),
                      ),
                      child: Stack(
                        children: [
                          const Center(
                            child: Icon(
                              Icons.add_a_photo_rounded,
                              color: AppColors.grey,
                              size: 24,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                color: Colors.white,
                                size: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Add Story',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 9,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            );
          }
          final s = stories[i - 1];
          final hasNew = s['hasNew'] as bool;
          final isLive = s['isLive'] as bool;
          return GestureDetector(
            onTap: () => isLive
                ? Get.toNamed(
                    AppRoutes.watchLive,
                    arguments: MockData.lives.first,
                  )
                : Get.toNamed(AppRoutes.viewMoment, arguments: s),
            child: Container(
              width: 64,
              margin: const EdgeInsets.only(right: 12),
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: hasNew
                              ? AppColors.primaryGradient
                              : const LinearGradient(
                                  colors: [AppColors.border, AppColors.border],
                                ),
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: AppColors.background,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(2),
                          child:
                              UserAvatar(url: s['avatar'] as String, size: 50),
                        ),
                      ),
                      if (isLive)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.liveRed,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'LIVE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 7,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s['name'] as String,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 9,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- Top Creators Strip -------------------------------------------------------
class _TopCreatorsStrip extends StatelessWidget {
  final List<Map<String, dynamic>> creators;
  const _TopCreatorsStrip({required this.creators});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'Top Creators',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.ranking),
                child: const Row(
                  children: [
                    Text(
                      'See All',
                      style: TextStyle(color: AppColors.primary, fontSize: 11),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                      size: 15,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: creators.length,
            itemBuilder: (_, i) =>
                _CreatorChip(creator: creators[i], rank: i + 1),
          ),
        ),
      ],
    );
  }
}

class _CreatorChip extends StatelessWidget {
  final Map<String, dynamic> creator;
  final int rank;
  const _CreatorChip({required this.creator, required this.rank});

  @override
  Widget build(BuildContext context) {
    final isLive = creator['isLive'] as bool;
    return GestureDetector(
      onTap: () => isLive
          ? Get.toNamed(AppRoutes.watchLive, arguments: MockData.lives.first)
          : Get.toNamed(
              AppRoutes.userProfile,
              arguments: {'userId': 'mock_user_00${rank + 1}'},
            ),
      child: Container(
        width: 68,
        margin: const EdgeInsets.only(right: 10),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: rank <= 3 ? AppColors.primaryGradient : null,
                    border: rank > 3
                        ? Border.all(color: AppColors.border, width: 2)
                        : null,
                  ),
                  padding:
                      rank <= 3 ? const EdgeInsets.all(2) : EdgeInsets.zero,
                  child: ClipOval(
                    child: Image.network(
                      creator['avatar'] as String,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.surface,
                        child: const Icon(
                          Icons.person_rounded,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ),
                ),
                if (isLive)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 7,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              (creator['name'] as String).split(' ').first,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            Text(
              creator['followers'] as String,
              style: const TextStyle(color: AppColors.grey, fontSize: 9),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// --- Hot Topics Row -----------------------------------------------------------
class _HotTopicsRow extends StatelessWidget {
  final List<String> topics;
  final ValueChanged<String> onTap;
  const _HotTopicsRow({required this.topics, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: topics.length,
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => onTap(topics[i]),
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              topics[i],
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- Trending Hashtags Section ------------------------------------------------
class _TrendingHashtagsSection extends StatelessWidget {
  final List<Map<String, dynamic>> hashtags;
  final ValueChanged<String> onTap;
  const _TrendingHashtagsSection({required this.hashtags, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(14, 14, 14, 10),
          child: Row(
            children: [
              Text('🔥', style: TextStyle(fontSize: 16)),
              SizedBox(width: 6),
              Text(
                'Trending Now',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 2.2,
          ),
          itemCount: hashtags.length,
          itemBuilder: (_, i) {
            final h = hashtags[i];
            return GestureDetector(
              onTap: () => onTap(h['tag'] as String),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    Text(
                      h['emoji'] as String,
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            h['tag'] as String,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            h['posts'] as String,
                            style: const TextStyle(
                              color: AppColors.grey,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// --- Top Creators Leaderboard -------------------------------------------------
class _TopCreatorsLeaderboard extends StatelessWidget {
  final List<Map<String, dynamic>> creators;
  const _TopCreatorsLeaderboard({required this.creators});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Row(
            children: [
              const Text('🏆', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              const Text(
                'Top Creators This Week',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.weeklyStar),
                child: const Text(
                  'View All',
                  style: TextStyle(color: AppColors.primary, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: creators.length,
            itemBuilder: (_, i) {
              final c = creators[i];
              final rankColors = [
                AppColors.rankGold,
                AppColors.rankSilver,
                AppColors.rankBronze,
                AppColors.grey,
                AppColors.grey,
              ];
              return Container(
                width: 130,
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: i < 3
                        ? rankColors[i].withValues(alpha: 0.4)
                        : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: rankColors[i].withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            color: rankColors[i],
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ClipOval(
                      child: Image.network(
                        c['avatar'] as String,
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 36,
                          height: 36,
                          color: AppColors.card,
                          child: const Icon(
                            Icons.person_rounded,
                            color: AppColors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            (c['name'] as String).split(' ').first,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            c['followers'] as String,
                            style: const TextStyle(
                              color: AppColors.grey,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// --- Sponsored Post Card ------------------------------------------------------
class _SponsoredPostCard extends StatelessWidget {
  final ValueChanged<String> onHashtagTap;
  const _SponsoredPostCard({required this.onHashtagTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sponsored label
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.4)),
                  ),
                  child: const Text(
                    'Sponsored',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Get.snackbar(
                    'Ad dismissed',
                    'You\'ll see fewer ads like this',
                    backgroundColor: AppColors.surface,
                    colorText: AppColors.white,
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(seconds: 2),
                  ),
                  child: const Icon(Icons.close_rounded,
                      color: AppColors.grey, size: 16),
                ),
              ],
            ),
          ),
          // Ad image
          Container(
            height: 140,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('👑', style: TextStyle(fontSize: 40)),
                  SizedBox(height: 8),
                  Text(
                    'Get VIP & Unlock Premium Features',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Upgrade to VIP for exclusive gifts, frames & more!',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.vip),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: AppColors.pkGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Learn More',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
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

// --- Post Card ----------------------------------------------------------------
class _PostCard extends StatefulWidget {
  final PostModel post;
  final bool isSaved;
  final String? reaction;
  final int tipTotal;
  final VoidCallback onSave;
  final ValueChanged<String> onReact;
  final ValueChanged<int> onTip;
  final ValueChanged<String> onHashtagTap;
  final bool showHotBadge;
  final int hotRank;

  const _PostCard({
    required this.post,
    required this.isSaved,
    this.reaction,
    required this.tipTotal,
    required this.onSave,
    required this.onReact,
    required this.onTip,
    required this.onHashtagTap,
    this.showHotBadge = false,
    this.hotRank = 0,
  });

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard>
    with SingleTickerProviderStateMixin {
  bool _isFollowing = false;
  bool _showFullCaption = false;
  bool _showReactionPicker = false;
  late AnimationController _likeCtrl;
  late Animation<double> _likeScale;

  @override
  void initState() {
    super.initState();
    _likeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _likeScale = Tween<double>(begin: 1.0, end: 1.4)
        .animate(CurvedAnimation(parent: _likeCtrl, curve: Curves.elasticOut));
  }

  @override
  void dispose() {
    _likeCtrl.dispose();
    super.dispose();
  }

  bool get _isLiked => widget.reaction != null && widget.reaction!.isNotEmpty;

  void _toggleLike() {
    HapticFeedback.lightImpact();
    if (!_isLiked) {
      widget.onReact('❤️');
      _likeCtrl.forward().then((_) => _likeCtrl.reverse());
    } else {
      widget.onReact('');
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final isReel = post.type == PostType.reel;
    final isVideo = post.type == PostType.video;

    return GestureDetector(
      onTap: () => setState(() => _showReactionPicker = false),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -- Hot rank badge ----------------------------------------------
            if (widget.showHotBadge)
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF4D8D), Color(0xFFFF8C42)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🔥', style: TextStyle(fontSize: 11)),
                          const SizedBox(width: 4),
                          Text(
                            '#${widget.hotRank} Hot',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // -- Header ------------------------------------------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.toNamed(
                      AppRoutes.userProfile,
                      arguments: {'userId': post.userId},
                    ),
                    child: Stack(
                      children: [
                        UserAvatar(url: post.userAvatar, size: 44),
                        // VIP ring
                        if (MockData.currentUser.vipLevel > 0)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppColors.coinGold, width: 2),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => Get.toNamed(
                                AppRoutes.userProfile,
                                arguments: {'userId': post.userId},
                              ),
                              child: Text(
                                post.userName,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            // Verified badge
                            const Icon(
                              Icons.verified_rounded,
                              color: AppColors.info,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            // Follow button
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                setState(() => _isFollowing = !_isFollowing);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  gradient: _isFollowing
                                      ? null
                                      : AppColors.primaryGradient,
                                  color: _isFollowing ? AppColors.border : null,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _isFollowing ? 'Following' : '+ Follow',
                                  style: TextStyle(
                                    color: _isFollowing
                                        ? AppColors.grey
                                        : Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              _timeAgo(post.createdAt),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            if (post.location != null) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.location_on_rounded,
                                color: AppColors.grey,
                                size: 11,
                              ),
                              Text(
                                post.location!,
                                style: const TextStyle(
                                  color: AppColors.grey,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                            const SizedBox(width: 6),
                            _PostTypeBadge(type: post.type),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // More menu
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_horiz_rounded,
                      color: AppColors.grey,
                      size: 20,
                    ),
                    color: AppColors.card,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (v) {
                      switch (v) {
                        case 'save':
                          widget.onSave();
                          break;
                        case 'report':
                          Get.snackbar(
                            'Reported',
                            'Post has been reported',
                            backgroundColor: AppColors.surface,
                            colorText: AppColors.white,
                            snackPosition: SnackPosition.BOTTOM,
                          );
                          break;
                        case 'copy':
                          Clipboard.setData(ClipboardData(text: post.caption));
                          Get.snackbar(
                            'Copied',
                            'Caption copied',
                            backgroundColor: AppColors.surface,
                            colorText: AppColors.white,
                            snackPosition: SnackPosition.BOTTOM,
                          );
                          break;
                        case 'not_interested':
                          Get.snackbar(
                            'Got it',
                            'You\'ll see less of this',
                            backgroundColor: AppColors.surface,
                            colorText: AppColors.white,
                            snackPosition: SnackPosition.BOTTOM,
                          );
                          break;
                        case 'boost':
                          _showBoostDialog();
                          break;
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'save',
                        child: Row(
                          children: [
                            Icon(
                              widget.isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: AppColors.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.isSaved ? 'Unsave' : 'Save Post',
                              style: const TextStyle(color: AppColors.white),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'copy',
                        child: Row(
                          children: [
                            Icon(Icons.copy_rounded,
                                color: AppColors.grey, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Copy Caption',
                              style: TextStyle(color: AppColors.white),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'not_interested',
                        child: Row(
                          children: [
                            Icon(
                              Icons.do_not_disturb_rounded,
                              color: AppColors.grey,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Not Interested',
                              style: TextStyle(color: AppColors.white),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'boost',
                        child: Row(
                          children: [
                            Icon(
                              Icons.rocket_launch_rounded,
                              color: AppColors.secondary,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Boost Post',
                              style: TextStyle(color: AppColors.white),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'report',
                        child: Row(
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              color: AppColors.error,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text('Report',
                                style: TextStyle(color: AppColors.error)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // -- Caption ------------------------------------------------------
            if (post.caption.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RichCaption(
                      caption: post.caption,
                      maxLines: _showFullCaption ? null : 3,
                      onHashtagTap: widget.onHashtagTap,
                    ),
                    if (post.caption.length > 120 && !_showFullCaption)
                      GestureDetector(
                        onTap: () => setState(() => _showFullCaption = true),
                        child: const Text(
                          '...more',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

            // -- Hashtag chips -------------------------------------------------
            if (post.tags.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: post.tags
                      .map(
                        (tag) => GestureDetector(
                          onTap: () => widget.onHashtagTap('#$tag'),
                          child: Text(
                            '#$tag',
                            style: const TextStyle(
                              color: AppColors.info,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),

            // -- Media ---------------------------------------------------------
            if (post.mediaUrls.isNotEmpty)
              _MediaSection(
                post: post,
                isReel: isReel,
                isVideo: isVideo,
                onDoubleTap: _toggleLike,
              ),

            // -- Music tag -----------------------------------------------------
            if (post.musicName != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.music_note_rounded,
                        color: Colors.white,
                        size: 12,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        post.musicName!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

            // -- Stats row -----------------------------------------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.remove_red_eye_rounded,
                    color: AppColors.grey,
                    size: 13,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _fmt(post.viewCount),
                    style: const TextStyle(color: AppColors.grey, fontSize: 11),
                  ),
                  const SizedBox(width: 12),
                  // Reaction summary
                  if (_isLiked) ...[
                    Text(
                      widget.reaction ?? '❤️',
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(width: 3),
                  ] else
                    const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.grey,
                      size: 13,
                    ),
                  const SizedBox(width: 3),
                  Text(
                    _fmt(post.likes + (_isLiked ? 1 : 0)),
                    style: const TextStyle(color: AppColors.grey, fontSize: 11),
                  ),
                  if (widget.tipTotal > 0) ...[
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: AppColors.coinGold,
                      size: 13,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      _fmt(widget.tipTotal),
                      style: const TextStyle(
                        color: AppColors.coinGold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                  const Spacer(),
                  // View count indicator
                  Text(
                    '${_fmt(post.viewCount)} views',
                    style: const TextStyle(color: AppColors.grey, fontSize: 10),
                  ),
                ],
              ),
            ),

            // -- Reaction picker (when visible) --------------------------------
            if (_showReactionPicker)
              _ReactionPicker(
                onReact: (e) {
                  widget.onReact(e);
                  setState(() => _showReactionPicker = false);
                  _likeCtrl.forward().then((_) => _likeCtrl.reverse());
                },
              ),

            // -- Action bar ----------------------------------------------------
            Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.divider)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                children: [
                  // Like / React (long press for picker)
                  GestureDetector(
                    onLongPress: () {
                      HapticFeedback.mediumImpact();
                      setState(
                          () => _showReactionPicker = !_showReactionPicker);
                    },
                    child: _ActionBtn(
                      icon: _isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      label: _fmt(post.likes + (_isLiked ? 1 : 0)),
                      color: _isLiked ? AppColors.error : AppColors.grey,
                      emoji: widget.reaction,
                      scale: _likeScale,
                      onTap: _toggleLike,
                    ),
                  ),
                  // Comment
                  _ActionBtn(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: _fmt(post.comments),
                    onTap: () =>
                        Get.toNamed(AppRoutes.postDetail, arguments: post),
                  ),
                  // Gift / Tip
                  _ActionBtn(
                    icon: Icons.card_giftcard_rounded,
                    label: _fmt(post.gifts + widget.tipTotal),
                    color: AppColors.giftPink,
                    onTap: () => _showTipSheet(),
                  ),
                  // Share
                  _ActionBtn(
                    icon: Icons.share_outlined,
                    label: 'Share',
                    onTap: () => _showShareSheet(post),
                  ),
                  const Spacer(),
                  // Bookmark
                  GestureDetector(
                    onTap: widget.onSave,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        widget.isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color:
                            widget.isSaved ? AppColors.primary : AppColors.grey,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // -- Comment preview -----------------------------------------------
            _CommentPreview(post: post),
          ],
        ),
      ),
    );
  }

  void _showTipSheet() {
    Get.bottomSheet(
      _TipSheet(
        userName: widget.post.userName,
        onTip: widget.onTip,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showShareSheet(PostModel post) {
    Get.bottomSheet(
      _ShareSheet(post: post),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showBoostDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Text('🚀', style: TextStyle(fontSize: 22)),
            SizedBox(width: 8),
            Text('Boost Post', style: TextStyle(color: AppColors.white)),
          ],
        ),
        content: const Text(
          'Boost your post to reach more viewers.\n\n'
          '🪙 100 coins → 500 extra views\n'
          '🪙 500 coins → 3,000 extra views\n'
          '🪙 1,000 coins → 8,000 extra views',
          style: TextStyle(color: AppColors.textSecondary, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                '?? Post Boosted!',
                'Your post is now being promoted',
                backgroundColor: AppColors.secondary,
                colorText: Colors.white,
              );
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
            child: const Text('Boost for 100 🪙'),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Reaction Picker ----------------------------------------------------------
class _ReactionPicker extends StatelessWidget {
  final ValueChanged<String> onReact;
  const _ReactionPicker({required this.onReact});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 12,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: _reactions
              .map(
                (e) => GestureDetector(
                  onTap: () => onReact(e),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(e, style: const TextStyle(fontSize: 26))
                        .animate()
                        .scale(
                          duration: const Duration(milliseconds: 200),
                          begin: const Offset(0.5, 0.5),
                          end: const Offset(1.0, 1.0),
                          curve: Curves.elasticOut,
                        ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

// --- Comment Preview ----------------------------------------------------------
class _CommentPreview extends StatelessWidget {
  final PostModel post;
  const _CommentPreview({required this.post});

  static const _mockComments = [
    {
      'user': 'Luna Star',
      'text': 'Amazing post! ??',
      'avatar': 'https://i.pravatar.cc/150?img=5',
    },
    {
      'user': 'Alex Gamer',
      'text': 'Love this! ??',
      'avatar': 'https://i.pravatar.cc/150?img=8',
    },
  ];

  @override
  Widget build(BuildContext context) {
    if (post.comments == 0) return const SizedBox();
    final preview = _mockComments.take(1).toList();
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.postDetail, arguments: post),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...preview.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipOval(
                      child: Image.network(
                        c['avatar']!,
                        width: 20,
                        height: 20,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 20,
                          height: 20,
                          color: AppColors.card,
                          child: const Icon(
                            Icons.person_rounded,
                            color: AppColors.grey,
                            size: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${c['user']} ',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            TextSpan(
                              text: c['text'],
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (post.comments > 1)
              Text(
                'View all ${post.comments} comments',
                style: const TextStyle(color: AppColors.grey, fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }
}

// --- Tip Sheet ----------------------------------------------------------------
class _TipSheet extends StatelessWidget {
  final String userName;
  final ValueChanged<int> onTip;
  const _TipSheet({required this.userName, required this.onTip});

  static const _tipAmounts = [10, 50, 100, 500, 1000, 5000];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
          Row(
            children: [
              const Text('🎁', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Text(
                'Tip $userName',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Send coins to support this creator',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.2,
            children: _tipAmounts.map((amount) {
              return GestureDetector(
                onTap: () {
                  Get.back();
                  onTip(amount);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.coinGold.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.coinGold.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.monetization_on_rounded,
                        color: AppColors.coinGold,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$amount',
                        style: const TextStyle(
                          color: AppColors.coinGold,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          const Text(
            'Long-press ?? to react with emoji',
            style: TextStyle(color: AppColors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// --- Share Sheet --------------------------------------------------------------
class _ShareSheet extends StatelessWidget {
  final PostModel post;
  const _ShareSheet({required this.post});

  static const _platforms = [
    {'icon': Icons.chat_rounded, 'label': 'Message', 'color': 0xFFFF4D8D},
    {'icon': Icons.chat_rounded, 'label': 'WhatsApp', 'color': 0xFF25D366},
    {'icon': Icons.facebook_rounded, 'label': 'Facebook', 'color': 0xFF1877F2},
    {
      'icon': Icons.camera_alt_rounded,
      'label': 'Instagram',
      'color': 0xFFE1306C,
    },
    {'icon': Icons.telegram, 'label': 'Telegram', 'color': 0xFF0088CC},
    {'icon': Icons.link_rounded, 'label': 'Copy Link', 'color': 0xFF888888},
    {'icon': Icons.download_rounded, 'label': 'Save', 'color': 0xFF4CAF50},
    {'icon': Icons.more_horiz_rounded, 'label': 'More', 'color': 0xFF888888},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
          const Text(
            'Share Post',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          // Post preview
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                if (post.mediaUrls.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: post.mediaUrls.first,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        width: 48,
                        height: 48,
                        color: AppColors.inputFill,
                        child: const Icon(
                          Icons.image_rounded,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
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
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        post.caption.isNotEmpty
                            ? post.caption
                                .substring(0, post.caption.length.clamp(0, 60))
                            : 'No caption',
                        style: const TextStyle(
                            color: AppColors.grey, fontSize: 11),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Platform grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            childAspectRatio: 0.9,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: _platforms.map((p) {
              final color = Color(p['color'] as int);
              return GestureDetector(
                onTap: () {
                  Get.back();
                  if (p['label'] == 'Copy Link') {
                    Clipboard.setData(
                      const ClipboardData(text: 'https://sashlive.app/post'),
                    );
                    Get.snackbar(
                      'Copied!',
                      'Link copied to clipboard',
                      backgroundColor: AppColors.surface,
                      colorText: AppColors.white,
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  } else if (p['label'] == 'Message') {
                    Get.toNamed(AppRoutes.chatList);
                  }
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child:
                          Icon(p['icon'] as IconData, color: color, size: 24),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      p['label'] as String,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// --- Activity Sheet -----------------------------------------------------------
class _ActivitySheet extends StatelessWidget {
  const _ActivitySheet();

  static final _activities = [
    {
      'type': 'like',
      'user': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'text': 'liked your post',
      'time': '2m ago',
      'emoji': '❤️',
    },
    {
      'type': 'comment',
      'user': 'Alex Gamer',
      'avatar': 'https://i.pravatar.cc/150?img=8',
      'text': 'commented: "Amazing content!"',
      'time': '15m ago',
      'emoji': '💬',
    },
    {
      'type': 'follow',
      'user': 'Sofia',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'text': 'started following you',
      'time': '1h ago',
      'emoji': '👤',
    },
    {
      'type': 'gift',
      'user': 'King Jay 👑',
      'avatar': 'https://i.pravatar.cc/150?img=12',
      'text': 'sent you a Rose gift',
      'time': '2h ago',
      'emoji': '🌹',
    },
    {
      'type': 'mention',
      'user': 'Mia Rose',
      'avatar': 'https://i.pravatar.cc/150?img=15',
      'text': 'mentioned you in a post',
      'time': '3h ago',
      'emoji': '@',
    },
    {
      'type': 'tip',
      'user': 'Jake',
      'avatar': 'https://i.pravatar.cc/150?img=33',
      'text': 'tipped you 100 coins',
      'time': '5h ago',
      'emoji': '🪙',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Text('🔔', style: TextStyle(fontSize: 20)),
                SizedBox(width: 8),
                Text(
                  'Activity',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _activities.length,
              itemBuilder: (_, i) {
                final a = _activities[i];
                final color = _activityColor(a['type']!);
                return ListTile(
                  leading: Stack(
                    children: [
                      ClipOval(
                        child: Image.network(
                          a['avatar']!,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 44,
                            height: 44,
                            color: AppColors.card,
                            child: const Icon(
                              Icons.person_rounded,
                              color: AppColors.grey,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                              color: color, shape: BoxShape.circle),
                          child: Center(
                            child: Text(
                              a['emoji']!,
                              style: const TextStyle(fontSize: 9),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  title: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${a['user']} ',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        TextSpan(
                          text: a['text'],
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  subtitle: Text(
                    a['time']!,
                    style: const TextStyle(color: AppColors.grey, fontSize: 11),
                  ),
                  trailing: i < 3
                      ? Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        )
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _activityColor(String type) {
    switch (type) {
      case 'like':
        return AppColors.error;
      case 'comment':
        return AppColors.info;
      case 'follow':
        return AppColors.primary;
      case 'gift':
        return AppColors.giftPink;
      case 'tip':
        return AppColors.coinGold;
      default:
        return AppColors.grey;
    }
  }
}

// --- Media Section ------------------------------------------------------------
class _MediaSection extends StatefulWidget {
  final PostModel post;
  final bool isReel, isVideo;
  final VoidCallback onDoubleTap;
  const _MediaSection({
    required this.post,
    required this.isReel,
    required this.isVideo,
    required this.onDoubleTap,
  });

  @override
  State<_MediaSection> createState() => _MediaSectionState();
}

class _MediaSectionState extends State<_MediaSection> {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.post.mediaUrls;
    if (urls.isEmpty) return const SizedBox();

    // Multi-image carousel
    if (urls.length > 1 && !widget.isReel && !widget.isVideo) {
      return Column(
        children: [
          SizedBox(
            height: 280,
            child: PageView.builder(
              controller: _pageCtrl,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemCount: urls.length,
              itemBuilder: (_, i) => GestureDetector(
                onDoubleTap: widget.onDoubleTap,
                child: CachedNetworkImage(
                  imageUrl: urls[i],
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.inputFill,
                    child:
                        const Icon(Icons.image_rounded, color: AppColors.grey),
                  ),
                ),
              ),
            ),
          ),
          // Page indicator
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                urls.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _currentPage == i ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _currentPage == i
                        ? AppColors.primary
                        : AppColors.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Single image / reel / video
    return GestureDetector(
      onDoubleTap: widget.onDoubleTap,
      onTap: () => Get.toNamed(AppRoutes.postDetail, arguments: widget.post),
      child: Stack(
        children: [
          CachedNetworkImage(
            imageUrl: urls.first,
            width: double.infinity,
            height: widget.isReel ? 340 : 280,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => Container(
              height: 280,
              color: AppColors.inputFill,
              child: const Center(
                child:
                    Icon(Icons.image_rounded, color: AppColors.grey, size: 48),
              ),
            ),
          ),
          if (widget.isReel || widget.isVideo)
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Color(0x88000000)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.play_circle_fill_rounded,
                    color: Colors.white70,
                    size: 60,
                  ),
                ),
              ),
            ),
          if (widget.isReel)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.video_collection_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'REEL',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// --- Rich Caption -------------------------------------------------------------
class _RichCaption extends StatelessWidget {
  final String caption;
  final int? maxLines;
  final ValueChanged<String> onHashtagTap;
  const _RichCaption({
    required this.caption,
    this.maxLines,
    required this.onHashtagTap,
  });

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    final regex = RegExp(r'(#\w+|@\w+)');
    int last = 0;
    for (final match in regex.allMatches(caption)) {
      if (match.start > last) {
        spans.add(
          TextSpan(
            text: caption.substring(last, match.start),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        );
      }
      final word = match.group(0)!;
      final isHashtag = word.startsWith('#');
      spans.add(
        WidgetSpan(
          child: GestureDetector(
            onTap: () => isHashtag ? onHashtagTap(word) : null,
            child: Text(
              word,
              style: TextStyle(
                color: isHashtag ? AppColors.info : AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
        ),
      );
      last = match.end;
    }
    if (last < caption.length) {
      spans.add(
        TextSpan(
          text: caption.substring(last),
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      );
    }
    return Text.rich(
      TextSpan(children: spans),
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
    );
  }
}

// --- Post Type Badge ----------------------------------------------------------
class _PostTypeBadge extends StatelessWidget {
  final PostType type;
  const _PostTypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    if (type == PostType.text) return const SizedBox();
    final (label, color) = switch (type) {
      PostType.reel => ('REEL', AppColors.primary),
      PostType.video => ('VIDEO', AppColors.secondary),
      _ => ('', AppColors.grey),
    };
    if (label.isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 8,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// --- Action Button ------------------------------------------------------------
class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final String? emoji;
  final Animation<double>? scale;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.icon,
    required this.label,
    this.color = AppColors.grey,
    this.emoji,
    this.scale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget iconWidget = emoji != null
        ? Text(emoji!, style: const TextStyle(fontSize: 18))
        : Icon(icon, color: color, size: 20);
    if (scale != null) {
      iconWidget = AnimatedBuilder(
        animation: scale!,
        builder: (_, child) =>
            Transform.scale(scale: scale!.value, child: child),
        child: iconWidget,
      );
    }
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          iconWidget,
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}

// --- Create FAB ---------------------------------------------------------------
class _CreateFab extends StatefulWidget {
  @override
  State<_CreateFab> createState() => _CreateFabState();
}

class _CreateFabState extends State<_CreateFab>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _ctrl;
  late Animation<double> _rotate, _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _rotate = Tween<double>(begin: 0, end: 0.125).animate(_ctrl);
    _opacity = Tween<double>(begin: 0, end: 1).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.lightImpact();
    setState(() => _expanded = !_expanded);
    _expanded ? _ctrl.forward() : _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_expanded) ...[
          FadeTransition(
            opacity: _opacity,
            child: _FabOption(
              icon: Icons.videocam_rounded,
              label: 'Go Live',
              color: AppColors.liveRed,
              onTap: () {
                _toggle();
                Get.toNamed(AppRoutes.goLive);
              },
            ),
          ),
          const SizedBox(height: 10),
          FadeTransition(
            opacity: _opacity,
            child: _FabOption(
              icon: Icons.video_library_rounded,
              label: 'VLOG',
              color: AppColors.secondary,
              onTap: () {
                _toggle();
                Get.toNamed(AppRoutes.createVlog);
              },
            ),
          ),
          const SizedBox(height: 10),
          FadeTransition(
            opacity: _opacity,
            child: _FabOption(
              icon: Icons.image_rounded,
              label: 'Post',
              color: AppColors.primary,
              onTap: () {
                _toggle();
                Get.toNamed(AppRoutes.createPost);
              },
            ),
          ),
          const SizedBox(height: 10),
          FadeTransition(
            opacity: _opacity,
            child: _FabOption(
              icon: Icons.mic_rounded,
              label: 'Voice',
              color: const Color(0xFF9C27B0),
              onTap: () {
                _toggle();
                Get.snackbar(
                  '🎙️ Voice Post',
                  'Voice post feature coming soon',
                  backgroundColor: AppColors.surface,
                  colorText: AppColors.white,
                );
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
        GestureDetector(
          onTap: _toggle,
          child: Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: RotationTransition(
              turns: _rotate,
              child:
                  const Icon(Icons.add_rounded, color: Colors.white, size: 28),
            ),
          ),
        ),
      ],
    );
  }
}

class _FabOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _FabOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withValues(alpha: 0.4)),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
            ),
          ),
        ],
      );
}

// --- Helpers ------------------------------------------------------------------
