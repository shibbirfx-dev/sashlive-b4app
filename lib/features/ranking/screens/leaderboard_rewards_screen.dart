import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Leaderboard Rewards Screen -----------------------------------------------
class LeaderboardRewardsScreen extends StatefulWidget {
  const LeaderboardRewardsScreen({super.key});
  @override
  State<LeaderboardRewardsScreen> createState() =>
      _LeaderboardRewardsScreenState();
}

class _LeaderboardRewardsScreenState extends State<LeaderboardRewardsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedPeriod = 'weekly';

  static const _periods = [
    {'id': 'daily', 'label': 'Daily'},
    {'id': 'weekly', 'label': 'Weekly'},
    {'id': 'monthly', 'label': 'Monthly'},
  ];

  static const _hostRewards = [
    _Reward(
        rank: 1,
        prize: '500,000 Coins + Emperor Title + Exclusive Frame',
        color: Color(0xFFFFD700),
        emoji: '🥇',),
    _Reward(
        rank: 2,
        prize: '200,000 Coins + King Title + Special Badge',
        color: Color(0xFFC0C0C0),
        emoji: '🥈',),
    _Reward(
        rank: 3,
        prize: '100,000 Coins + Duke Title + Entry Animation',
        color: Color(0xFFCD7F32),
        emoji: '🥉',),
    _Reward(
        rank: 4,
        prize: '50,000 Coins + Marquis Badge',
        color: Color(0xFF9C27B0),
        emoji: '4️⃣',),
    _Reward(
        rank: 5,
        prize: '30,000 Coins + Earl Badge',
        color: Color(0xFF2575FC),
        emoji: '5️⃣',),
    _Reward(
        rank: 6,
        prize: '20,000 Coins + Viscount Badge',
        color: Color(0xFF11998E),
        emoji: '6️⃣',),
    _Reward(
        rank: 7,
        prize: '15,000 Coins + Baron Badge',
        color: Color(0xFF4CAF50),
        emoji: '7️⃣',),
    _Reward(
        rank: 8, prize: '10,000 Coins', color: Color(0xFF888888), emoji: '8️⃣',),
    _Reward(
        rank: 9, prize: '8,000 Coins', color: Color(0xFF888888), emoji: '9️⃣',),
    _Reward(
        rank: 10, prize: '5,000 Coins', color: Color(0xFF888888), emoji: '🔟',),
  ];

  static const _gifterRewards = [
    _Reward(
        rank: 1,
        prize: '300,000 Coins + Top Gifter Crown + Exclusive Frame',
        color: Color(0xFFFFD700),
        emoji: '🥇',),
    _Reward(
        rank: 2,
        prize: '150,000 Coins + Silver Gifter Badge',
        color: Color(0xFFC0C0C0),
        emoji: '🥈',),
    _Reward(
        rank: 3,
        prize: '80,000 Coins + Bronze Gifter Badge',
        color: Color(0xFFCD7F32),
        emoji: '🥉',),
    _Reward(
        rank: 4,
        prize: '40,000 Coins + Gifter Badge',
        color: Color(0xFF9C27B0),
        emoji: '4️⃣',),
    _Reward(
        rank: 5,
        prize: '20,000 Coins + Special Sticker Pack',
        color: Color(0xFF2575FC),
        emoji: '5️⃣',),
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
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppColors.background,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.white,),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _RewardsHeader(
                selectedPeriod: _selectedPeriod,
                periods: _periods,
                onPeriodChange: (p) => setState(() => _selectedPeriod = p),
              ),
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
                Tab(text: '??? Hosts'),
                Tab(text: '?? Gifters'),
                Tab(text: '???????? Families'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _RewardsTab(
              rewards: _hostRewards,
              currentRank: 8,
              users: MockData.users,
            ),
            _RewardsTab(
              rewards: _gifterRewards,
              currentRank: 12,
              users: MockData.users,
            ),
            _FamilyRewardsTab(),
          ],
        ),
      ),
    );
  }
}

class _RewardsHeader extends StatelessWidget {
  final String selectedPeriod;
  final List<Map<String, String>> periods;
  final Function(String) onPeriodChange;

  const _RewardsHeader({
    required this.selectedPeriod,
    required this.periods,
    required this.onPeriodChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0533), Color(0xFF2D0B5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 56, 20, 16,),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Text('🏆', style: TextStyle(fontSize: 28)),
            SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Leaderboard Rewards',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',),),
              Text('Compete and win amazing prizes',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 12),),
            ],),
          ],),
          const SizedBox(height: 12),
          Row(
            children: periods.map((p) {
              final sel = selectedPeriod == p['id'];
              return GestureDetector(
                onTap: () => onPeriodChange(p['id']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: sel
                        ? AppColors.primary
                        : Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(p['label']!,
                      style: TextStyle(
                          color: sel ? Colors.white : Colors.white60,
                          fontSize: 12,
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w400,),),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _RewardsTab extends StatelessWidget {
  final List<_Reward> rewards;
  final int currentRank;
  final List<dynamic> users;

  const _RewardsTab({
    required this.rewards,
    required this.currentRank,
    required this.users,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        // My rank card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text('#$currentRank',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,),),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Current Rank',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 11,),),
                  Text('Keep streaming to climb higher!',
                      style: TextStyle(
                          color: AppColors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,),),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text('View Rank',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,),),
            ),
          ],),
        ),
        const SizedBox(height: 16),

        // Podium top 3
        _Podium(users: users.take(3).toList()),
        const SizedBox(height: 16),

        // Rewards list
        const Text('Prize Distribution',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,),),
        const SizedBox(height: 10),
        ...rewards.map((r) => _RewardRow(reward: r)),
      ],
    );
  }
}

class _Podium extends StatelessWidget {
  final List<dynamic> users;
  const _Podium({required this.users});

  @override
  Widget build(BuildContext context) {
    if (users.length < 3) return const SizedBox();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd place
          Expanded(child: _PodiumUser(user: users[1], rank: 2, height: 80)),
          // 1st place
          Expanded(child: _PodiumUser(user: users[0], rank: 1, height: 100)),
          // 3rd place
          Expanded(child: _PodiumUser(user: users[2], rank: 3, height: 60)),
        ],
      ),
    );
  }
}

class _PodiumUser extends StatelessWidget {
  final dynamic user;
  final int rank;
  final double height;
  const _PodiumUser(
      {required this.user, required this.rank, required this.height,});

  Color get _rankColor {
    switch (rank) {
      case 1:
        return AppColors.rankGold;
      case 2:
        return AppColors.rankSilver;
      default:
        return AppColors.rankBronze;
    }
  }

  String get _rankEmoji {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      default:
        return '🥉';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(_rankEmoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        CircleAvatar(
          radius: rank == 1 ? 28 : 22,
          backgroundImage: NetworkImage((user as UserModel).avatar),
        ),
        const SizedBox(height: 4),
        Text(
          (user as UserModel).displayName.split(' ').first,
          style: const TextStyle(
              color: AppColors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: _rankColor.withValues(alpha: 0.2),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border.all(color: _rankColor.withValues(alpha: 0.4)),
          ),
          child: Center(
            child: Text('#$rank',
                style: TextStyle(
                    color: _rankColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Poppins',),),
          ),
        ),
      ],
    );
  }
}

class _RewardRow extends StatelessWidget {
  final _Reward reward;
  const _RewardRow({required this.reward});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: reward.rank <= 3
            ? reward.color.withValues(alpha: 0.06)
            : AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: reward.rank <= 3
              ? reward.color.withValues(alpha: 0.3)
              : AppColors.border,
        ),
      ),
      child: Row(children: [
        SizedBox(
          width: 36,
          child: Text(reward.emoji,
              style: TextStyle(fontSize: reward.rank <= 3 ? 22 : 16),
              textAlign: TextAlign.center,),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rank #${reward.rank}',
                  style: TextStyle(
                      color: reward.rank <= 3 ? reward.color : AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,),),
              Text(reward.prize,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11,),),
            ],
          ),
        ),
      ],),
    );
  }
}

class _FamilyRewardsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        _Podium(users: MockData.families.take(3).toList()),
        const SizedBox(height: 16),
        const Text('Family Prize Distribution',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,),),
        const SizedBox(height: 10),
        ...[
          const _Reward(
              rank: 1,
              prize:
                  '1,000,000 Coins + Family Trophy + Emperor Title for all members',
              color: Color(0xFFFFD700),
              emoji: '🥇',),
          const _Reward(
              rank: 2,
              prize: '500,000 Coins + Silver Trophy + King Title',
              color: Color(0xFFC0C0C0),
              emoji: '🥈',),
          const _Reward(
              rank: 3,
              prize: '250,000 Coins + Bronze Trophy + Duke Title',
              color: Color(0xFFCD7F32),
              emoji: '🥉',),
          const _Reward(
              rank: 4,
              prize: '100,000 Coins + Family Badge',
              color: Color(0xFF9C27B0),
              emoji: '4️⃣',),
          const _Reward(
              rank: 5,
              prize: '50,000 Coins + Special Sticker Pack',
              color: Color(0xFF2575FC),
              emoji: '5️⃣',),
        ].map((r) => _RewardRow(reward: r)),
      ],
    );
  }
}

class _Reward {
  final int rank;
  final String prize;
  final Color color;
  final String emoji;
  const _Reward({
    required this.rank,
    required this.prize,
    required this.color,
    required this.emoji,
  });
}

