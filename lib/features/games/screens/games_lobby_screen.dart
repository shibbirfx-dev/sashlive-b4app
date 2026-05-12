import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

// ── Data models ──────────────────────────────────────────────────────────────

class _DailyGame {
  final String emoji;
  final String name;
  final String desc;
  final List<Color> colors;
  final String route;
  final bool isFree;

  const _DailyGame({
    required this.emoji,
    required this.name,
    required this.desc,
    required this.colors,
    required this.route,
    this.isFree = false,
  });
}

class _GameCard {
  final String emoji;
  final String name;
  final String badge; // 'HOT', 'NEW', or ''
  final int players;
  final int minBet;
  final String winLabel;
  final List<Color> gradient;
  final String route;

  const _GameCard({
    required this.emoji,
    required this.name,
    required this.badge,
    required this.players,
    required this.minBet,
    required this.winLabel,
    required this.gradient,
    required this.route,
  });
}

// ── Static data ──────────────────────────────────────────────────────────────

const List<_DailyGame> _dailyGames = [
  _DailyGame(
    emoji: '🎡',
    name: 'Daily Spin',
    desc: 'Free daily spin!',
    colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
    route: AppRoutes.dailySpin,
    isFree: true,
  ),
  _DailyGame(
    emoji: '🎰',
    name: 'Lucky Draw',
    desc: 'Win big prizes',
    colors: [Color(0xFFFF4D8D), Color(0xFFFF8C42)],
    route: AppRoutes.luckyDraw,
  ),
  _DailyGame(
    emoji: '🃏',
    name: 'Lucky Flip',
    desc: 'Flip your luck',
    colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
    route: AppRoutes.luckyFlip,
  ),
  _DailyGame(
    emoji: '🎒',
    name: 'Lucky Bag',
    desc: 'Mystery rewards',
    colors: [Color(0xFFF7971E), Color(0xFFFFD200)],
    route: AppRoutes.luckyBag,
  ),
];

const List<_GameCard> _millionaireGames = [
  _GameCard(
    emoji: '🌿',
    name: 'Jungle Hunt',
    badge: 'HOT',
    players: 12840,
    minBet: 50,
    winLabel: '500XM',
    gradient: [Color(0xFF11998E), Color(0xFF38EF7D)],
    route: AppRoutes.jungleHunt,
  ),
  _GameCard(
    emoji: '🌊',
    name: 'Ocean Hunt',
    badge: 'HOT',
    players: 9320,
    minBet: 50,
    winLabel: '500XM',
    gradient: [Color(0xFF2575FC), Color(0xFF6A11CB)],
    route: AppRoutes.oceanHunt,
  ),
  _GameCard(
    emoji: '🎣',
    name: 'Fishing Era',
    badge: 'NEW',
    players: 5670,
    minBet: 10,
    winLabel: '200XM',
    gradient: [Color(0xFF0099F7), Color(0xFFF11712)],
    route: AppRoutes.fishingEra,
  ),
  _GameCard(
    emoji: '🌸',
    name: 'Golden Flower',
    badge: 'HOT',
    players: 18200,
    minBet: 100,
    winLabel: '1000XM',
    gradient: [Color(0xFFFFD700), Color(0xFFFFA500)],
    route: AppRoutes.goldenFlower,
  ),
  _GameCard(
    emoji: '🍎',
    name: 'Fruit Manor',
    badge: '',
    players: 7450,
    minBet: 10,
    winLabel: '100XM',
    gradient: [Color(0xFFFF4D8D), Color(0xFFFF8C42)],
    route: AppRoutes.fruitManor,
  ),
  _GameCard(
    emoji: '🔢',
    name: 'Lucky Number',
    badge: 'NEW',
    players: 3210,
    minBet: 10,
    winLabel: '100XM',
    gradient: [Color(0xFF9C27B0), Color(0xFFE91E63)],
    route: AppRoutes.luckyNumber,
  ),
  _GameCard(
    emoji: '♠️',
    name: 'Poker King',
    badge: 'HOT',
    players: 22100,
    minBet: 100,
    winLabel: '2000XM',
    gradient: [Color(0xFF1A1A2E), Color(0xFF16213E)],
    route: AppRoutes.pokerKing,
  ),
  _GameCard(
    emoji: '🎡',
    name: 'Lucky Wheel',
    badge: '',
    players: 8900,
    minBet: 10,
    winLabel: 'JACKPOT',
    gradient: [Color(0xFF6A11CB), Color(0xFF2575FC)],
    route: AppRoutes.luckyWheel,
  ),
];

const List<_GameCard> _chillGames = [
  _GameCard(
    emoji: '🀄',
    name: 'Tongits',
    badge: 'HOT',
    players: 31200,
    minBet: 10,
    winLabel: '500XM',
    gradient: [Color(0xFFFF4D8D), Color(0xFFFF8C42)],
    route: AppRoutes.tongits,
  ),
  _GameCard(
    emoji: '🗺️',
    name: 'Treasure Adventure',
    badge: 'NEW',
    players: 4500,
    minBet: 10,
    winLabel: '300XM',
    gradient: [Color(0xFFF7971E), Color(0xFFFFD200)],
    route: AppRoutes.treasureAdventure,
  ),
  _GameCard(
    emoji: '💰',
    name: 'Lucky Riches',
    badge: '',
    players: 6700,
    minBet: 10,
    winLabel: '200XM',
    gradient: [Color(0xFFFFD700), Color(0xFFFFA500)],
    route: AppRoutes.luckyRiches,
  ),
  _GameCard(
    emoji: '🃏',
    name: 'Blackjack',
    badge: 'HOT',
    players: 14300,
    minBet: 50,
    winLabel: '1000XM',
    gradient: [Color(0xFF1A1A2E), Color(0xFF16213E)],
    route: AppRoutes.blackjack,
  ),
  _GameCard(
    emoji: '🎱',
    name: 'Bingo',
    badge: '',
    players: 9800,
    minBet: 10,
    winLabel: '200XM',
    gradient: [Color(0xFF11998E), Color(0xFF38EF7D)],
    route: AppRoutes.bingo,
  ),
  _GameCard(
    emoji: '🎲',
    name: 'Ludo',
    badge: '',
    players: 7200,
    minBet: 10,
    winLabel: '100XM',
    gradient: [Color(0xFF2575FC), Color(0xFF6A11CB)],
    route: AppRoutes.ludo,
  ),
  _GameCard(
    emoji: '🎴',
    name: 'Uno',
    badge: 'NEW',
    players: 5400,
    minBet: 10,
    winLabel: '100XM',
    gradient: [Color(0xFFFF0844), Color(0xFFFFB199)],
    route: AppRoutes.uno,
  ),
  _GameCard(
    emoji: '🁣',
    name: 'Domino',
    badge: '',
    players: 4100,
    minBet: 10,
    winLabel: '100XM',
    gradient: [Color(0xFF9C27B0), Color(0xFFE91E63)],
    route: AppRoutes.domino,
  ),
  _GameCard(
    emoji: '🐾',
    name: 'Paw Match',
    badge: 'NEW',
    players: 2800,
    minBet: 10,
    winLabel: '50XM',
    gradient: [Color(0xFFFF8C42), Color(0xFFFF4D8D)],
    route: AppRoutes.pawMatch,
  ),
  _GameCard(
    emoji: '🃏',
    name: 'Teen Patti',
    badge: 'HOT',
    players: 19600,
    minBet: 50,
    winLabel: '1000XM',
    gradient: [Color(0xFF11998E), Color(0xFF38EF7D)],
    route: AppRoutes.teenPatti,
  ),
];

// ── Screen ───────────────────────────────────────────────────────────────────

class GamesLobbyScreen extends StatelessWidget {
  const GamesLobbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GamesController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildAppBar(context),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _BalanceCard(controller: controller),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: _SectionHeader(
                  emoji: '⚡',
                  title: 'Daily Games',
                  subtitle: 'Refreshes every day',
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 130,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _dailyGames.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => _DailyGameCard(game: _dailyGames[i]),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 28, 16, 12),
                child: _SectionHeader(
                  emoji: '💰',
                  title: 'Become a Millionaire',
                  subtitle: 'High stakes, big wins',
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _BigGameCard(game: _millionaireGames[i]),
                  childCount: _millionaireGames.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 28, 16, 12),
                child: _SectionHeader(
                  emoji: '🎲',
                  title: 'Chill Out Games',
                  subtitle: 'Play for fun',
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _BigGameCard(game: _chillGames[i]),
                  childCount: _chillGames.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                child: _DailyBonusCard(controller: controller),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 100,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.background,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
        title: ShaderMask(
          shaderCallback: (bounds) =>
              AppColors.goldGradient.createShader(bounds),
          child: const Text(
            '🎮 Games',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1A0A2E), AppColors.background],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => Get.toNamed(AppRoutes.gameLeaderboard),
          icon:
              const Icon(Icons.leaderboard_rounded, color: AppColors.coinGold),
          tooltip: 'Leaderboard',
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

// ── Balance Card ─────────────────────────────────────────────────────────────

class _BalanceCard extends StatelessWidget {
  final GamesController controller;
  const _BalanceCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2D1B69), Color(0xFF11094A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: const Color(0xFF6A11CB).withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A11CB).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Coin icon with glow
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.goldGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.coinGold.withValues(alpha: 0.5),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Center(
              child: Text('🪙', style: TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Game Balance (SC)',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Obx(() => Text(
                      _formatNumber(controller.gameBalance.value),
                      style: const TextStyle(
                        color: AppColors.coinGold,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    )),
              ],
            ),
          ),
          Column(
            children: [
              _GradientButton(
                label: 'Top Up',
                gradient: AppColors.goldGradient,
                onTap: () => Get.toNamed(AppRoutes.buyCoins),
              ),
              const SizedBox(height: 8),
              _GradientButton(
                label: 'Ranks',
                gradient: const LinearGradient(
                  colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                ),
                onTap: () => Get.toNamed(AppRoutes.gameLeaderboard),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Daily Game Card ───────────────────────────────────────────────────────────

class _DailyGameCard extends StatelessWidget {
  final _DailyGame game;
  const _DailyGameCard({required this.game});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(game.route),
      child: Container(
        width: 110,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: game.colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: game.colors.first.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(game.emoji, style: const TextStyle(fontSize: 30)),
                  const Spacer(),
                  Text(
                    game.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    game.desc,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            if (game.isFree)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'FREE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Big Game Card ─────────────────────────────────────────────────────────────

class _BigGameCard extends StatelessWidget {
  final _GameCard game;
  const _BigGameCard({required this.game});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(game.route),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner
            Container(
              height: 90,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: game.gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      game.emoji,
                      style: const TextStyle(fontSize: 44),
                    ),
                  ),
                  if (game.badge.isNotEmpty)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: game.badge == 'HOT'
                              ? AppColors.error
                              : AppColors.info,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          game.badge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 6,
                    left: 8,
                    child: Row(
                      children: [
                        const Icon(Icons.people,
                            size: 11, color: Colors.white70),
                        const SizedBox(width: 3),
                        Text(
                          _formatNumber(game.players),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.name,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Min bet: ${game.minBet} SC',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: GestureDetector(
                      onTap: () => Get.toNamed(game.route),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          gradient: AppColors.goldGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Win ${game.winLabel}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Daily Bonus Card ──────────────────────────────────────────────────────────

class _DailyBonusCard extends StatelessWidget {
  final GamesController controller;
  const _DailyBonusCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.coinGold.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text('🎁', style: TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Bonus',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Claim 100 free coins every day!',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Obx(() => GestureDetector(
                onTap: controller.canClaimDailyBonus.value
                    ? controller.claimDailyBonus
                    : null,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: controller.canClaimDailyBonus.value
                        ? Colors.black
                        : Colors.black38,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    controller.canClaimDailyBonus.value ? 'Claim' : 'Claimed',
                    style: TextStyle(
                      color: controller.canClaimDailyBonus.value
                          ? AppColors.coinGold
                          : Colors.white54,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}

// ── Gradient Button ───────────────────────────────────────────────────────────

class _GradientButton extends StatelessWidget {
  final String label;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _GradientButton({
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

String _formatNumber(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return n.toString();
}
