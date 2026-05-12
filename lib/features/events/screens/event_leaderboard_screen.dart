import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/family_model.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

class EventLeaderboardScreen extends StatefulWidget {
  const EventLeaderboardScreen({super.key});
  @override
  State<EventLeaderboardScreen> createState() => _EventLeaderboardScreenState();
}

class _EventLeaderboardScreenState extends State<EventLeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final String _eventName =
      (Get.arguments as Map<String, dynamic>?)?['eventName'] as String? ?? 'Weekly Star Contest';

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
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.background,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _EventLeaderboardHeader(eventName: _eventName),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [
                Tab(text: '🎙️ Hosts'),
                Tab(text: '💎 Gifters'),
                Tab(text: '🛡️ Families'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _LeaderboardList(users: MockData.users, type: 'host'),
            _LeaderboardList(users: MockData.users, type: 'gifter'),
            _FamilyLeaderboardList(families: MockData.families),
          ],
        ),
      ),
    );
  }
}

class _EventLeaderboardHeader extends StatelessWidget {
  final String eventName;
  const _EventLeaderboardHeader({required this.eventName});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF6A11CB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 56, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🏆', style: TextStyle(fontSize: 36)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(eventName,
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
                    const Text('Live Rankings • Updates every minute',
                        style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Row(
            children: [
              _EventStat('Participants', '12.8K', AppColors.coinGold),
              SizedBox(width: 24),
              _EventStat('Prize Pool', '500K', AppColors.success),
              SizedBox(width: 24),
              _EventStat('Time Left', '2d 14h', AppColors.warning),
            ],
          ),
        ],
      ),
    );
  }
}

class _EventStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _EventStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.w600)),
    ],
  );
}

class _LeaderboardList extends StatelessWidget {
  final List<UserModel> users;
  final String type;
  const _LeaderboardList({required this.users, required this.type});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      physics: const BouncingScrollPhysics(),
      itemCount: users.length,
      itemBuilder: (_, i) {
        final user = users[i];
        final rank = i + 1;
        final score = type == 'host' ? user.totalGiftsReceived : user.totalGiftsSent;
        final isTop3 = rank <= 3;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isTop3 ? _rankColor(rank).withValues(alpha: 0.08) : AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isTop3 ? _rankColor(rank).withValues(alpha: 0.3) : AppColors.border, width: isTop3 ? 1.5 : 1),
          ),
          child: Row(
            children: [
              _RankIndicator(rank: rank),
              const SizedBox(width: 12),
              UserAvatar(url: user.avatar, size: 48, isLive: user.isLive),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(user.displayName, style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                        if (user.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.verified_rounded, color: AppColors.primary, size: 14),
                        ],
                      ],
                    ),
                    Text('Lv.${user.level} • ${user.country}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.monetization_on_rounded, color: AppColors.coinGold, size: 14),
                      const SizedBox(width: 4),
                      Text(_fmt(score), style: const TextStyle(color: AppColors.coinGold, fontSize: 15, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
                    ],
                  ),
                  if (isTop3)
                    Text(_prize(rank), style: const TextStyle(color: AppColors.success, fontSize: 10, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Color _rankColor(int rank) {
    if (rank == 1) return AppColors.rankGold;
    if (rank == 2) return AppColors.rankSilver;
    return AppColors.rankBronze;
  }

  String _prize(int rank) {
    if (rank == 1) return '+50K Coins';
    if (rank == 2) return '+20K Coins';
    return '+10K Coins';
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _RankIndicator extends StatelessWidget {
  final int rank;
  const _RankIndicator({required this.rank});
  @override
  Widget build(BuildContext context) {
    if (rank == 1) return const Text('🥇', style: TextStyle(fontSize: 24));
    if (rank == 2) return const Text('🥈', style: TextStyle(fontSize: 24));
    if (rank == 3) return const Text('🥉', style: TextStyle(fontSize: 24));
    return SizedBox(
      width: 24,
      child: Text('#$rank', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.grey, fontSize: 12, fontWeight: FontWeight.w800)),
    );
  }
}

class _FamilyLeaderboardList extends StatelessWidget {
  final List<FamilyModel> families;
  const _FamilyLeaderboardList({required this.families});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      physics: const BouncingScrollPhysics(),
      itemCount: families.length,
      itemBuilder: (_, i) {
        final family = families[i];
        final rank = i + 1;
        final isTop3 = rank <= 3;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isTop3 ? AppColors.coinGold.withValues(alpha: 0.08) : AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isTop3 ? AppColors.coinGold.withValues(alpha: 0.3) : AppColors.border, width: isTop3 ? 1.5 : 1),
          ),
          child: Row(
            children: [
              _RankIndicator(rank: rank),
              const SizedBox(width: 12),
              CircleAvatar(radius: 24, backgroundImage: NetworkImage(family.logoUrl ?? ''), backgroundColor: AppColors.surface),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(family.name, style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                    Text('${family.memberCount} members • Lv.${family.level}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.monetization_on_rounded, color: AppColors.coinGold, size: 14),
                  const SizedBox(width: 4),
                  Text(_fmt(family.weeklyCoins), style: const TextStyle(color: AppColors.coinGold, fontSize: 15, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
                ],
              ),
            ],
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
