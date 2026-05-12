import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/discover_controller.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- AI Recommendations Screen ------------------------------------------------
class AIRecommendationsScreen extends StatefulWidget {
  const AIRecommendationsScreen({super.key});
  @override
  State<AIRecommendationsScreen> createState() =>
      _AIRecommendationsScreenState();
}

class _AIRecommendationsScreenState extends State<AIRecommendationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _discoverCtrl = Get.find<DiscoverController>();

  static const _allInterests = [
    'Music',
    'Gaming',
    'Dance',
    'Comedy',
    'Art',
    'Fitness',
    'Travel',
    'Cooking',
    'Fashion',
    'Tech',
    'Sports',
    'Education',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.background,
            elevation: 0,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.white),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _AIHeader(),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [
                Tab(text: '✨ For You'),
                Tab(text: '🎙️ Hosts'),
                Tab(text: '⚙️ Preferences'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _ForYouTab(),
            _RecommendedHostsTab(),
            _PreferencesTab(
              interests: _discoverCtrl.userInterests,
              allInterests: _allInterests,
              onToggle: (interest) {
                if (_discoverCtrl.userInterests.contains(interest)) {
                  _discoverCtrl.userInterests.remove(interest);
                } else {
                  _discoverCtrl.userInterests.add(interest);
                }
                _discoverCtrl.loadDiscoverContent();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AIHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 56, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Text('🤖', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('AI Recommendations',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins')),
              Text('Personalized just for you',
                  style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.6),
                      fontSize: 13)),
            ]),
          ]),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border:
                  Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: const Row(children: [
              Icon(Icons.auto_awesome_rounded,
                  color: AppColors.primary, size: 14),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Based on your watch history, interests, and activity',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

// --- For You Tab --------------------------------------------------------------
class _ForYouTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      physics: const BouncingScrollPhysics(),
      children: [
        _RecommendSection(
          title: '📺 Live Now For You',
          subtitle: 'Based on your interests',
          items: MockData.lives
              .take(3)
              .map((l) => _RecommendItem(
                    id: l.id,
                    title: l.title,
                    subtitle: '${l.viewerCount} watching',
                    image: l.coverImage,
                    badge: 'LIVE',
                    badgeColor: AppColors.liveRed,
                    onTap: () => Get.toNamed(AppRoutes.watchLive, arguments: l),
                  ))
              .toList(),
        ),
        const SizedBox(height: 24),
        _RecommendSection(
          title: '🔥 Trending Hosts',
          subtitle: 'Popular in your region',
          items: MockData.users
              .take(4)
              .map((u) => _RecommendItem(
                    id: u.uid,
                    title: u.displayName,
                    subtitle: '${_fmt(u.followers)} followers',
                    image: u.avatar,
                    badge: u.isLive ? 'LIVE' : null,
                    badgeColor: AppColors.liveRed,
                    isCircle: true,
                    onTap: () => Get.toNamed(AppRoutes.userProfile,
                        arguments: {'userId': u.uid}),
                  ))
              .toList(),
        ),
        const SizedBox(height: 24),
        _RecommendSection(
          title: '🎮 Games You Might Like',
          subtitle: 'Based on your gaming activity',
          items: [
            _RecommendItem(
              id: 'g1',
              title: 'Lucky Wheel',
              subtitle: '2.4K playing now',
              image: 'https://picsum.photos/seed/game1/300/300',
              badge: 'HOT',
              badgeColor: AppColors.error,
              onTap: () => Get.toNamed(AppRoutes.luckyWheel),
            ),
            _RecommendItem(
              id: 'g2',
              title: 'Poker King',
              subtitle: '1.8K playing now',
              image: 'https://picsum.photos/seed/game2/300/300',
              badge: 'NEW',
              badgeColor: AppColors.success,
              onTap: () => Get.toNamed(AppRoutes.pokerKing),
            ),
            _RecommendItem(
              id: 'g3',
              title: 'Lucky Flip',
              subtitle: '3.1K playing now',
              image: 'https://picsum.photos/seed/game3/300/300',
              badge: null,
              badgeColor: null,
              onTap: () => Get.toNamed(AppRoutes.luckyFlip),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _RecommendSection(
          title: '📸 Posts You\'ll Love',
          subtitle: 'Curated from your feed',
          items: MockData.posts
              .take(3)
              .map((p) => _RecommendItem(
                    id: p.id,
                    title: p.userName,
                    subtitle: p.caption.length > 40
                        ? '${p.caption.substring(0, 40)}...'
                        : p.caption,
                    image: p.mediaUrls.isNotEmpty
                        ? p.mediaUrls.first
                        : 'https://picsum.photos/seed/${p.id}/300/300',
                    badge: p.type.name == 'reel' ? 'REEL' : null,
                    badgeColor: AppColors.primary,
                    onTap: () =>
                        Get.toNamed(AppRoutes.postDetail, arguments: p),
                  ))
              .toList(),
        ),
      ],
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _RecommendSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<_RecommendItem> items;
  const _RecommendSection(
      {required this.title, required this.subtitle, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800)),
              Text(subtitle,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
            ]),
            TextButton(
              onPressed: () => Get.toNamed(AppRoutes.discover),
              child: const Text('See all',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (_, i) => _RecommendCard(item: items[i]),
          ),
        ),
      ],
    );
  }
}

class _RecommendCard extends StatelessWidget {
  final _RecommendItem item;
  const _RecommendCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        width: 110,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Stack(
              children: [
                item.isCircle
                    ? Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.primaryGradient),
                        child: CircleAvatar(
                          radius: 38,
                          backgroundImage: item.image.isNotEmpty
                              ? NetworkImage(item.image)
                              : null,
                          backgroundColor: AppColors.surface,
                          child: item.image.isEmpty
                              ? const Icon(Icons.person_rounded,
                                  color: AppColors.grey)
                              : null,
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(
                          item.image,
                          width: 110,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                              width: 110,
                              height: 80,
                              color: AppColors.surface,
                              child: const Icon(Icons.image_rounded,
                                  color: AppColors.grey)),
                        ),
                      ),
                if (item.badge != null)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: item.badgeColor,
                          borderRadius: BorderRadius.circular(6)),
                      child: Text(item.badge!,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w900)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(item.title,
                style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center),
            Text(item.subtitle,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 10),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// --- Recommended Hosts Tab ----------------------------------------------------
class _RecommendedHostsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: MockData.users.length,
      itemBuilder: (_, i) {
        final user = MockData.users[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(children: [
            Stack(children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: user.isLive
                            ? AppColors.liveRed
                            : Colors.transparent,
                        width: 2)),
                child: CircleAvatar(
                    radius: 28, backgroundImage: NetworkImage(user.avatar)),
              ),
              if (user.isLive)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(
                        color: AppColors.liveRed,
                        borderRadius: BorderRadius.circular(8)),
                    child: const Text('LIVE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w900)),
                  ),
                ),
            ]),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text(user.displayName,
                          style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800)),
                      if (user.isVerified) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.verified_rounded,
                            color: AppColors.primary, size: 16),
                      ],
                    ]),
                    Text(
                        '${_fmt(user.followers)} followers • ${user.interests.take(2).join(', ')}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8)),
                      child: const Text('🤖 AI Match: 94%',
                          style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w800)),
                    ),
                  ]),
            ),
            Column(children: [
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.userProfile,
                    arguments: {'userId': user.uid}),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(24)),
                  child: const Text('Follow',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800)),
                ),
              ),
              if (user.isLive) ...[
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () =>
                      Get.toNamed(AppRoutes.watchLive, arguments: user),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                        color: AppColors.liveRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: AppColors.liveRed.withValues(alpha: 0.3))),
                    child: const Text('Watch',
                        style: TextStyle(
                            color: AppColors.liveRed,
                            fontSize: 13,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ]),
          ]),
        );
      },
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Preferences Tab ---------------------------------------------------------
class _PreferencesTab extends StatelessWidget {
  final RxList<String> interests;
  final List<String> allInterests;
  final Function(String) onToggle;

  const _PreferencesTab(
      {required this.interests,
      required this.allInterests,
      required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      physics: const BouncingScrollPhysics(),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 4))
            ],
          ),
          child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('⚙️ Customize Your Feed',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Text(
                    'Select your interests to get better recommendations. The AI learns from your activity.',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.5)),
              ]),
        ),
        const SizedBox(height: 24),
        const Text('Your Interests',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Obx(() => Wrap(
              spacing: 12,
              runSpacing: 12,
              children: allInterests.map((interest) {
                final isSelected = interests.contains(interest);
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onToggle(interest);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppColors.primaryGradient : null,
                      color: isSelected ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : AppColors.border),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2))
                            ]
                          : null,
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (isSelected) ...[
                        const Icon(Icons.check_rounded,
                            color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                      ],
                      Text(interest,
                          style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w500)),
                    ]),
                  ),
                );
              }).toList(),
            )),
        const SizedBox(height: 32),
        GestureDetector(
          onTap: () {
            HapticFeedback.mediumImpact();
            Get.snackbar(
              '✅ Preferences Saved!',
              'Your recommendations will be updated shortly',
              backgroundColor: AppColors.success.withValues(alpha: 0.9),
              colorText: Colors.white,
              duration: const Duration(seconds: 3),
              snackPosition: SnackPosition.TOP,
              margin: const EdgeInsets.all(16),
              borderRadius: 16,
              icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4))
                ]),
            child: const Center(
                child: Text('Save Preferences',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800))),
          ),
        ),
      ],
    );
  }
}

class _RecommendItem {
  final String id;
  final String title;
  final String subtitle;
  final String image;
  final String? badge;
  final Color? badgeColor;
  final bool isCircle;
  final VoidCallback onTap;
  const _RecommendItem(
      {required this.id,
      required this.title,
      required this.subtitle,
      required this.image,
      required this.badge,
      required this.badgeColor,
      required this.onTap,
      this.isCircle = false});
}
