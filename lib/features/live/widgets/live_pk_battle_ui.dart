import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

/// Enhanced PK Battle UI with animations
class LivePkBattleUI extends StatelessWidget {
  final String hostName;
  final String hostAvatar;
  final String opponentName;
  final String opponentAvatar;
  final int hostScore;
  final int opponentScore;
  final String timeLeft;

  const LivePkBattleUI({
    super.key,
    required this.hostName,
    required this.hostAvatar,
    required this.opponentName,
    required this.opponentAvatar,
    required this.hostScore,
    required this.opponentScore,
    required this.timeLeft,
  });

  @override
  Widget build(BuildContext context) {
    final totalScore = hostScore + opponentScore;
    final hostProgress = totalScore > 0 ? hostScore / totalScore : 0.5;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.pkPurple.withValues(alpha: 0.8),
            AppColors.pkPurple.withValues(alpha: 0.4),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.pkPurple, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.pkPurple.withValues(alpha: 0.5),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Timer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  timeLeft,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .scale(
                duration: 1000.ms,
                begin: const Offset(1, 1),
                end: const Offset(1.1, 1.1),
              )
              .then()
              .scale(
                duration: 1000.ms,
                begin: const Offset(1.1, 1.1),
                end: const Offset(1, 1),
              ),
          const SizedBox(height: 12),

          // Host vs Opponent
          Row(
            children: [
              // Host side
              Expanded(
                child: Column(
                  children: [
                    _AvatarWithBorder(
                        url: hostAvatar, borderColor: Colors.blue,),
                    const SizedBox(height: 4),
                    Text(
                      hostName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hostScore.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // VS badge
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.5),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Text(
                  'VS',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
                  .animate(onPlay: (controller) => controller.repeat())
                  .rotate(duration: 2000.ms),

              // Opponent side
              Expanded(
                child: Column(
                  children: [
                    _AvatarWithBorder(
                        url: opponentAvatar, borderColor: Colors.red,),
                    const SizedBox(height: 4),
                    Text(
                      opponentName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      opponentScore.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  color: Colors.red.withValues(alpha: 0.5),
                ),
                FractionallySizedBox(
                  widthFactor: hostProgress,
                  child: Container(height: 8, color: Colors.blue),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Avatar wrapped with a colored border  avoids unsupported params on UserAvatar
class _AvatarWithBorder extends StatelessWidget {
  final String url;
  final Color borderColor;
  const _AvatarWithBorder({required this.url, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 3),
      ),
      child: ClipOval(child: UserAvatar(url: url, size: 48)),
    );
  }
}

