import 'package:flutter/material.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Weekly Star Contest  SashLive-style weekly gifter leaderboard with rewards
class WeeklyStarScreen extends StatefulWidget {
  const WeeklyStarScreen({super.key});
  @override
  State<WeeklyStarScreen> createState() => _WeeklyStarScreenState();
}

class _WeeklyStarScreenState extends State<WeeklyStarScreen>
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.background,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.1,
                        child: Image.asset(
                          'assets/images/banner_1.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox(),
                        ),
                      ),
                    ),
                    const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('⭐', style: TextStyle(fontSize: 48)),
                          SizedBox(height: 8),
                          Text(
                            'Weekly Star Contest',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Top gifters win exclusive rewards!',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Timer
          SliverToBoxAdapter(child: _buildTimer()),
          // Rewards
          SliverToBoxAdapter(child: _buildRewards()),
          // Tabs
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabDelegate(tabController: _tabCtrl),
          ),
          // Content
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildLeaderboard(),
                _buildRules(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimer() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contest Ends In',
                style: TextStyle(
                  color: AppColors.grey,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  _TimeBox(value: '02', label: 'Days'),
                  SizedBox(width: 6),
                  Text(':', style: TextStyle(color: AppColors.white)),
                  SizedBox(width: 6),
                  _TimeBox(value: '14', label: 'Hrs'),
                  SizedBox(width: 6),
                  Text(':', style: TextStyle(color: AppColors.white)),
                  SizedBox(width: 6),
                  _TimeBox(value: '32', label: 'Min'),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Join Now',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Text(
            '🏆 Top 10 Rewards',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: const [
              _RewardCard(
                rank: '1st',
                emoji: '🥇',
                reward: '10,000 Coins',
                color: AppColors.rankGold,
              ),
              _RewardCard(
                rank: '2nd',
                emoji: '🥈',
                reward: '5,000 Coins',
                color: AppColors.rankSilver,
              ),
              _RewardCard(
                rank: '3rd',
                emoji: '🥉',
                reward: '3,000 Coins',
                color: AppColors.rankBronze,
              ),
              _RewardCard(
                rank: '4-10',
                emoji: '🏅',
                reward: '1,000 Coins',
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboard() {
    final users = MockData.users.take(20).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (_, i) {
        final user = users[i];
        final rank = i + 1;
        return _LeaderboardItem(user: user, rank: rank);
      },
    );
  }

  Widget _buildRules() {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📋 Contest Rules',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 16),
          _RuleItem(
            number: '1',
            text: 'Contest runs from Monday 00:00 to Sunday 23:59 (UTC)',
          ),
          _RuleItem(
            number: '2',
            text:
                'Rankings based on total coins spent on gifts during the week',
          ),
          _RuleItem(
            number: '3',
            text: 'Rewards distributed within 24 hours after contest ends',
          ),
          _RuleItem(
            number: '4',
            text: 'Top 10 gifters receive exclusive rewards and badges',
          ),
          _RuleItem(
            number: '5',
            text: 'All gifts sent in live rooms and chat count towards ranking',
          ),
          _RuleItem(
            number: '6',
            text: 'Minimum 1,000 coins spent to qualify for rewards',
          ),
          _RuleItem(
            number: '7',
            text:
                'Suspicious activity or cheating will result in disqualification',
          ),
          SizedBox(height: 20),
          Text(
            '💡 Tips',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 12),
          Text(
            ' Send gifts to your favorite hosts to climb the leaderboard\n'
            ' Bigger gifts give more points\n'
            ' Check your ranking anytime in the Leaderboard tab\n'
            ' VIP members get 10% bonus points on all gifts',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabDelegate extends SliverPersistentHeaderDelegate {
  final TabController tabController;
  const _TabDelegate({required this.tabController});

  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: AppColors.background,
      child: TabBar(
        controller: tabController,
        indicatorColor: AppColors.primary,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.grey,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
        tabs: const [
          Tab(text: '🏆 Leaderboard'),
          Tab(text: '📋 Rules'),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_TabDelegate old) => false;
}

class _TimeBox extends StatelessWidget {
  final String value, label;
  const _TimeBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: AppColors.grey, fontSize: 9)),
      ],
    );
  }
}

class _RewardCard extends StatelessWidget {
  final String rank, emoji, reward;
  final Color color;
  const _RewardCard({
    required this.rank,
    required this.emoji,
    required this.reward,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            rank,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            reward,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _LeaderboardItem extends StatelessWidget {
  final UserModel user;
  final int rank;
  const _LeaderboardItem({required this.user, required this.rank});

  @override
  Widget build(BuildContext context) {
    final giftsSent = user.totalGiftsSent * 10;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Rank
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: rank <= 3
                  ? (rank == 1
                      ? AppColors.rankGold
                      : rank == 2
                          ? AppColors.rankSilver
                          : AppColors.rankBronze)
                  : AppColors.card,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(
                  color: rank <= 3 ? Colors.black : AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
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
                color: AppColors.card,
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
                Text(
                  user.displayName,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Lv.${user.level}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 11),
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
                    Icons.monetization_on_rounded,
                    color: AppColors.coinGold,
                    size: 14,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _fmt(giftsSent),
                    style: const TextStyle(
                      color: AppColors.coinGold,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const Text(
                'Gifts Sent',
                style: TextStyle(color: AppColors.grey, fontSize: 9),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _RuleItem extends StatelessWidget {
  final String number, text;
  const _RuleItem({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
