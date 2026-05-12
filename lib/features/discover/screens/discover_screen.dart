import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

// --- Quick access items -------------------------------------------------------
const _quickItems = [
  {'icon': '🎮', 'label': 'Games', 'route': AppRoutes.gamesLobby, 'color': 0xFF6A11CB},
  {'icon': '🎙️', 'label': 'Voice Room', 'route': AppRoutes.voiceChatLobby, 'color': 0xFF2575FC},
  {'icon': '🎰', 'label': 'Daily Spin', 'route': AppRoutes.dailySpin, 'color': 0xFFFFD700},
  {'icon': '🎲', 'label': 'Random Match', 'route': AppRoutes.randomMatch, 'color': 0xFFFF4D8D},
  {'icon': '🏆', 'label': 'Ranking', 'route': AppRoutes.ranking, 'color': 0xFFFF8C42},
  {'icon': '👨‍👩‍👧‍👦', 'label': 'Family', 'route': AppRoutes.family, 'color': 0xFF11998E},
  {'icon': '🌟', 'label': 'Talents', 'route': AppRoutes.talents, 'color': 0xFFE91E63},
  {'icon': '🎬', 'label': 'VLOGs', 'route': AppRoutes.vlog, 'color': 0xFFFF5722},
  {'icon': '🎉', 'label': 'Events', 'route': AppRoutes.events, 'color': 0xFF9C27B0},
  {'icon': '💎', 'label': 'VIP', 'route': AppRoutes.vip, 'color': 0xFF00BCD4},
  {'icon': '🛍️', 'label': 'Shop', 'route': AppRoutes.shop, 'color': 0xFF4CAF50},
  {'icon': '🔥', 'label': 'Trending', 'route': AppRoutes.trending, 'color': 0xFFFF4500},
  {'icon': '⚔️', 'label': 'Battle Pass', 'route': AppRoutes.battlePass, 'color': 0xFF6A11CB},
  {'icon': '🏅', 'label': 'Achievements', 'route': AppRoutes.achievements, 'color': 0xFFFFD700},
  {'icon': '🤖', 'label': 'For You', 'route': AppRoutes.aiRecommendations, 'color': 0xFF6A11CB},
];

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});
  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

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
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // -- App bar ------------------------------------------------------
          SliverAppBar(
            floating: true,
            snap: true,
            pinned: true,
            backgroundColor: AppColors.background,
            elevation: 0,
            title: ShaderMask(
              shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
              child: const Text('Discover',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.white, fontFamily: 'Poppins')),
            ),
            actions: [
              IconButton(icon: const Icon(Icons.location_on_rounded, color: AppColors.white), onPressed: () => Get.toNamed(AppRoutes.nearby)),
              IconButton(icon: const Icon(Icons.notifications_outlined, color: AppColors.white), onPressed: () => Get.toNamed(AppRoutes.notifications)),
              const SizedBox(width: 8),
            ],
          ),

          // -- Search bar ---------------------------------------------------
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.search),
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(23),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search_rounded, color: AppColors.grey, size: 20),
                      SizedBox(width: 10),
                      Text('Search users, lives, hashtags...', style: TextStyle(color: AppColors.hintText, fontSize: 14, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // -- Quick access grid --------------------------------------------
          SliverToBoxAdapter(child: _QuickAccessGrid()),

          // -- Live now banner ----------------------------------------------
          SliverToBoxAdapter(child: _LiveNowBanner()),

          // -- Trending hosts -----------------------------------------------
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: _SectionHeader(title: 'Trending Hosts', route: AppRoutes.ranking),
            ),
          ),
          SliverToBoxAdapter(child: _TrendingHosts()),

          // -- Events banner ------------------------------------------------
          SliverToBoxAdapter(child: _EventsBanner()),

          // -- Tabs: For You / New Users / Nearby ---------------------------
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: TabBar(
                controller: _tabCtrl,
                indicator: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: AppColors.primaryGradient),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.grey,
                labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                tabs: const [Tab(text: 'For You'), Tab(text: 'New Users'), Tab(text: 'Nearby')],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 380,
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _UserGrid(users: MockData.users),
                  _UserGrid(users: MockData.users.reversed.toList()),
                  _UserGrid(users: MockData.users.take(6).toList()),
                ],
              ),
            ),
          ),

          // -- Voice rooms --------------------------------------------------
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: _SectionHeader(title: 'Voice Rooms', route: AppRoutes.voiceChatLobby),
            ),
          ),
          SliverToBoxAdapter(child: _VoiceRoomRow()),

          // -- Games promo --------------------------------------------------
          SliverToBoxAdapter(child: _GamesPromo()),

          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}

// --- Quick Access Grid --------------------------------------------------------
class _QuickAccessGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: GridView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.1,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: _quickItems.length,
        itemBuilder: (_, i) {
          final item = _quickItems[i];
          final color = Color(item['color'] as int);
          return GestureDetector(
            onTap: () => Get.toNamed(item['route'] as String),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: 0.25), width: 1.5),
                    boxShadow: [BoxShadow(color: color.withValues(alpha: 0.05), blurRadius: 8, spreadRadius: 2)],
                  ),
                  child: Center(child: Text(item['icon'] as String, style: const TextStyle(fontSize: 24))),
                ),
                const SizedBox(height: 6),
                Text(item['label'] as String,
                    style: const TextStyle(color: AppColors.white, fontSize: 11, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          );
        },
      ),
    );
  }
}

// --- Live Now Banner ----------------------------------------------------------
class _LiveNowBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.liveList),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(gradient: AppColors.liveGradient, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: AppColors.liveRed.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))]),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
              child: const Row(children: [
                Icon(Icons.circle, color: Colors.white, size: 8),
                SizedBox(width: 6),
                Text('LIVE NOW', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.5)),
              ]),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('5 hosts are live right now!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 4),
                  Row(children: MockData.users.take(4).map((u) => Padding(padding: const EdgeInsets.only(right: 6), child: UserAvatar(url: u.avatar, size: 24))).toList()),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 18),
          ],
        ),
      ),
    );
  }
}

// --- Trending Hosts -----------------------------------------------------------
class _TrendingHosts extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: MockData.users.length,
        itemBuilder: (_, i) {
          final user = MockData.users[i];
          return GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.userProfile, arguments: {'userId': user.uid}),
            child: Container(
              width: 84,
              margin: const EdgeInsets.only(right: 12),
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(padding: const EdgeInsets.all(2), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: user.isLive ? AppColors.liveRed : AppColors.border, width: 2)), child: UserAvatar(url: user.avatar, size: 64)),
                      if (i < 3)
                        Positioned(
                          top: 0, left: 0,
                          child: Container(
                            width: 24, height: 24,
                            decoration: BoxDecoration(color: i == 0 ? AppColors.rankGold : i == 1 ? AppColors.rankSilver : AppColors.rankBronze, shape: BoxShape.circle, border: Border.all(color: Colors.black, width: 2)),
                            child: Center(child: Text('${i + 1}', style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w900))),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(user.displayName.split(' ').first, style: const TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                  Text('Lv.${user.level}', style: const TextStyle(color: AppColors.grey, fontSize: 10, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- Events Banner ------------------------------------------------------------
class _EventsBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.events),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        height: 100,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF6A11CB), Color(0xFF2575FC)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: const Color(0xFF6A11CB).withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            const SizedBox(width: 20),
            const Text('⭐', style: TextStyle(fontSize: 48)),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Weekly Star Contest', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
                  SizedBox(height: 4),
                  Text('Top gifters win exclusive rewards!', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: const Text('Join', style: TextStyle(color: Color(0xFF6A11CB), fontWeight: FontWeight.w900, fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }
}

// --- User Grid ----------------------------------------------------------------
class _UserGrid extends StatelessWidget {
  final List<UserModel> users;
  const _UserGrid({required this.users});

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return const Center(child: Text('No users found', style: TextStyle(color: AppColors.grey)));
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 0.72, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: users.length.clamp(0, 6),
      itemBuilder: (_, i) {
        final user = users[i];
        return GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.userProfile, arguments: {'userId': user.uid}),
          child: Container(
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                UserAvatar(url: user.avatar, size: 56, isLive: user.isLive),
                const SizedBox(height: 8),
                Text(user.displayName, style: const TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                Text('Lv.${user.level}', style: const TextStyle(color: AppColors.grey, fontSize: 10, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(10)),
                  child: const Text('Follow', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- Voice Room Row -----------------------------------------------------------
class _VoiceRoomRow extends StatelessWidget {
  final _rooms = const [
    {'name': 'Chill Music', 'listeners': 42, 'color': 0xFFFF4D8D, 'icon': '🎧'},
    {'name': 'Late Night Chat', 'listeners': 28, 'color': 0xFF2575FC, 'icon': '🌙'},
    {'name': 'Gaming Lounge', 'listeners': 65, 'color': 0xFF6A11CB, 'icon': '🎮'},
    {'name': 'Study Together', 'listeners': 19, 'color': 0xFF00C853, 'icon': '📚'},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _rooms.length,
        itemBuilder: (_, i) {
          final room = _rooms[i] as Map<String, dynamic>;
          final color = Color(room['color'] as int);
          return GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.voiceChatLobby),
            child: Container(
              width: 150,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.4)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    Text(room['icon'] as String, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Expanded(child: Text(room['name'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                  Row(children: [
                    const Icon(Icons.headphones_rounded, color: Colors.white70, size: 14),
                    const SizedBox(width: 6),
                    Text('${room['listeners']} listening', style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500)),
                  ]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- Games Promo -------------------------------------------------------------
class _GamesPromo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.gamesLobby),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFF7971E), Color(0xFFFFD200)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: const Color(0xFFF7971E).withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Row(
          children: [
            const Text('🎮', style: TextStyle(fontSize: 48)),
            const SizedBox(width: 18),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Play & Win Coins!', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 18)),
                  SizedBox(height: 4),
                  Text('18 games • Win up to 5M coins', style: TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(14)),
              child: const Text('Play Now', style: TextStyle(color: Color(0xFFFFD200), fontWeight: FontWeight.w900, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Section header -----------------------------------------------------------
class _SectionHeader extends StatelessWidget {
  final String title, route;
  const _SectionHeader({required this.title, required this.route});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
          GestureDetector(
            onTap: () => Get.toNamed(route),
            child: const Row(children: [
              Text('See All', style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w700)),
              Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 20),
            ]),
          ),
        ],
      );
}
