import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';

/// Treasure Box - appears during live streams with rewards
class LiveTreasureBox extends StatelessWidget {
  final int keysRequired;
  final int currentKeys;
  final List<Map<String, dynamic>> rewards;
  final VoidCallback onOpen;
  final VoidCallback onEarnKeys;

  const LiveTreasureBox({
    super.key,
    required this.keysRequired,
    required this.currentKeys,
    required this.rewards,
    required this.onOpen,
    required this.onEarnKeys,
  });

  @override
  Widget build(BuildContext context) {
    final canOpen = currentKeys >= keysRequired;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF8B4513).withValues(alpha: 0.95),
            const Color(0xFFD2691E).withValues(alpha: 0.95),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD2691E).withValues(alpha: 0.5),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Treasure chest icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  AppColors.vipGold,
                  AppColors.vipGold.withValues(alpha: 0.5),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.vipGold.withValues(alpha: 0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Icon(
              Icons.lock_open_rounded,
              size: 56,
              color: Colors.white,
            ),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(duration: 2000.ms, color: Colors.white.withValues(alpha: 0.5))
              .shake(duration: 2000.ms, hz: 2, rotation: 0.05),
          const SizedBox(height: 16),
          const Text(
            '?? Treasure Box ??',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          // Keys progress
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.vpn_key, color: AppColors.vipGold, size: 20),
                const SizedBox(width: 8),
                Text(
                  '$currentKeys / $keysRequired Keys',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (currentKeys / keysRequired).clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.vipGold),
            ),
          ),
          const SizedBox(height: 16),
          // Rewards preview
          const Text(
            'Possible Rewards:',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: rewards.take(4).map((reward) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  reward['name'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          // Action buttons
          if (canOpen)
            GradientButton(
              text: 'OPEN TREASURE BOX',
              onPressed: onOpen,
              gradient: const LinearGradient(
                colors: [AppColors.vipGold, Colors.orange],
              ),
              height: 50,
            )
          else
            Column(
              children: [
                GradientButton(
                  text: 'Earn More Keys',
                  onPressed: onEarnKeys,
                  gradient: AppColors.primaryGradient,
                  height: 50,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Send gifts to earn keys!',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Live Quest widget - shows active quests during live
class LiveQuestWidget extends StatelessWidget {
  final String questTitle;
  final String questDescription;
  final int currentProgress;
  final int targetProgress;
  final String rewardText;
  final bool isCompleted;
  final VoidCallback? onClaim;

  const LiveQuestWidget({
    super.key,
    required this.questTitle,
    required this.questDescription,
    required this.currentProgress,
    required this.targetProgress,
    required this.rewardText,
    this.isCompleted = false,
    this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (currentProgress / targetProgress).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.9),
            AppColors.secondary.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted ? AppColors.vipGold : Colors.white24,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCompleted ? Icons.check_circle : Icons.flag_rounded,
                  color: isCompleted ? AppColors.vipGold : Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      questTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      questDescription,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isCompleted ? AppColors.vipGold : Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$currentProgress/$targetProgress',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Reward
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.card_giftcard,
                      color: AppColors.vipGold, size: 18,),
                  const SizedBox(width: 6),
                  Text(
                    rewardText,
                    style: const TextStyle(
                      color: AppColors.vipGold,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (isCompleted && onClaim != null)
                GestureDetector(
                  onTap: onClaim,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.vipGold,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'CLAIM',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Live Quest List - shows all active quests
class LiveQuestList extends StatelessWidget {
  final List<Map<String, dynamic>> quests;
  final Function(int index) onClaimQuest;

  const LiveQuestList({
    super.key,
    required this.quests,
    required this.onClaimQuest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Live Quests',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: quests.length,
            itemBuilder: (context, index) {
              final quest = quests[index];
              return LiveQuestWidget(
                questTitle: quest['title'] as String,
                questDescription: quest['description'] as String,
                currentProgress: quest['currentProgress'] as int,
                targetProgress: quest['targetProgress'] as int,
                rewardText: quest['reward'] as String,
                isCompleted: quest['isCompleted'] as bool? ?? false,
                onClaim: quest['isCompleted'] == true
                    ? () => onClaimQuest(index)
                    : null,
              );
            },
          ),
        ],
      ),
    );
  }
}


