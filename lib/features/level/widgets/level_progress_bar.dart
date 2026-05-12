import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Level progress bar widget
class LevelProgressBar extends StatelessWidget {
  final int currentLevel;
  final int currentXp;
  final int requiredXp;
  final bool showLabel;

  const LevelProgressBar({
    super.key,
    required this.currentLevel,
    required this.currentXp,
    required this.requiredXp,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final progress = requiredXp > 0 ? currentXp / requiredXp : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabel)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'LV $currentLevel',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward, color: Colors.white54, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'LV ${currentLevel + 1}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Text(
                '$currentXp / $requiredXp XP',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        if (showLabel) const SizedBox(height: 8),
        LinearPercentIndicator(
          padding: EdgeInsets.zero,
          lineHeight: 12,
          percent: progress.clamp(0.0, 1.0),
          backgroundColor: Colors.white12,
          linearGradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
          ),
          barRadius: const Radius.circular(6),
          animation: true,
          animationDuration: 1000,
        ),
      ],
    );
  }

  static int calculateRequiredXp(int level) {
    // XP formula: level * 1000 + (level - 1) * 500
    return level * 1000 + (level - 1) * 500;
  }

  static int calculateLevel(int totalXp) {
    int level = 1;
    int xpForNextLevel = calculateRequiredXp(level);
    int accumulatedXp = 0;

    while (accumulatedXp + xpForNextLevel <= totalXp) {
      accumulatedXp += xpForNextLevel;
      level++;
      xpForNextLevel = calculateRequiredXp(level);
    }

    return level;
  }
}

