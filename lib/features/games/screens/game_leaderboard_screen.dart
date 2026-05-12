import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/services/game_multiplayer_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';

class GameLeaderboardScreen extends StatefulWidget {
  const GameLeaderboardScreen({super.key});
  @override
  State<GameLeaderboardScreen> createState() => _GameLeaderboardScreenState();
}

class _GameLeaderboardScreenState extends State<GameLeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _period = 0; // 0=today, 1=week, 2=month, 3=all

  static const _periods = ['Today', 'Week', 'Month', 'All Time'];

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
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.background,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 40),
                      Text('🏆', style: TextStyle(fontSize: 40)),
                      SizedBox(height: 6),
                      Text(
                        'Game Leaderboard',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Top players this period',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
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
              tabs: const [
                Tab(text: '🏆 Top Winners'),
                Tab(text: '💰 Big Earners'),
              ],
            ),
          ),

          // Period selector
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: List.generate(_periods.length, (i) {
                  final selected = _period == i;
                  return GestureDetector(
                    onTap: () => setState(() => _period = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        gradient: selected ? AppColors.pkGradient : null,
                        color: selected ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              selected ? Colors.transparent : AppColors.border,
                        ),
                      ),
                      child: Text(
                        _periods[i],
                        style: TextStyle(
                          color: selected ? Colors.white : AppColors.grey,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w400,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          // Top 3 podium
          SliverToBoxAdapter(child: _Podium()),

          // List
          SliverToBoxAdapter(
            child: SizedBox(
              height: 400,
              child: TabBarView(
                controller: _tabCtrl,
                children: const [
                  _LeaderList(type: 'winners'),
                  _LeaderList(type: 'earners'),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final users = MockData.users.take(3).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 2nd place
          _PodiumItem(user: users[1], rank: 2, height: 100, coins: 28000),
          const SizedBox(width: 8),
          // 1st place
          _PodiumItem(user: users[0], rank: 1, height: 130, coins: 45000),
          const SizedBox(width: 8),
          // 3rd place
          _PodiumItem(user: users[2], rank: 3, height: 80, coins: 15000),
        ],
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final dynamic user;
  final int rank;
  final double height;
  final int coins;

  const _PodiumItem({
    required this.user,
    required this.rank,
    required this.height,
    required this.coins,
  });

  Color get _color => rank == 1
      ? AppColors.rankGold
      : rank == 2
          ? AppColors.rankSilver
          : AppColors.rankBronze;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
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
                      color: _color.withValues(alpha: 0.4), blurRadius: 8),
                ],
              ),
              child: ClipOval(
                child: Image.network(
                  user.avatar as String,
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
          (user.displayName as String).split(' ').first,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.monetization_on,
              color: AppColors.coinGold,
              size: 10,
            ),
            const SizedBox(width: 2),
            Text(
              _fmt(coins),
              style: const TextStyle(
                color: AppColors.coinGold,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Center(
            child: Icon(
              rank == 1 ? Icons.emoji_events : Icons.military_tech,
              color: Colors.white,
              size: rank == 1 ? 32 : 24,
            ),
          ),
        ),
      ],
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _LeaderList extends StatelessWidget {
  final String type;
  const _LeaderList({required this.type});

  @override
  Widget build(BuildContext context) {
    final service = Get.find<GameMultiplayerService>();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: type == 'winners'
          ? service.globalLeaderboardStream
          : service.activeRoomsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final docs = snapshot.data ?? [];

        if (docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.leaderboard_rounded,
                  size: 48,
                  color: AppColors.grey,
                ),
                SizedBox(height: 12),
                Text(
                  'No data yet',
                  style: TextStyle(color: AppColors.grey, fontSize: 14),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final data = docs[i];
            final rank = i + 1;
            final userId = (data['userId'] as String?) ?? '';
            final gameName = (data['gameName'] as String?) ?? 'Unknown Game';
            final wins = (data['wins'] as int?) ?? 0;

            final rankColors = [
              AppColors.rankGold,
              AppColors.rankSilver,
              AppColors.rankBronze,
            ];
            final rankColor = rank <= 3 ? rankColors[rank - 1] : AppColors.grey;

            return Container(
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
                  // User avatar (placeholder - fetch from users collection)
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.surface,
                    child: Icon(Icons.person_rounded, color: AppColors.grey),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Player $userId',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          gameName,
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.emoji_events,
                            color: AppColors.coinGold,
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '$wins wins',
                            style: const TextStyle(
                              color: AppColors.coinGold,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        type == 'winners' ? 'wins' : 'earnings',
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
