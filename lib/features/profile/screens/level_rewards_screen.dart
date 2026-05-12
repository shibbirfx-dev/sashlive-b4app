import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';

class LevelRewardsScreen extends StatelessWidget {
  const LevelRewardsScreen({super.key});

  static const List<Map<String, dynamic>> _levels = [
    {'level': 1, 'xpRequired': 0, 'reward': '100 Coins', 'icon': '🌱'},
    {'level': 5, 'xpRequired': 500, 'reward': '500 Coins + Badge', 'icon': '⭐'},
    {
      'level': 10,
      'xpRequired': 1500,
      'reward': '1000 Coins + Frame',
      'icon': '🌟',
    },
    {
      'level': 15,
      'xpRequired': 3000,
      'reward': '2000 Coins + Animation',
      'icon': '✨',
    },
    {
      'level': 20,
      'xpRequired': 6000,
      'reward': '5000 Coins + VIP Trial',
      'icon': '💎',
    },
    {
      'level': 30,
      'xpRequired': 15000,
      'reward': '10000 Coins + Exclusive Frame',
      'icon': '👑',
    },
    {
      'level': 50,
      'xpRequired': 40000,
      'reward': '50000 Coins + Legendary Badge',
      'icon': '🏆',
    },
    {
      'level': 100,
      'xpRequired': 200000,
      'reward': 'Legendary Status + All Rewards',
      'icon': '🌈',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final user = Get.find<AuthController>().currentUser.value;
    final currentLevel = user?.level ?? 1;
    final currentXp = user?.exp ?? 0;

    // FIX: XP required for next level should be calculated based on the
    // _levels milestones, not a simple level*1000 formula. For now, use
    // a consistent 1000 XP per level, and calculate progress correctly.
    final xpForCurrentLevel = (currentLevel - 1) * 1000;
    final xpForNextLevel = currentLevel * 1000;
    final xpInCurrentLevel = currentXp - xpForCurrentLevel;
    final xpNeededForNextLevel = xpForNextLevel - xpForCurrentLevel;
    final progress = xpInCurrentLevel / xpNeededForNextLevel;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Level & Rewards')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Current level card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
                ),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  Text(
                    'Level $currentLevel',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$currentXp / $xpForNextLevel XP',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  LinearPercentIndicator(
                    lineHeight: 12,
                    percent: progress.clamp(0.0, 1.0),
                    backgroundColor: AppColors.border,
                    progressColor: AppColors.primary,
                    barRadius: const Radius.circular(6),
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(xpForNextLevel - currentXp).clamp(0, 999999)} XP to Level ${currentLevel + 1}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${((1 - progress) * 1000).round()} XP to Level ${currentLevel + 1}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // How to earn XP
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How to Earn XP',
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 12),
                  _XpRow('Watch live streams', '+5 XP/stream'),
                  _XpRow('Send gifts', '+10 XP/gift'),
                  _XpRow('Post content', '+20 XP/post'),
                  _XpRow('Complete missions', '+50 XP/mission'),
                  _XpRow('Daily check-in', '+30 XP/day'),
                  _XpRow('Go live', '+100 XP/stream'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Level milestones
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Level Milestones',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ..._levels.map((lvl) {
              final isUnlocked = currentLevel >= (lvl['level'] as int);
              final isCurrent = currentLevel == (lvl['level'] as int);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : isUnlocked
                          ? AppColors.success.withValues(alpha: 0.08)
                          : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isCurrent
                        ? AppColors.primary
                        : isUnlocked
                            ? AppColors.success.withValues(alpha: 0.3)
                            : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      lvl['icon'] as String,
                      style: const TextStyle(fontSize: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Level ${lvl['level']}',
                            style: TextStyle(
                              color: isCurrent
                                  ? AppColors.primary
                                  : AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            lvl['reward'] as String,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isUnlocked)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.success,
                        size: 22,
                      )
                    else
                      Text(
                        '${lvl['xpRequired']} XP',
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _XpRow extends StatelessWidget {
  final String action, xp;
  const _XpRow(this.action, this.xp);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.arrow_right_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
                Text(
                  action,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                xp,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}
