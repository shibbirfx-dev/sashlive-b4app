import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Gift Streak / Combo Screen -----------------------------------------------
// Shows gift streak leaderboard and combo multipliers
class GiftStreakScreen extends StatefulWidget {
  const GiftStreakScreen({super.key});
  @override
  State<GiftStreakScreen> createState() => _GiftStreakScreenState();
}

class _GiftStreakScreenState extends State<GiftStreakScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  late AnimationController _pulseCtrl;

  // Mock streak data
  static final _streaks = [
    _StreakEntry(
        user: MockData.users[1],
        streakCount: 47,
        multiplier: 5.0,
        totalCoins: 235000,
        isActive: true,),
    _StreakEntry(
        user: MockData.users[3],
        streakCount: 32,
        multiplier: 4.0,
        totalCoins: 128000,
        isActive: true,),
    _StreakEntry(
        user: MockData.users[2],
        streakCount: 18,
        multiplier: 3.0,
        totalCoins: 54000,
        isActive: false,),
    _StreakEntry(
        user: MockData.users[4],
        streakCount: 12,
        multiplier: 2.5,
        totalCoins: 30000,
        isActive: false,),
    _StreakEntry(
        user: MockData.users[0],
        streakCount: 7,
        multiplier: 2.0,
        totalCoins: 14000,
        isActive: false,),
  ];

  static const _multiplierTiers = [
    _MultiplierTier(
        count: 3,
        multiplier: 1.5,
        label: '3 Combo',
        color: Color(0xFF4CAF50),
        emoji: '🌱',),
    _MultiplierTier(
        count: 5,
        multiplier: 2.0,
        label: '5 Combo',
        color: Color(0xFF2575FC),
        emoji: '💙',),
    _MultiplierTier(
        count: 10,
        multiplier: 2.5,
        label: '10 Combo',
        color: Color(0xFF9C27B0),
        emoji: '⭐',),
    _MultiplierTier(
        count: 20,
        multiplier: 3.0,
        label: '20 Combo',
        color: Color(0xFFFF8C42),
        emoji: '🔥',),
    _MultiplierTier(
        count: 30,
        multiplier: 4.0,
        label: '30 Combo',
        color: Color(0xFFFF4D8D),
        emoji: '💎',),
    _MultiplierTier(
        count: 50,
        multiplier: 5.0,
        label: '50 Combo',
        color: Color(0xFFFFD700),
        emoji: '👑',),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.background,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.white,),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _StreakHeader(pulseCtrl: _pulseCtrl),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              tabs: const [
                Tab(text: '🔥 Live Streaks'),
                Tab(text: '✨ Multipliers'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _LiveStreaksTab(streaks: _streaks),
            const _MultipliersTab(tiers: _multiplierTiers),
          ],
        ),
      ),
    );
  }
}

class _StreakHeader extends StatelessWidget {
  final AnimationController pulseCtrl;
  const _StreakHeader({required this.pulseCtrl});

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
          Row(children: [
            AnimatedBuilder(
              animation: pulseCtrl,
              builder: (_, child) => Transform.scale(
                scale: 1.0 + pulseCtrl.value * 0.15,
                child: child,
              ),
              child: const Text('🔥', style: TextStyle(fontSize: 36)),
            ),
            const SizedBox(width: 12),
            const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Gift Streak System',
                      style: TextStyle(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Poppins',),),
                  Text('Send consecutive gifts to multiply rewards!',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 12,),),
                ],),
          ],),
          const SizedBox(height: 14),
          Row(children: [
            _HeaderStat(
                'Active Streaks',
                '${_GiftStreakScreenState._streaks.where((s) => s.isActive).length}',
                AppColors.liveRed,),
            const SizedBox(width: 16),
            const _HeaderStat('Max Multiplier', '5.0x', AppColors.coinGold),
            const SizedBox(width: 16),
            const _HeaderStat('Top Streak', '47 gifts', AppColors.primary),
          ],),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _HeaderStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value,
            style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                fontFamily: 'Poppins',),),
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 10),),
      ],);
}

class _LiveStreaksTab extends StatelessWidget {
  final List<_StreakEntry> streaks;
  const _LiveStreaksTab({required this.streaks});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: streaks.length,
      itemBuilder: (_, i) => _StreakCard(entry: streaks[i], rank: i + 1),
    );
  }
}

class _StreakCard extends StatelessWidget {
  final _StreakEntry entry;
  final int rank;
  const _StreakCard({required this.entry, required this.rank});

  Color get _rankColor {
    switch (rank) {
      case 1:
        return AppColors.rankGold;
      case 2:
        return AppColors.rankSilver;
      case 3:
        return AppColors.rankBronze;
      default:
        return AppColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: entry.isActive
            ? AppColors.primary.withValues(alpha: 0.06)
            : AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: entry.isActive
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.border,
          width: entry.isActive ? 1.5 : 1,
        ),
      ),
      child: Row(children: [
        // Rank
        SizedBox(
          width: 36,
          child: Text(
            rank <= 3 ? ['🥇', '🥈', '🥉'][rank - 1] : '#$rank',
            style: TextStyle(
                fontSize: rank <= 3 ? 22 : 14,
                color: _rankColor,
                fontWeight: FontWeight.w700,),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(width: 10),
        // Avatar
        Stack(children: [
          CircleAvatar(
              radius: 22, backgroundImage: NetworkImage(entry.user.avatar),),
          if (entry.isActive)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                    color: AppColors.liveRed,
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: AppColors.background, width: 1.5),),
              ),
            ),
        ],),
        const SizedBox(width: 10),
        // Info
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(entry.user.displayName,
                style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,),),
            Row(children: [
              const Icon(Icons.local_fire_department_rounded,
                  color: AppColors.error, size: 12,),
              const SizedBox(width: 3),
              Text('${entry.streakCount} consecutive gifts',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11,),),
            ],),
          ],),
        ),
        // Multiplier + coins
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('${entry.multiplier}x',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,),),
          ),
          const SizedBox(height: 3),
          Row(children: [
            const Icon(Icons.monetization_on_rounded,
                color: AppColors.coinGold, size: 11,),
            const SizedBox(width: 2),
            Text(_fmt(entry.totalCoins),
                style: const TextStyle(
                    color: AppColors.coinGold,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,),),
          ],),
        ],),
      ],),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _MultipliersTab extends StatelessWidget {
  final List<_MultiplierTier> tiers;
  const _MultipliersTab({required this.tiers});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
          ),
          child: const Row(children: [
            Icon(Icons.info_rounded, color: AppColors.info, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Send gifts consecutively without stopping to build your streak. Higher streaks = bigger multipliers on your gift value!',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 12, height: 1.4,),
              ),
            ),
          ],),
        ),
        const SizedBox(height: 16),
        const Text('Multiplier Tiers',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,),),
        const SizedBox(height: 10),
        ...tiers.map((tier) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: tier.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tier.color.withValues(alpha: 0.3)),
              ),
              child: Row(children: [
                Text(tier.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tier.label,
                            style: TextStyle(
                                color: tier.color,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,),),
                        Text('Send ${tier.count} gifts in a row',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 12,),),
                      ],),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: tier.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: tier.color.withValues(alpha: 0.4)),
                  ),
                  child: Text('${tier.multiplier}x',
                      style: TextStyle(
                          color: tier.color,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Poppins',),),
                ),
              ],),
            ),),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('💡 Pro Tips',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,),),
                SizedBox(height: 8),
                Text(' Send gifts quickly to maintain your streak',
                    style: TextStyle(color: Colors.white70, fontSize: 12),),
                Text(' Streaks reset after 10 seconds of inactivity',
                    style: TextStyle(color: Colors.white70, fontSize: 12),),
                Text(' Multipliers apply to the coin value of each gift',
                    style: TextStyle(color: Colors.white70, fontSize: 12),),
                Text(' Top streakers appear on the leaderboard',
                    style: TextStyle(color: Colors.white70, fontSize: 12),),
              ],),
        ),
      ],
    );
  }
}

class _StreakEntry {
  final UserModel user;
  final int streakCount;
  final double multiplier;
  final int totalCoins;
  final bool isActive;
  const _StreakEntry(
      {required this.user,
      required this.streakCount,
      required this.multiplier,
      required this.totalCoins,
      required this.isActive,});
}

class _MultiplierTier {
  final int count;
  final double multiplier;
  final String label;
  final Color color;
  final String emoji;
  const _MultiplierTier(
      {required this.count,
      required this.multiplier,
      required this.label,
      required this.color,
      required this.emoji,});
}

