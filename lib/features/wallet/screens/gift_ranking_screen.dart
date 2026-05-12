import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/features/wallet/controllers/wallet_controller.dart';

// --- Gift Ranking Screen ------------------------------------------------------
class GiftRankingScreen extends StatefulWidget {
  const GiftRankingScreen({super.key});
  @override
  State<GiftRankingScreen> createState() => _GiftRankingScreenState();
}

class _GiftRankingScreenState extends State<GiftRankingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _period = 'today';

  static const _periods = [
    {'id': 'today', 'label': 'Today'},
    {'id': 'week', 'label': 'This Week'},
    {'id': 'month', 'label': 'This Month'},
    {'id': 'all', 'label': 'All Time'},
  ];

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
    final controller = Get.find<WalletController>();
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
              icon: const Icon(
                Icons.arrow_back_ios_rounded,
                color: AppColors.white,
              ),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _GiftRankHeader(
                period: _period,
                periods: _periods,
                onPeriodChange: (p) => setState(() => _period = p),
              ),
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
                Tab(text: '🎁 Top Gifters'),
                Tab(text: '🏆 Top Receivers'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            FutureBuilder<List<Map<String, dynamic>>>(
              future: controller.fetchTopGifters(_period),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final entries = snapshot.data ?? [];
                return _RankList(
                  entries: entries.map((e) => _mapToEntry(e)).toList(),
                  type: 'gifter',
                );
              },
            ),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: controller.fetchTopReceivers(_period),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final entries = snapshot.data ?? [];
                return _RankList(
                  entries: entries.map((e) => _mapToEntry(e)).toList(),
                  type: 'receiver',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  _GiftRankEntry _mapToEntry(Map<String, dynamic> e) {
    final user = e['user'];
    UserModel userModel;
    if (user is UserModel) {
      userModel = user;
    } else {
      userModel = UserModel.fromMap(user as Map<String, dynamic>);
    }

    return _GiftRankEntry(
      user: userModel,
      totalCoins: e['totalCoins'] as int? ?? 0,
      giftCount: e['giftCount'] as int? ?? 0,
      topGift: e['topGift'] as String? ?? '',
      topGiftEmoji: e['topGiftEmoji'] as String? ?? '',
    );
  }
}

class _GiftRankHeader extends StatelessWidget {
  final String period;
  final List<Map<String, String>> periods;
  final Function(String) onPeriodChange;
  const _GiftRankHeader({
    required this.period,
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
        20,
        MediaQuery.of(context).padding.top + 56,
        20,
        16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('🎁', style: TextStyle(fontSize: 28)),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gift Rankings',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  Text(
                    'Top gifters and receivers on SashLive',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: periods.map((p) {
              final sel = period == p['id'];
              return GestureDetector(
                onTap: () => onPeriodChange(p['id']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: sel
                        ? AppColors.primary
                        : Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    p['label']!,
                    style: TextStyle(
                      color: sel ? Colors.white : Colors.white60,
                      fontSize: 12,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _RankList extends StatelessWidget {
  final List<_GiftRankEntry> entries;
  final String type;
  const _RankList({required this.entries, required this.type});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final entry = entries[i];
        final rank = i + 1;
        return GestureDetector(
          onTap: () => Get.toNamed(
            AppRoutes.userProfile,
            arguments: {'userId': entry.user.uid},
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: rank <= 3
                  ? _rankColor(rank).withValues(alpha: 0.06)
                  : AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: rank <= 3
                    ? _rankColor(rank).withValues(alpha: 0.3)
                    : AppColors.border,
                width: rank <= 3 ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                // Rank
                SizedBox(
                  width: 40,
                  child: rank <= 3
                      ? Text(
                          ['🥇', '🥈', '🥉'][rank - 1],
                          style: const TextStyle(fontSize: 24),
                          textAlign: TextAlign.center,
                        )
                      : Text(
                          '#$rank',
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                ),
                const SizedBox(width: 8),
                // Avatar
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundImage: NetworkImage(entry.user.avatar),
                    ),
                    if (entry.user.isLive)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          decoration: const BoxDecoration(
                            color: AppColors.liveRed,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(22),
                            ),
                          ),
                          child: const Text(
                            'LIVE',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 7,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                  ],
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
                            entry.user.displayName,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (entry.user.isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified_rounded,
                              color: AppColors.primary,
                              size: 13,
                            ),
                          ],
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            entry.topGiftEmoji,
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Top: ${entry.topGift}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.card_giftcard_rounded,
                            color: AppColors.grey,
                            size: 11,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${_fmt(entry.giftCount)} gifts',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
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
                          _fmt(entry.totalCoins),
                          style: const TextStyle(
                            color: AppColors.coinGold,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                    Text(
                      type == 'gifter' ? 'sent' : 'received',
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _rankColor(int rank) {
    switch (rank) {
      case 1:
        return AppColors.rankGold;
      case 2:
        return AppColors.rankSilver;
      default:
        return AppColors.rankBronze;
    }
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _GiftRankEntry {
  final UserModel user;
  final int totalCoins;
  final int giftCount;
  final String topGift;
  final String topGiftEmoji;
  const _GiftRankEntry({
    required this.user,
    required this.totalCoins,
    required this.giftCount,
    required this.topGift,
    required this.topGiftEmoji,
  });
}
