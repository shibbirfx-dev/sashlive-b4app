import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/features/feed/widgets/post_card.dart';
import 'package:sashlive/features/feed/widgets/stories_row.dart';

import '../controllers/feed_controller.dart';
import 'reels_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});
  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FeedController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            floating: true,
            snap: true,
            pinned: false,
            backgroundColor: AppColors.background,
            titleSpacing: 0,
            title: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: ShaderMask(
                shaderCallback: (b) =>
                    AppColors.primaryGradient.createShader(b),
                child: const Text(
                  'Moments',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            actions: [
              // Search
              IconButton(
                icon: const Icon(Icons.search_rounded, color: AppColors.white),
                onPressed: () => Get.toNamed(AppRoutes.search),
              ),
              // Create post
              IconButton(
                icon:
                    const Icon(Icons.add_box_outlined, color: AppColors.white),
                onPressed: () => _showCreateSheet(context),
              ),
              // Notifications
              IconButton(
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: AppColors.white,
                ),
                onPressed: () => Get.toNamed(AppRoutes.notifications),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(44),
              child: Container(
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.border, width: 0.5),
                  ),
                ),
                child: TabBar(
                  controller: _tabCtrl,
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 3,
                  indicatorSize: TabBarIndicatorSize.label,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.grey,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    fontFamily: 'Poppins',
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                  tabs: const [
                    Tab(text: 'Feed'),
                    Tab(text: 'Reels'),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _FeedTab(controller: controller),
            const FeedReelsTabWidget(),
          ],
        ),
      ),
    );
  }

  void _showCreateSheet(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateSheet(),
    );
  }
}

// --- Create Sheet -------------------------------------------------------------
class _CreateSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final options = [
      {
        'icon': Icons.photo_library_rounded,
        'label': 'Post Photo',
        'color': AppColors.primary,
        'route': AppRoutes.createPost,
      },
      {
        'icon': Icons.videocam_rounded,
        'label': 'Create Reel',
        'color': const Color(0xFFE91E63),
        'route': AppRoutes.createReel,
      },
      {
        'icon': Icons.text_fields_rounded,
        'label': 'Text Post',
        'color': const Color(0xFF2575FC),
        'route': AppRoutes.createPost,
      },
      {
        'icon': Icons.video_camera_front_rounded,
        'label': 'Create Vlog',
        'color': const Color(0xFFFF8C42),
        'route': AppRoutes.createVlog,
      },
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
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
          const Text(
            'Create Content',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: options
                .map(
                  (o) => Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Get.back();
                        Get.toNamed(o['route'] as String);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: (o['color'] as Color)
                                    .withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: (o['color'] as Color)
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                              child: Icon(
                                o['icon'] as IconData,
                                color: o['color'] as Color,
                                size: 26,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              o['label'] as String,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

// --- Feed Tab -----------------------------------------------------------------
class _FeedTab extends StatefulWidget {
  final FeedController controller;
  const _FeedTab({required this.controller});

  @override
  State<_FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<_FeedTab> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more when 200px from bottom
      widget.controller.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => widget.controller.refreshFeed(),
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Stories row
          const SliverToBoxAdapter(child: StoriesRow()),

          // Live now mini strip
          SliverToBoxAdapter(child: _LiveNowStrip()),

          // Trending topics
          SliverToBoxAdapter(child: _TrendingTopics()),

          // Posts
          Obx(() {
            if (widget.controller.isLoading.value &&
                widget.controller.feedPosts.isEmpty) {
              return const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              );
            }
            if (widget.controller.feedPosts.isEmpty) {
              return SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(
                          Icons.photo_library_outlined,
                          size: 36,
                          color: AppColors.grey,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No posts yet',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Follow people to see their posts here',
                        style: TextStyle(color: AppColors.grey, fontSize: 13),
                      ),
                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.createPost),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Text(
                            'Create Post',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index == widget.controller.feedPosts.length) {
                    return widget.controller.isLoadingMore.value
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        : const SizedBox(height: 80);
                  }
                  // Insert suggested users card every 4 posts
                  if (index > 0 && index % 4 == 0) {
                    return Column(
                      children: [
                        _SuggestedUsersCard(),
                        PostCard(post: widget.controller.feedPosts[index]),
                      ],
                    );
                  }
                  return PostCard(post: widget.controller.feedPosts[index]);
                },
                childCount: widget.controller.feedPosts.length + 1,
              ),
            );
          }),
        ],
      ),
    );
  }
}

// --- Live Now Strip -----------------------------------------------------------
class _LiveNowStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final liveUsers = MockData.users.where((u) => u.isLive).toList();
    if (liveUsers.isEmpty) return const SizedBox();
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.liveRed.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.liveRed,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: Colors.white, size: 6),
                SizedBox(width: 4),
                Text(
                  'LIVE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              children: liveUsers
                  .take(4)
                  .map(
                    (u) => GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.liveList),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: Column(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.liveRed,
                                  width: 2,
                                ),
                              ),
                              child: ClipOval(
                                child: Image.network(
                                  u.avatar,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      Container(color: AppColors.surface),
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              u.displayName.split(' ').first,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 9,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.liveList),
            child: const Row(
              children: [
                Text(
                  'Watch',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Trending Topics ----------------------------------------------------------
class _TrendingTopics extends StatelessWidget {
  static const _topics = [
    {'label': '#Trending', 'color': Color(0xFFFF4D8D)},
    {'label': '#Music', 'color': Color(0xFF9C27B0)},
    {'label': '#Dance', 'color': Color(0xFF2575FC)},
    {'label': '#Gaming', 'color': Color(0xFF11998E)},
    {'label': '#Comedy', 'color': Color(0xFFFF8C42)},
    {'label': '#Art', 'color': Color(0xFFFFD700)},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _topics.length,
        itemBuilder: (_, i) {
          final t = _topics[i];
          final color = t['color'] as Color;
          return GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.search, arguments: t['label']),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color.withValues(alpha: 0.35)),
              ),
              child: Text(
                t['label'] as String,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SuggestedUsersCard extends StatefulWidget {
  @override
  State<_SuggestedUsersCard> createState() => _SuggestedUsersCardState();
}

class _SuggestedUsersCardState extends State<_SuggestedUsersCard> {
  final Set<String> _followed = {};

  @override
  Widget build(BuildContext context) {
    final users = MockData.users.take(4).toList();
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Suggested for You',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.discover),
                child: const Text(
                  'See All',
                  style: TextStyle(color: AppColors.primary, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: users
                .map(
                  (u) => Expanded(
                    child: GestureDetector(
                      onTap: () => Get.toNamed(
                        AppRoutes.userProfile,
                        arguments: {'userId': u.uid},
                      ),
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundImage: NetworkImage(u.avatar),
                                backgroundColor: AppColors.card,
                              ),
                              if (u.isLive)
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 1),
                                    decoration: const BoxDecoration(
                                      color: AppColors.liveRed,
                                      borderRadius: BorderRadius.vertical(
                                        bottom: Radius.circular(28),
                                      ),
                                    ),
                                    child: const Text(
                                      'LIVE',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 7,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            u.displayName.split(' ').first,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (_followed.contains(u.uid)) {
                                  _followed.remove(u.uid);
                                } else {
                                  _followed.add(u.uid);
                                }
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                gradient: _followed.contains(u.uid)
                                    ? null
                                    : AppColors.primaryGradient,
                                color: _followed.contains(u.uid)
                                    ? AppColors.surface
                                    : null,
                                borderRadius: BorderRadius.circular(10),
                                border: _followed.contains(u.uid)
                                    ? Border.all(color: AppColors.border)
                                    : null,
                              ),
                              child: Text(
                                _followed.contains(u.uid)
                                    ? 'Following'
                                    : 'Follow',
                                style: TextStyle(
                                  color: _followed.contains(u.uid)
                                      ? AppColors.textSecondary
                                      : Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
