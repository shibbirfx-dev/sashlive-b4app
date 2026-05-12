import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/battlepass_controller.dart';

class BattlePassScreen extends GetView<BattlePassController> {
  const BattlePassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() {
        if (controller.isLoading.value && controller.rewards.isEmpty) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // -- Header ------------------------------------------------------
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              stretch: true,
              backgroundColor: AppColors.background,
              systemOverlayStyle: SystemUiOverlayStyle.light,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded,
                    color: AppColors.white),
                onPressed: () => Get.back(),
              ),
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [
                  StretchMode.zoomBackground,
                  StretchMode.blurBackground
                ],
                background: _BattlePassHeader(),
              ),
            ),

            // -- Season info --------------------------------------------------
            SliverToBoxAdapter(
              child: _SeasonInfoBar(),
            ),

            // -- Rewards track title ------------------------------------------
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Rewards Track',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        'Lv.${controller.currentTier.value} / 50',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // -- Rewards list -------------------------------------------------
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final tier = i + 1;
                    final tierRewards = controller.rewards
                        .where((r) => r.tier == tier)
                        .toList();
                    if (tierRewards.isEmpty) return const SizedBox();

                    final freeReward =
                        tierRewards.firstWhere((r) => !r.isPremium);
                    final premiumReward =
                        tierRewards.firstWhere((r) => r.isPremium);

                    return _RewardRow(
                      tier: tier,
                      freeReward: freeReward,
                      premiumReward: premiumReward,
                    );
                  },
                  childCount: 50,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        );
      }),

      // Upgrade FAB
      floatingActionButton: Obx(() => !controller.hasPremiumPass.value
          ? _UpgradeFAB(onTap: () => _showUpgradeSheet(context))
          : const SizedBox()),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  void _showUpgradeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _UpgradeSheet(),
    );
  }
}

// --- Header -------------------------------------------------------------------
class _BattlePassHeader extends GetView<BattlePassController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0533), Color(0xFF2D0B5A), Color(0xFF0D1B4B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Animated decorative elements could go here
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: Image.network(
                'https://www.transparenttextures.com/patterns/cubes.png',
                repeat: ImageRepeat.repeat,
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 60, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🏆', style: TextStyle(fontSize: 32)),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SASH BATTLE PASS',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Poppins',
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          'Season 1 · Cyber Nexus',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.6),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Obx(() => controller.hasPremiumPass.value
                        ? _PremiumBadge()
                        : const SizedBox()),
                  ],
                ),
                const SizedBox(height: 28),

                // Level display
                _LevelProgressCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelProgressCard extends GetView<BattlePassController> {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: Obx(() => Text(
                        '${controller.currentTier.value}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      )),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Season Level',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Obx(() => Text(
                              '${controller.currentXP.value} / ${controller.xpForNextTier.value} EXP',
                              style: TextStyle(
                                color: AppColors.white.withValues(alpha: 0.7),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            )),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Obx(() => LinearProgressIndicator(
                            value: controller.progressPercentage,
                            minHeight: 12,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.1),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.primary),
                          )),
                    ),
                    const SizedBox(height: 8),
                    Obx(() => Text(
                          '${50 - controller.currentTier.value} levels remaining to Max Tier',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.5),
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFA500).withValues(alpha: 0.4),
            blurRadius: 10,
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium_rounded, color: Colors.black, size: 16),
          SizedBox(width: 6),
          Text(
            'PREMIUM',
            style: TextStyle(
              color: Colors.black,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Season Info Bar ----------------------------------------------------------
class _SeasonInfoBar extends GetView<BattlePassController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.timer_outlined,
                color: AppColors.warning, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Time Remaining',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Obx(() => Text(
                    '${controller.daysRemaining.value} Days Left',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  )),
            ],
          ),
          const Spacer(),
          TextButton(
            onPressed: () => _showRulesSheet(context),
            child: const Text(
              'RULES',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRulesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A2E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '📋 Battle Pass Rules',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 16),
            const _RuleItem(
                'Earn XP by streaming, gifting, and completing daily tasks.'),
            const _RuleItem('Each tier requires 1,000 XP to unlock.'),
            const _RuleItem('Free rewards are available to all users.'),
            const _RuleItem('Premium rewards require the Premium Pass upgrade.'),
            const _RuleItem('Unclaimed rewards expire at season end.'),
            const _RuleItem('Season resets every 30 days with new rewards.'),
            const _RuleItem('XP does not carry over between seasons.'),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Get.back(),
                child: const Text(
                  'Got it',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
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

class _RuleItem extends StatelessWidget {
  final String text;
  const _RuleItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ',
              style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w900)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Reward Row ---------------------------------------------------------------
class _RewardRow extends StatelessWidget {
  final int tier;
  final BattlePassReward freeReward;
  final BattlePassReward premiumReward;

  const _RewardRow({
    required this.tier,
    required this.freeReward,
    required this.premiumReward,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMilestone = tier % 5 == 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Tier Indicator
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Text(
                  '$tier',
                  style: TextStyle(
                    color: freeReward.isUnlocked
                        ? AppColors.white
                        : AppColors.grey,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (isMilestone)
                  const Icon(Icons.star_rounded,
                      color: AppColors.coinGold, size: 14),
              ],
            ),
          ),

          // Free Reward Chip
          Expanded(
            child: _RewardChip(
              reward: freeReward,
              isPremiumLocked: false,
            ),
          ),

          const SizedBox(width: 12),

          // Premium Reward Chip
          Expanded(
            child: _RewardChip(
              reward: premiumReward,
              isPremiumLocked: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardChip extends GetView<BattlePassController> {
  final BattlePassReward reward;
  final bool isPremiumLocked;

  const _RewardChip({
    required this.reward,
    required this.isPremiumLocked,
  });

  @override
  Widget build(BuildContext context) {
    final bool canClaim = reward.isUnlocked &&
        (!reward.isPremium || controller.hasPremiumPass.value) &&
        !reward.isClaimed;

    final bool isLocked = !reward.isUnlocked ||
        (reward.isPremium && !controller.hasPremiumPass.value);

    return InkWell(
      onTap: canClaim ? () => controller.claimReward(reward) : null,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: reward.isClaimed
              ? Colors.white.withValues(alpha: 0.02)
              : isLocked
                  ? AppColors.surface
                  : isPremiumLocked
                      ? const Color(0xFFFFA500).withValues(alpha: 0.1)
                      : AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: canClaim
                ? (isPremiumLocked
                    ? const Color(0xFFFFA500)
                    : AppColors.primary)
                : reward.isClaimed
                    ? Colors.white.withValues(alpha: 0.05)
                    : AppColors.border,
            width: canClaim ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Reward Icon
                Text(
                  reward.isClaimed ? '✅' : reward.icon,
                  style: TextStyle(
                    fontSize: 24,
                    color: isLocked ? AppColors.grey : null,
                  ),
                ),
                if (isLocked)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.lock_rounded,
                          color: Colors.white70, size: 16),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              reward.title,
              style: TextStyle(
                color: isLocked ? AppColors.grey : AppColors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              isPremiumLocked ? 'PREMIUM' : 'FREE',
              style: TextStyle(
                color: isPremiumLocked
                    ? const Color(0xFFFFA500)
                    : AppColors.primary,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
            if (canClaim)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isPremiumLocked
                      ? const Color(0xFFFFA500)
                      : AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'CLAIM',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --- Upgrade Components -------------------------------------------------------
class _UpgradeFAB extends StatelessWidget {
  final VoidCallback onTap;
  const _UpgradeFAB({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFA500).withValues(alpha: 0.5),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt_rounded, color: Colors.black, size: 24),
              SizedBox(width: 10),
              Text(
                'UPGRADE TO PREMIUM',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpgradeSheet extends GetView<BattlePassController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      decoration: const BoxDecoration(
        color: Color(0xFF1A0533),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(color: Colors.black54, blurRadius: 40),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 30),
          const Text('👑', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'Unlock Premium Pass',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Gain access to all premium rewards, exclusive items, and boost your progression!',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // Benefit List
          _buildBenefit('Unlock 50+ Premium Rewards'),
          _buildBenefit('Exclusive Avatar Frames & Badges'),
          _buildBenefit('30% EXP Boost for all activities'),
          _buildBenefit('Instant 500 SashCoins bonus'),

          const SizedBox(height: 40),

          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: () {
                controller.purchasePremiumPass();
                Get.back();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFA500),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                elevation: 8,
              ),
              child: const Text(
                'PURCHASE NOW - 980 COINS',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'MAYBE LATER',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefit(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: Color(0xFF00C853), size: 20),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
