import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/routes/app_routes.dart';

/// Nobility Leaderboard  SashLive-style ranking of nobility title holders
class NobilityLeaderboardScreen extends StatefulWidget {
  const NobilityLeaderboardScreen({super.key});
  @override
  State<NobilityLeaderboardScreen> createState() =>
      _NobilityLeaderboardScreenState();
}

class _NobilityLeaderboardScreenState extends State<NobilityLeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  static const _tiers = [
    {'name': 'Emperor', 'emoji': '👑', 'color': Color(0xFFFF0000)},
    {'name': 'King', 'emoji': '🤴', 'color': Color(0xFFFFD700)},
    {'name': 'Duke', 'emoji': '🏰', 'color': Color(0xFF9370DB)},
    {'name': 'Marquis', 'emoji': '🎩', 'color': Color(0xFF4169E1)},
    {'name': 'Earl', 'emoji': '🛡️', 'color': Color(0xFF00CED1)},
    {'name': 'Viscount', 'emoji': '⚔️', 'color': Color(0xFF32CD32)},
    {'name': 'Baron', 'emoji': '💎', 'color': Color(0xFFC0C0C0)},
  ];

  // Mock nobility holders
  static final _holders = List.generate(20, (i) {
    final user = MockData.users[i % MockData.users.length];
    final tier = _tiers[i % _tiers.length];
    return {
      'user': user,
      'tier': tier,
      'since': DateTime.now().subtract(Duration(days: i * 3 + 1)),
      'coins': 50000 - i * 2000,
    };
  });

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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppColors.background,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF8B4513),
                      Color(0xFFD4AF37),
                      Color(0xFFFFD700),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 40),
                      Icon(Icons.workspace_premium_rounded,
                          color: Colors.white, size: 48),
                      SizedBox(height: 12),
                      Text('Nobility Rankings',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,),),
                      Text('Elite title holders',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),),
                    ],
                  ),
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.coinGold,
              labelColor: AppColors.coinGold,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700),
              onTap: (_) => HapticFeedback.selectionClick(),
              tabs: const [Tab(text: '🏆 All Nobles'), Tab(text: '🏅 By Tier')],
            ),
          ),

          // Top 3 podium
          SliverToBoxAdapter(child: _buildPodium()),

          // List
          SliverToBoxAdapter(
            child: SizedBox(
              height: 500,
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _buildAllList(),
                  _buildTierList(),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildPodium() {
    final top3 = _holders.take(3).toList();
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _PodiumItem(holder: top3[1], rank: 2, height: 100),
          const SizedBox(width: 8),
          _PodiumItem(holder: top3[0], rank: 1, height: 130),
          const SizedBox(width: 8),
          _PodiumItem(holder: top3[2], rank: 3, height: 80),
        ],
      ),
    );
  }

  Widget _buildAllList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _holders.length,
      itemBuilder: (_, i) {
        final h = _holders[i];
        final user = h['user'] as UserModel;
        final tier = h['tier'] as Map<String, dynamic>;
        final rank = i + 1;
        final rankColors = [
          AppColors.rankGold,
          AppColors.rankSilver,
          AppColors.rankBronze,
        ];
        final rankColor = rank <= 3 ? rankColors[rank - 1] : AppColors.grey;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              Get.toNamed(AppRoutes.userProfile, arguments: user.uid);
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: rank <= 3
                    ? rankColor.withValues(alpha: 0.08)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: rank <= 3
                      ? rankColor.withValues(alpha: 0.3)
                      : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  // Rank
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: rankColor.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: rankColor, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        '$rank',
                        style: TextStyle(
                          color: rankColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Avatar
                  ClipOval(
                    child: Image.network(
                      user.avatar,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 40,
                        height: 40,
                        color: AppColors.surface,
                        child: const Icon(
                          Icons.person_rounded,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              user.displayName,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: (tier['color'] as Color)
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: (tier['color'] as Color)
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    tier['emoji'] as String,
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    tier['name'] as String,
                                    style: TextStyle(
                                      color: tier['color'] as Color,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Lv.${user.level}',
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Coins
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.monetization_on,
                            color: AppColors.coinGold,
                            size: 12,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            _fmt(h['coins'] as int),
                            style: const TextStyle(
                              color: AppColors.coinGold,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'coins spent',
                        style: TextStyle(color: AppColors.grey, fontSize: 9),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTierList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _tiers.length,
      itemBuilder: (_, i) {
        final tier = _tiers[i];
        final holders = _holders
            .where((h) => (h['tier'] as Map)['name'] == tier['name'])
            .toList();
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: (tier['color'] as Color).withValues(alpha: 0.3),),
          ),
          child: Column(
            children: [
              // Tier header
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      (tier['color'] as Color).withValues(alpha: 0.3),
                      (tier['color'] as Color).withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(14)),
                ),
                child: Row(
                  children: [
                    Text(tier['emoji'] as String,
                        style: const TextStyle(fontSize: 24),),
                    const SizedBox(width: 10),
                    Text(tier['name'] as String,
                        style: TextStyle(
                            color: tier['color'] as Color,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,),),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4,),
                      decoration: BoxDecoration(
                        color: (tier['color'] as Color).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('${holders.length} holders',
                          style: TextStyle(
                              color: tier['color'] as Color,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,),),
                    ),
                  ],
                ),
              ),
              // Holders
              if (holders.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No holders yet',
                      style: TextStyle(color: AppColors.grey),),
                )
              else
                ...holders.take(3).map((h) {
                  final user = h['user'] as UserModel;
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Get.toNamed(AppRoutes.userProfile, arguments: user.uid);
                      },
                      child: ListTile(
                        leading: ClipOval(
                          child: Image.network(user.avatar,
                              width: 36,
                              height: 36,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                  width: 36,
                                  height: 36,
                                  color: AppColors.card,
                                  child: const Icon(Icons.person_rounded,
                                      color: AppColors.grey,),),),
                        ),
                        title: Text(user.displayName,
                            style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,),),
                        subtitle: Text('Lv.${user.level}',
                            style: const TextStyle(
                                color: AppColors.grey, fontSize: 11,),),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.monetization_on,
                                color: AppColors.coinGold, size: 13,),
                            const SizedBox(width: 3),
                            Text(_fmt(h['coins'] as int),
                                style: const TextStyle(
                                    color: AppColors.coinGold,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,),),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _PodiumItem extends StatelessWidget {
  final Map<String, dynamic> holder;
  final int rank;
  final double height;

  const _PodiumItem(
      {required this.holder, required this.rank, required this.height,});

  Color get _color => rank == 1
      ? AppColors.rankGold
      : rank == 2
          ? AppColors.rankSilver
          : AppColors.rankBronze;

  @override
  Widget build(BuildContext context) {
    final user = holder['user'] as UserModel;
    final tier = holder['tier'] as Map<String, dynamic>;
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        Get.toNamed(AppRoutes.userProfile, arguments: user.uid);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tier['emoji'] as String, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: rank == 1 ? 64 : 52,
                height: rank == 1 ? 64 : 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _color, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: _color.withValues(alpha: 0.4),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.network(
                    user.avatar,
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
              Positioned(
                top: -8,
                right: -8,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: _color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      '$rank',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            user.displayName.split(' ').first,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Container(
            width: 80,
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_color, _color.withValues(alpha: 0.5)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Center(
              child: Icon(
                rank == 1 ? Icons.workspace_premium : Icons.military_tech,
                color: Colors.white,
                size: rank == 1 ? 32 : 24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

