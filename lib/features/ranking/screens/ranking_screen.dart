import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/constants/app_strings.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

String _fmt(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return n.toString();
}

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _periodIndex = 1;

  static const _periods = ['Today', 'This Week', 'This Month', 'All Time'];
  static const _tabLabels = [
    '🎙️ Hosts',
    '🎁 Gifters',
    '👨‍👩‍👧 Families',
    '⭐ Rising'
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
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
            pinned: true,
            backgroundColor: AppColors.background,
            elevation: 0,
            title: ShaderMask(
              shaderCallback: (b) => AppColors.goldGradient.createShader(b),
              child: const Text(
                '🏆 Rankings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.white,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.tournament),
                child: Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.emoji_events_rounded,
                          color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text('Tournaments',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Poppins')),
                    ],
                  ),
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                color: AppColors.surface,
                child: TabBar(
                  controller: _tabCtrl,
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 3,
                  indicatorSize: TabBarIndicatorSize.label,
                  labelColor: AppColors.white,
                  unselectedLabelColor: AppColors.grey,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      fontFamily: 'Poppins'),
                  unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                      fontFamily: 'Poppins'),
                  tabs: _tabLabels.map((l) => Tab(text: l)).toList(),
                ),
              ),
            ),
          ),
        ],
        body: Column(
          children: [
            _PeriodSelector(
              selected: _periodIndex,
              periods: _periods,
              onSelect: (i) => setState(() => _periodIndex = i),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _RankTab(type: 'hosts', period: _periods[_periodIndex]),
                  _RankTab(type: 'gifters', period: _periods[_periodIndex]),
                  _RankTab(type: 'families', period: _periods[_periodIndex]),
                  _RankTab(type: 'rising', period: _periods[_periodIndex]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  final int selected;
  final List<String> periods;
  final ValueChanged<int> onSelect;
  const _PeriodSelector(
      {required this.selected, required this.periods, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: periods.length,
        itemBuilder: (_, i) {
          final sel = i == selected;
          return GestureDetector(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                gradient: sel ? AppColors.primaryGradient : null,
                color: sel ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: sel ? Colors.transparent : AppColors.border),
              ),
              child: Center(
                child: Text(
                  periods[i],
                  style: TextStyle(
                    color: sel ? AppColors.white : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RankTab extends StatelessWidget {
  final String type;
  final String period;
  const _RankTab({required this.type, required this.period});

  List<UserModel> get _users {
    final users = List<UserModel>.from(MockData.users);
    switch (type) {
      case 'gifters':
        users.sort((a, b) => b.totalGiftsSent.compareTo(a.totalGiftsSent));
        break;
      case 'rising':
        users.sort((a, b) => b.followers.compareTo(a.followers));
        break;
      default:
        users.sort(
            (a, b) => b.totalGiftsReceived.compareTo(a.totalGiftsReceived));
    }
    return users;
  }

  int _score(UserModel u) {
    switch (type) {
      case 'gifters':
        return u.totalGiftsSent;
      case 'rising':
        return u.followers;
      default:
        return u.totalGiftsReceived;
    }
  }

  String get _scoreLabel {
    switch (type) {
      case 'gifters':
        return '${AppStrings.sashCoinShort} sent';
      case 'rising':
        return 'followers';
      case 'families':
        return '${AppStrings.sashCoinShort}/wk';
      default:
        return 'diamonds';
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = _users;
    final myRank =
        users.indexWhere((u) => u.uid == MockData.currentUser.uid) + 1;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
            child: _Podium(users: users.take(3).toList(), type: type)),
        SliverToBoxAdapter(
          child: _MyRankCard(
            user: MockData.currentUser,
            rank: myRank,
            score: _score(MockData.currentUser),
            scoreLabel: _scoreLabel,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) {
                final rank = i + 4;
                final user = users[i % users.length];
                return _RankRow(
                  rank: rank,
                  user: user,
                  score: _score(user) + (rank * 500),
                  scoreLabel: _scoreLabel,
                  type: type,
                );
              },
              childCount: users.length + 3,
            ),
          ),
        ),
      ],
    );
  }
}

class _Podium extends StatelessWidget {
  final List<UserModel> users;
  final String type;
  const _Podium({required this.users, required this.type});

  int _score(UserModel u) {
    switch (type) {
      case 'gifters':
        return u.totalGiftsSent;
      case 'rising':
        return u.followers;
      default:
        return u.totalGiftsReceived;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return const SizedBox.shrink();
    return Container(
      height: 220,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0A2E), AppColors.background],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (users.length > 1)
            _PodiumSlot(
                user: users[1],
                rank: 2,
                height: 120,
                color: AppColors.rankSilver,
                score: _score(users[1])),
          const SizedBox(width: 8),
          _PodiumSlot(
              user: users[0],
              rank: 1,
              height: 160,
              color: AppColors.rankGold,
              score: _score(users[0])),
          const SizedBox(width: 8),
          if (users.length > 2)
            _PodiumSlot(
                user: users[2],
                rank: 3,
                height: 90,
                color: AppColors.rankBronze,
                score: _score(users[2])),
        ],
      ),
    );
  }
}

class _PodiumSlot extends StatelessWidget {
  final UserModel user;
  final int rank;
  final double height;
  final Color color;
  final int score;
  const _PodiumSlot(
      {required this.user,
      required this.rank,
      required this.height,
      required this.color,
      required this.score});

  @override
  Widget build(BuildContext context) {
    final rankEmoji = rank == 1
        ? '🥇'
        : rank == 2
            ? '🥈'
            : '🥉';
    return GestureDetector(
      onTap: () =>
          Get.toNamed(AppRoutes.userProfile, arguments: {'userId': user.uid}),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(rankEmoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Stack(
            alignment: Alignment.topCenter,
            children: [
              UserAvatar(url: user.avatar, size: rank == 1 ? 60 : 48),
              if (rank == 1)
                const Positioned(
                    top: -10,
                    child: Text('👑', style: TextStyle(fontSize: 18))),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: rank == 1 ? 80 : 70,
            child: Text(
              user.displayName.split(' ').first,
              style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.monetization_on_rounded,
                  color: AppColors.coinGold, size: 10),
              const SizedBox(width: 2),
              Text(_fmt(score),
                  style: const TextStyle(
                      color: AppColors.coinGold,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins')),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            width: rank == 1 ? 80 : 70,
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.4)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(8)),
              boxShadow: [
                BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2))
              ],
            ),
            child: Center(
              child: Text('#$rank',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: rank == 1 ? 22 : 18,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins')),
            ),
          ),
        ],
      ),
    );
  }
}

class _MyRankCard extends StatelessWidget {
  final UserModel user;
  final int rank;
  final int score;
  final String scoreLabel;
  const _MyRankCard(
      {required this.user,
      required this.rank,
      required this.score,
      required this.scoreLabel});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.15), blurRadius: 12)
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient, shape: BoxShape.circle),
            child: Center(
              child: Text('#$rank',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins')),
            ),
          ),
          const SizedBox(width: 12),
          UserAvatar(url: user.avatar, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(user.displayName,
                        style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            fontFamily: 'Poppins')),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('You',
                          style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Poppins')),
                    ),
                  ],
                ),
                const Text('Your current rank',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontFamily: 'Poppins')),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(Icons.monetization_on_rounded,
                      color: AppColors.coinGold, size: 14),
                  const SizedBox(width: 3),
                  Text(_fmt(score),
                      style: const TextStyle(
                          color: AppColors.coinGold,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          fontFamily: 'Poppins')),
                ],
              ),
              Text(scoreLabel,
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      fontFamily: 'Poppins')),
            ],
          ),
        ],
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  final int rank;
  final UserModel user;
  final int score;
  final String scoreLabel;
  final String type;
  const _RankRow(
      {required this.rank,
      required this.user,
      required this.score,
      required this.scoreLabel,
      required this.type});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          Get.toNamed(AppRoutes.userProfile, arguments: {'userId': user.uid}),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Text('#$rank',
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      fontFamily: 'Poppins'),
                  textAlign: TextAlign.center),
            ),
            const SizedBox(width: 10),
            UserAvatar(url: user.avatar, size: 44, isOnline: user.isOnline),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(user.displayName,
                            style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                fontFamily: 'Poppins'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      if (user.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.verified_rounded,
                            color: Color(0xFF1DA1F2), size: 14),
                      ],
                      if (user.vipLevel > 0) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                              gradient: AppColors.goldGradient,
                              borderRadius: BorderRadius.circular(4)),
                          child: Text('VIP${user.vipLevel}',
                              style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Poppins')),
                        ),
                      ],
                    ],
                  ),
                  Text('@${user.username}',
                      style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontFamily: 'Poppins')),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Icon(
                      type == 'rising'
                          ? Icons.people_rounded
                          : Icons.monetization_on_rounded,
                      color: AppColors.coinGold,
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    Text(_fmt(score),
                        style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            fontFamily: 'Poppins')),
                  ],
                ),
                Text(scoreLabel,
                    style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontFamily: 'Poppins')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
