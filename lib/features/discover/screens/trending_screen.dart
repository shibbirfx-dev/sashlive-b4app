import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Trending Hashtags Screen -------------------------------------------------
class TrendingScreen extends StatefulWidget {
  const TrendingScreen({super.key});
  @override
  State<TrendingScreen> createState() => _TrendingScreenState();
}

class _TrendingScreenState extends State<TrendingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _searchCtrl = TextEditingController();
  final RxBool _isSearching = false.obs;
  final RxString _searchQuery = ''.obs;

  static final _trendingTags = [
    const _TrendingTag(
        tag: 'SashLive', posts: 234500, isHot: true, category: 'Platform',),
    const _TrendingTag(
        tag: 'DanceChallenge', posts: 189000, isHot: true, category: 'Dance',),
    const _TrendingTag(
        tag: 'LiveMusic', posts: 156000, isHot: false, category: 'Music',),
    const _TrendingTag(
        tag: 'GamingLive', posts: 134000, isHot: true, category: 'Gaming',),
    const _TrendingTag(
        tag: 'PKBattle', posts: 98000, isHot: false, category: 'Live',),
    const _TrendingTag(
        tag: 'NightStream', posts: 87000, isHot: false, category: 'Chat',),
    const _TrendingTag(
        tag: 'TopGifter', posts: 76000, isHot: true, category: 'Gifting',),
    const _TrendingTag(
        tag: 'WeeklyStar', posts: 65000, isHot: false, category: 'Contest',),
    const _TrendingTag(
        tag: 'NewStreamer', posts: 54000, isHot: false, category: 'Community',),
    const _TrendingTag(
        tag: 'FamilyLive', posts: 43000, isHot: false, category: 'Family',),
    const _TrendingTag(
        tag: 'CookingLive', posts: 38000, isHot: false, category: 'Cooking',),
    const _TrendingTag(
        tag: 'FitnessStream', posts: 32000, isHot: false, category: 'Fitness',),
    const _TrendingTag(
        tag: 'TravelLive', posts: 28000, isHot: false, category: 'Travel',),
    const _TrendingTag(
        tag: 'ComedyNight', posts: 24000, isHot: true, category: 'Comedy',),
    const _TrendingTag(
        tag: 'ArtStream', posts: 19000, isHot: false, category: 'Art',),
  ];

  static final _categories = [
    'All',
    'Music',
    'Gaming',
    'Dance',
    'Chat',
    'Cooking',
    'Art',
    'Fitness',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: Obx(() => _isSearching.value
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                style: const TextStyle(color: AppColors.white),
                decoration: const InputDecoration(
                  hintText: 'Search hashtags...',
                  hintStyle: TextStyle(color: AppColors.grey),
                  border: InputBorder.none,
                ),
                onChanged: (v) => _searchQuery.value = v,
              )
            : const Text(
                '🔥 Trending',
                style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Poppins',),
              ),),
        actions: [
          Obx(() => IconButton(
                icon: Icon(
                  _isSearching.value
                      ? Icons.close_rounded
                      : Icons.search_rounded,
                  color: AppColors.white,
                ),
                onPressed: () {
                  _isSearching.value = !_isSearching.value;
                  if (!_isSearching.value) {
                    _searchCtrl.clear();
                    _searchQuery.value = '';
                  }
                },
              ),),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [
            Tab(text: 'Hashtags'),
            Tab(text: 'Topics'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _HashtagsTab(
            tags: _trendingTags,
            searchQuery: _searchQuery,
          ),
          _TopicsTab(categories: _categories),
        ],
      ),
    );
  }
}

// --- Hashtags Tab -------------------------------------------------------------
class _HashtagsTab extends StatelessWidget {
  final List<_TrendingTag> tags;
  final RxString searchQuery;
  const _HashtagsTab({required this.tags, required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final q = searchQuery.value.toLowerCase();
      final filtered = q.isEmpty
          ? tags
          : tags.where((t) => t.tag.toLowerCase().contains(q)).toList();

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        physics: const BouncingScrollPhysics(),
        itemCount: filtered.length,
        itemBuilder: (_, i) => _TagRow(tag: filtered[i], rank: i + 1),
      );
    });
  }
}

// --- Tag Row ------------------------------------------------------------------
class _TagRow extends StatelessWidget {
  final _TrendingTag tag;
  final int rank;
  const _TagRow({required this.tag, required this.rank});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showTagSheet(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Rank
            SizedBox(
              width: 36,
              child: rank <= 3 
                ? Text(['🥇', '🥈', '🥉'][rank - 1], style: const TextStyle(fontSize: 24))
                : Text('#$rank',
                    style: const TextStyle(color: AppColors.grey, fontSize: 13, fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                  ),
            ),
            const SizedBox(width: 12),
            // Tag info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(
                      '#${tag.tag}',
                      style: const TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    if (tag.isHot) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                        ),
                        child: const Text('🔥 HOT',
                            style: TextStyle(color: AppColors.error, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                      ),
                    ],
                  ],),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text(_fmt(tag.posts), style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                    const Text(' posts', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(6)),
                      child: Text(tag.category, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w500)),
                    ),
                  ],),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  void _showTagSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _TagDetailSheet(tag: tag),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Tag Detail Sheet ---------------------------------------------------------
class _TagDetailSheet extends StatelessWidget {
  final _TrendingTag tag;
  const _TagDetailSheet({required this.tag});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Color(0xFF161616),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(16)),
                child: const Center(child: Text('#', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900))),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('#${tag.tag}', style: const TextStyle(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
                    Text('${_fmt(tag.posts)} posts • ${tag.category} content', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  Get.back();
                  Get.toNamed(AppRoutes.search, arguments: {'query': '#${tag.tag}'});
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(24)),
                  child: const Text('Explore', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
                ),
              ),
            ],),
          ),
          const Divider(color: AppColors.border, height: 1),
          // Posts grid preview
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8,
              ),
              itemCount: 15,
              itemBuilder: (_, i) => ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  'https://picsum.photos/seed/${tag.tag}$i/300/300',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: AppColors.surface, child: const Icon(Icons.image_rounded, color: AppColors.grey)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Topics Tab ---------------------------------------------------------------
class _TopicsTab extends StatelessWidget {
  final List<String> categories;
  const _TopicsTab({required this.categories});

  static const _topicData = [
    {'name': 'Music', 'icon': '🎵', 'streams': 12400, 'color': Color(0xFFFF4D8D)},
    {'name': 'Gaming', 'icon': '🎮', 'streams': 9800, 'color': Color(0xFF6A11CB)},
    {'name': 'Dance', 'icon': '💃', 'streams': 8900, 'color': Color(0xFFFF8C42)},
    {'name': 'Chat', 'icon': '💬', 'streams': 7600, 'color': Color(0xFF2575FC)},
    {'name': 'Cooking', 'icon': '🍳', 'streams': 4500, 'color': Color(0xFF11998E)},
    {'name': 'Art', 'icon': '🎨', 'streams': 3200, 'color': Color(0xFF9C27B0)},
    {'name': 'Fitness', 'icon': '💪', 'streams': 2800, 'color': Color(0xFFF7971E)},
    {'name': 'Travel', 'icon': '✈️', 'streams': 2100, 'color': Color(0xFF00BCD4)},
    {'name': 'Comedy', 'icon': '😂', 'streams': 1900, 'color': Color(0xFFFFD700)},
    {'name': 'Education', 'icon': '📚', 'streams': 1400, 'color': Color(0xFF4CAF50)},
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 1.3,
      ),
      itemCount: _topicData.length,
      itemBuilder: (_, i) {
        final t = _topicData[i];
        final color = t['color'] as Color;
        return GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.search, arguments: {'category': t['name']}),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.4)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t['icon'] as String, style: const TextStyle(fontSize: 32)),
                const Spacer(),
                Text(t['name'] as String, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
                Text('${_fmt(t['streams'] as int)} live now', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 11, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        );
      },
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _TrendingTag {
  final String tag;
  final int posts;
  final bool isHot;
  final String category;
  const _TrendingTag({required this.tag, required this.posts, required this.isHot, required this.category});
}
