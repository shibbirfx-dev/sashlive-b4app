import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/wallet_controller.dart';

/// Daily Rewards Screen - Claim daily login rewards
class DailyRewardsScreen extends GetView<WalletController> {
  const DailyRewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Daily Rewards'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildStreakCard(),
            const SizedBox(height: 24),
            _buildRewardsCalendar(),
            const SizedBox(height: 24),
            _buildBonusMilestones(),
            const SizedBox(height: 24),
            _buildClaimButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            '🪙',
            style: TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Text(
              '${controller.dailyStreakDays.value} Day Streak!',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Keep logging in daily to maintain your streak',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRewardsCalendar() {
    final rewards = [
      {'day': 1, 'coins': 50, 'bonus': ''},
      {'day': 2, 'coins': 100, 'bonus': ''},
      {'day': 3, 'coins': 150, 'bonus': ''},
      {'day': 4, 'coins': 200, 'bonus': ''},
      {'day': 5, 'coins': 250, 'bonus': ''},
      {'day': 6, 'coins': 300, 'bonus': ''},
      {'day': 7, 'coins': 500, 'bonus': '🏅 Badge'},
      {'day': 8, 'coins': 100, 'bonus': ''},
      {'day': 9, 'coins': 150, 'bonus': ''},
      {'day': 10, 'coins': 200, 'bonus': ''},
      {'day': 11, 'coins': 250, 'bonus': ''},
      {'day': 12, 'coins': 300, 'bonus': ''},
      {'day': 13, 'coins': 350, 'bonus': ''},
      {'day': 14, 'coins': 700, 'bonus': '🖼️ Frame'},
      {'day': 15, 'coins': 150, 'bonus': ''},
      {'day': 16, 'coins': 200, 'bonus': ''},
      {'day': 17, 'coins': 250, 'bonus': ''},
      {'day': 18, 'coins': 300, 'bonus': ''},
      {'day': 19, 'coins': 350, 'bonus': ''},
      {'day': 20, 'coins': 400, 'bonus': ''},
      {'day': 21, 'coins': 1000, 'bonus': '✨ Animation'},
      {'day': 22, 'coins': 200, 'bonus': ''},
      {'day': 23, 'coins': 250, 'bonus': ''},
      {'day': 24, 'coins': 300, 'bonus': ''},
      {'day': 25, 'coins': 350, 'bonus': ''},
      {'day': 26, 'coins': 400, 'bonus': ''},
      {'day': 27, 'coins': 450, 'bonus': ''},
      {'day': 28, 'coins': 1500, 'bonus': '💎 VIP Trial'},
      {'day': 29, 'coins': 300, 'bonus': ''},
      {'day': 30, 'coins': 2000, 'bonus': '👑 Crown'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Monthly Calendar',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.8,
          ),
          itemCount: rewards.length,
          itemBuilder: (context, index) {
            final reward = rewards[index];
            final day = reward['day'] as int;
            final coins = reward['coins'] as int;
            final bonus = reward['bonus'] as String;
            final isClaimed = day < controller.dailyStreakDays.value;
            final isToday = day == controller.dailyStreakDays.value;
            final isLocked = day > controller.dailyStreakDays.value;

            return Container(
              decoration: BoxDecoration(
                color: isClaimed
                    ? AppColors.success.withValues(alpha: 0.2)
                    : isToday
                        ? AppColors.primary.withValues(alpha: 0.3)
                        : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isToday
                      ? AppColors.primary
                      : isClaimed
                          ? AppColors.success
                          : AppColors.border,
                  width: isToday ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Day $day',
                    style: TextStyle(
                      color: isLocked ? Colors.white38 : Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (isClaimed)
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 20,
                    )
                  else if (isLocked)
                    const Icon(Icons.lock, color: Colors.white38, size: 20)
                  else
                    const Icon(
                      Icons.card_giftcard,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.monetization_on,
                        color: AppColors.coinGold,
                        size: 10,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '$coins',
                        style: TextStyle(
                          color: isLocked ? Colors.white38 : AppColors.coinGold,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (bonus.isNotEmpty)
                    Text(
                      bonus,
                      style: const TextStyle(fontSize: 8),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBonusMilestones() {
    final milestones = [
      {'days': 7, 'reward': '500 SC + Badge', 'icon': '🏅'},
      {'days': 14, 'reward': '700 SC + Frame', 'icon': '🖼️'},
      {'days': 21, 'reward': '1000 SC + Animation', 'icon': '✨'},
      {'days': 30, 'reward': '2000 SC + Crown', 'icon': '👑'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bonus Milestones',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...milestones.map((milestone) {
          final days = milestone['days'] as int;
          final isUnlocked = controller.dailyStreakDays.value >= days;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isUnlocked
                  ? AppColors.vipGold.withValues(alpha: 0.2)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isUnlocked ? AppColors.vipGold : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Text(
                  milestone['icon'] as String,
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$days Days Streak',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        milestone['reward'] as String,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isUnlocked)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.success,
                    size: 32,
                  )
                else
                  const Icon(Icons.lock, color: Colors.white38, size: 32),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildClaimButton() {
    return Obx(() {
      final canClaim = !controller.hasClaimedToday.value;
      return GestureDetector(
        onTap: canClaim ? () => controller.claimDailyReward() : null,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: canClaim
                ? const LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                  )
                : null,
            color: canClaim ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: canClaim
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Text(
            canClaim ? 'Claim Today\'s Reward' : 'Come Back Tomorrow',
            style: TextStyle(
              color: canClaim ? Colors.white : Colors.white38,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    });
  }
}
