import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/live_model.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  String _query = '';
  bool _isLoading = false;
  List<String> _recentSearches = ['Bella', 'dance live', 'gaming', '#viral'];

  // Filter chips
  bool _onlineOnly = false;
  bool _vipOnly = false;
  bool _liveNow = false;
  bool _nearby = false;

  static const _tabs = ['Users', 'Lives', 'Posts', 'Hashtags'];

  static const _trending = [
    'dance challenge',
    'live music',
    'gaming stream',
    'beauty tips',
    'cooking live',
    'fitness goals',
    'travel vlog',
    'comedy night',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('query')) {
      _query = args['query'] as String;
      _searchController.text = _query;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    setState(() {
      _query = value.trim();
      if (_query.isNotEmpty) _isLoading = true;
    });
    if (_query.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => _isLoading = false);
      });
    }
  }

  void _submitSearch(String value) {
    final q = value.trim();
    if (q.isEmpty) return;
    setState(() {
      _recentSearches.remove(q);
      _recentSearches.insert(0, q);
      if (_recentSearches.length > 10) {
        _recentSearches = _recentSearches.sublist(0, 10);
      }
    });
  }

  void _removeRecent(String term) =>
      setState(() => _recentSearches.remove(term));
  void _clearRecent() => setState(() => _recentSearches.clear());

  void _applyTerm(String term) {
    _searchController.text = term;
    _onSearch(term);
    _submitSearch(term);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              _buildSearchBar(),
              _buildFilterChips(),
              const SizedBox(height: 12),
              if (_query.isNotEmpty) _buildTabBar(),
              Expanded(
                child: _query.isEmpty
                    ? _buildEmptyQueryContent()
                    : _isLoading
                        ? _buildShimmer()
                        : _buildResults(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -- Search bar --------------------------------------------------------------

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 16, 10),
      color: AppColors.background,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.white, size: 20,),
            onPressed: () => Get.back(),
          ),
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _focusNode,
                style: const TextStyle(color: AppColors.white, fontSize: 14),
                cursorColor: AppColors.primary,
                textInputAction: TextInputAction.search,
                onChanged: _onSearch,
                onSubmitted: _submitSearch,
                decoration: InputDecoration(
                  hintText: 'Search users, lives, posts...',
                  hintStyle:
                      const TextStyle(color: AppColors.grey, fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.grey, size: 20,),
                  suffixIcon: _query.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            _onSearch('');
                          },
                          child: const Icon(Icons.cancel_rounded,
                              color: AppColors.grey, size: 18,),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -- Filter chips ------------------------------------------------------------

  Widget _buildFilterChips() {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _chip('Online Only', _onlineOnly,
              () => setState(() => _onlineOnly = !_onlineOnly),),
          const SizedBox(width: 8),
          _chip(
              'VIP Only', _vipOnly, () => setState(() => _vipOnly = !_vipOnly),),
          const SizedBox(width: 8),
          _chip(
              'Live Now', _liveNow, () => setState(() => _liveNow = !_liveNow),),
          const SizedBox(width: 8),
          _chip('Nearby', _nearby, () => setState(() => _nearby = !_nearby)),
        ],
      ),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: active ? AppColors.primaryGradient : null,
          color: active ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? Colors.transparent : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? AppColors.white : AppColors.grey,
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // -- Tab bar -----------------------------------------------------------------

  Widget _buildTabBar() {
    return Container(
      color: AppColors.background,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.grey,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        tabs: _tabs.map((t) => Tab(text: t)).toList(),
      ),
    );
  }

  // -- Empty query: trending + recent ------------------------------------------

  Widget _buildEmptyQueryContent() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      physics: const BouncingScrollPhysics(),
      children: [
        if (_recentSearches.isNotEmpty) ...[
          _sectionHeader('Recent Searches', trailing: _clearAllButton()),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _recentSearches.map((term) => _recentChip(term)).toList(),
          ),
          const SizedBox(height: 32),
        ],
        _sectionHeader('🔥 Trending Searches'),
        const SizedBox(height: 16),
        ..._trending.asMap().entries.map((e) => _trendingTile(e.key, e.value)),
      ],
    );
  }

  Widget _sectionHeader(String title, {Widget? trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins'),),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _clearAllButton() {
    return GestureDetector(
      onTap: _clearRecent,
      child: const Text('Clear All',
          style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w700),),
    );
  }

  Widget _recentChip(String term) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => _applyTerm(term),
            child: Text(term,
                style: const TextStyle(color: AppColors.white, fontSize: 13, fontWeight: FontWeight.w500),),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _removeRecent(term);
            },
            child: const Icon(Icons.close_rounded,
                color: AppColors.grey, size: 16,),
          ),
        ],
      ),
    );
  }

  Widget _trendingTile(int index, String term) {
    return InkWell(
      onTap: () => _applyTerm(term),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: index < 3 ? AppColors.primary : AppColors.grey,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(term,
                  style: const TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w500),),
            ),
            const Icon(Icons.north_west_rounded,
                color: AppColors.grey, size: 18,),
          ],
        ),
      ),
    );
  }

  // -- Results -----------------------------------------------------------------

  Widget _buildResults() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildUserResults(),
        _buildLiveResults(),
        _buildPostResults(),
        _buildHashtagResults(),
      ],
    );
  }

  // Users tab
  Widget _buildUserResults() {
    var users = MockData.users.where((UserModel u) {
      final q = _query.toLowerCase();
      final match = u.displayName.toLowerCase().contains(q) ||
          u.username.toLowerCase().contains(q);
      if (!match) return false;
      if (_onlineOnly && !u.isOnline) return false;
      if (_vipOnly && u.vipLevel == 0) return false;
      if (_liveNow && !u.isLive) return false;
      return true;
    }).toList();

    if (users.isEmpty) {
      return _emptyState(Icons.person_search_rounded, 'No users found');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      physics: const BouncingScrollPhysics(),
      itemCount: users.length,
      itemBuilder: (_, i) => _userTile(users[i]),
    );
  }

  Widget _userTile(UserModel user) {
    return InkWell(
      onTap: () => Get.toNamed(AppRoutes.userProfile, arguments: {'userId': user.uid}),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            UserAvatar(
              url: user.avatar,
              size: 56,
              isOnline: user.isOnline,
              isLive: user.isLive,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(user.displayName,
                            style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,),
                            overflow: TextOverflow.ellipsis,),
                      ),
                      if (user.isVerified) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.verified_rounded,
                            color: AppColors.primary, size: 16,),
                      ],
                      if (user.vipLevel > 0) ...[
                        const SizedBox(width: 6),
                        _vipBadge(user.vipLevel),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('@${user.username}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),),
                      const SizedBox(width: 8),
                      _levelBadge(user.level),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatCount(user.followers)} followers',
                    style: const TextStyle(color: AppColors.grey, fontSize: 11, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _followButton(),
          ],
        ),
      ),
    );
  }

  Widget _levelBadge(int level) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text('Lv.$level',
          style: const TextStyle(
              color: AppColors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,),),
    );
  }

  Widget _vipBadge(int vipLevel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text('VIP$vipLevel',
          style: const TextStyle(
              color: AppColors.background,
              fontSize: 9,
              fontWeight: FontWeight.w900,),),
    );
  }

  Widget _followButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text('Follow',
          style: TextStyle(
              color: AppColors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,),),
    );
  }

  // Lives tab
  Widget _buildLiveResults() {
    var lives = MockData.lives.where((LiveModel l) {
      final q = _query.toLowerCase();
      return l.title.toLowerCase().contains(q) ||
          l.hostName.toLowerCase().contains(q);
    }).toList();

    if (lives.isEmpty) {
      return _emptyState(Icons.live_tv_rounded, 'No live streams found');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      itemCount: lives.length,
      itemBuilder: (_, i) => _liveTile(lives[i]),
    );
  }

  Widget _liveTile(LiveModel live) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.watchLive, arguments: live),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(16)),
              child: Stack(
                children: [
                  Container(
                    width: 120,
                    height: 90,
                    color: AppColors.surface,
                    child: live.thumbnail.isNotEmpty
                        ? Image.network(live.thumbnail,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.live_tv_rounded,
                                color: AppColors.grey,),)
                        : const Icon(Icons.live_tv_rounded,
                            color: AppColors.grey,),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4,),
                      decoration: BoxDecoration(
                        color: AppColors.liveRed,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('LIVE',
                          style: TextStyle(
                              color: AppColors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,),),
                    ),
                  ),
                ],
              ),
            ),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(live.title,
                        style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        CircleAvatar(radius: 10, backgroundImage: NetworkImage(live.hostAvatar)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(live.hostName,
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.remove_red_eye_rounded,
                            color: AppColors.grey, size: 14,),
                        const SizedBox(width: 6),
                        Text(_formatCount(live.viewerCount),
                            style: const TextStyle(
                                color: AppColors.grey, fontSize: 12, fontWeight: FontWeight.w600),),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Posts tab
  Widget _buildPostResults() {
    final posts = MockData.posts.where((p) => p.mediaUrls.isNotEmpty).toList();

    if (posts.isEmpty) {
      return _emptyState(Icons.grid_on_rounded, 'No posts found');
    }

    return GridView.builder(
      padding: const EdgeInsets.all(4),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: posts.length,
      itemBuilder: (_, i) => _postTile(posts[i]),
    );
  }

  Widget _postTile(PostModel post) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.postDetail, arguments: post),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              color: AppColors.surface,
              child: post.mediaUrls.isNotEmpty
                  ? Image.network(post.mediaUrls.first,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image_rounded, color: AppColors.grey),)
                  : const Icon(Icons.image_rounded, color: AppColors.grey),
            ),
          ),
          Positioned(
            bottom: 6,
            left: 6,
            child: Row(
              children: [
                const Icon(Icons.favorite_rounded,
                    color: AppColors.white, size: 12,),
                const SizedBox(width: 4),
                Text(_formatCount(post.likes),
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        shadows: [
                          Shadow(color: Colors.black54, blurRadius: 4),
                        ],),),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Hashtags tab
  Widget _buildHashtagResults() {
    final tags = [
      {'tag': '#${_query.replaceAll(' ', '')}', 'posts': 128400, 'trending': true},
      {'tag': '#${_query}live', 'posts': 54200, 'trending': true},
      {'tag': '#${_query}challenge', 'posts': 32100, 'trending': false},
      {'tag': '#${_query}viral', 'posts': 21800, 'trending': false},
      {'tag': '#${_query}2024', 'posts': 9300, 'trending': false},
    ];

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      physics: const BouncingScrollPhysics(),
      itemCount: tags.length,
      itemBuilder: (_, i) => _hashtagTile(tags[i]),
    );
  }

  Widget _hashtagTile(Map<String, dynamic> data) {
    return InkWell(
      onTap: () => Get.toNamed(AppRoutes.hashtagFeed, arguments: {'hashtag': (data['tag'] as String).substring(1)}),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text('#',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,),),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(data['tag'] as String,
                          style: const TextStyle(
                               color: AppColors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,),),
                      if (data['trending'] == true) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2,),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                          ),
                          child: const Text('Trending',
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,),),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${_formatCount(data['posts'] as int)} posts',
                      style:
                          const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.grey, size: 20,),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 8,
      itemBuilder: (_, __) => Container(
        height: 80,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _emptyState(IconData icon, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.grey.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: AppColors.grey, fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }
}
