import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _isJoined = false;

  @override
  Widget build(BuildContext context) {
    final eventId = Get.arguments as String? ?? 'ev_001';

    // In a real app, we'd find the event by ID. For mock, we can generate based on ID
    final isWeekly = eventId.contains('weekly');
    final isPK = eventId.contains('pk');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: IconButton(
              icon:
                  const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: isWeekly
                      ? AppColors.goldGradient
                      : (isPK
                          ? AppColors.pkGradient
                          : AppColors.primaryGradient),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Text(isWeekly ? '⭐' : (isPK ? '⚔️' : '🎁'),
                        style: const TextStyle(fontSize: 72)),
                    const SizedBox(height: 12),
                    Text(
                      isWeekly
                          ? 'Weekly Star Battle'
                          : (isPK ? 'PK Tournament' : 'Gift Battle Royale'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Poppins'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & status
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                            isWeekly
                                ? 'Weekly Star Battle'
                                : (isPK
                                    ? 'PK Tournament'
                                    : 'Gift Battle Royale'),
                            style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Poppins')),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.3)),
                        ),
                        child: const Text('ACTIVE',
                            style: TextStyle(
                                color: AppColors.success,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Info cards
                  Row(
                    children: [
                      _InfoCard(
                          icon: Icons.emoji_events_rounded,
                          label: 'Prize Pool',
                          value: isPK ? '1M' : '500K'),
                      const SizedBox(width: 12),
                      const _InfoCard(
                          icon: Icons.timer_rounded,
                          label: 'Ends In',
                          value: '2d 14h'),
                      const SizedBox(width: 12),
                      const _InfoCard(
                          icon: Icons.people_rounded,
                          label: 'Joined',
                          value: '12.8K'),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Description
                  const Text('About This Event',
                      style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                          fontFamily: 'Poppins')),
                  const SizedBox(height: 12),
                  const Text(
                    'Join the most prestigious competition of the week! Streamers and viewers come together to determine who will be crowned the SashLive Weekly Star. '
                    'Points are earned through gift value, stream duration, and unique viewer count. '
                    'The top 10 finishers will receive exclusive rewards and featured positioning on the homepage.',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        height: 1.6),
                  ),
                  const SizedBox(height: 28),

                  // Prizes
                  const Text('🏆 Prize Rewards',
                      style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                          fontFamily: 'Poppins')),
                  const SizedBox(height: 16),
                  const _PrizeRow('🥇 1st Place', '50,000 Coins + Crown Frame',
                      AppColors.rankGold),
                  const _PrizeRow('🥈 2nd Place', '20,000 Coins + Star Badge',
                      AppColors.rankSilver),
                  const _PrizeRow('🥉 3rd Place', '10,000 Coins + Entry Effect',
                      AppColors.rankBronze),
                  _PrizeRow('🎖️ Top 10', '2,000 Coins each',
                      AppColors.primary.withValues(alpha: 0.8)),
                  const SizedBox(height: 28),

                  // Hosts
                  const Text('Featured Hosts',
                      style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                          fontFamily: 'Poppins')),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: MockData.users.length,
                      itemBuilder: (context, i) {
                        final u = MockData.users[i];
                        return Container(
                          margin: const EdgeInsets.only(right: 16),
                          child: Column(
                            children: [
                              UserAvatar(
                                  url: u.avatar, size: 64, isLive: u.isLive),
                              const SizedBox(height: 6),
                              Text(u.displayName.split(' ').first,
                                  style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Leaderboard preview
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Top Rankings',
                          style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                              fontFamily: 'Poppins')),
                      TextButton(
                        onPressed: () =>
                            Get.toNamed(AppRoutes.eventLeaderboard, arguments: {
                          'eventName': isWeekly ? 'Weekly Star' : 'PK Battle'
                        }),
                        child: const Text('View All',
                            style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...MockData.users.take(3).map((u) {
                    final rank = MockData.users.indexOf(u) + 1;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border)),
                      child: Row(
                        children: [
                          _RankBadge(rank: rank),
                          const SizedBox(width: 12),
                          UserAvatar(url: u.avatar, size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u.displayName,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14)),
                                Text('Lv.${u.level}',
                                    style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 11)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.monetization_on_rounded,
                                  color: AppColors.coinGold, size: 14),
                              const SizedBox(width: 4),
                              Text(_fmt(u.totalGiftsReceived),
                                  style: const TextStyle(
                                      color: AppColors.coinGold,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      fontFamily: 'Poppins')),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: GradientButton(
          text: _isJoined ? '✅ ALREADY JOINED' : '🔥 JOIN EVENT NOW',
          onPressed: () {
            setState(() => _isJoined = !_isJoined);
            if (_isJoined) {
              Get.snackbar('Success', 'You have successfully joined the event!',
                  backgroundColor: AppColors.success, colorText: Colors.white);
            }
          },
          gradient: _isJoined
              ? null
              : (isWeekly ? AppColors.goldGradient : AppColors.primaryGradient),
          color: _isJoined ? AppColors.surface : null,
        ),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _RankBadge extends StatelessWidget {
  final int rank;
  const _RankBadge({required this.rank});
  @override
  Widget build(BuildContext context) {
    Color color = AppColors.grey;
    if (rank == 1) color = AppColors.rankGold;
    if (rank == 2) color = AppColors.rankSilver;
    if (rank == 3) color = AppColors.rankBronze;

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.4))),
      child: Center(
          child: Text('$rank',
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w900))),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoCard(
      {required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border)),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(height: 8),
              Text(value,
                  style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      fontFamily: 'Poppins')),
              Text(label,
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}

class _PrizeRow extends StatelessWidget {
  final String rank, prize;
  final Color color;
  const _PrizeRow(this.rank, this.prize, this.color);
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2))),
        child: Row(
          children: [
            Text(rank, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 12),
            Expanded(
                child: Text(prize,
                    style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w700))),
          ],
        ),
      );
}
