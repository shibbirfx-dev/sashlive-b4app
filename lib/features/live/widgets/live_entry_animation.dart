import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

/// Entry animation when user joins live room
class LiveEntryAnimation extends StatelessWidget {
  final UserModel user;
  final VoidCallback onComplete;

  const LiveEntryAnimation({
    super.key,
    required this.user,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    // Auto-dismiss after animation
    Future.delayed(const Duration(seconds: 3), onComplete);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: user.vipLevel > 0
              ? [AppColors.vipGold.withValues(alpha: 0.8), AppColors.vipGold.withValues(alpha: 0.3)]
              : [AppColors.primary.withValues(alpha: 0.8), AppColors.primary.withValues(alpha: 0.3)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (user.vipLevel > 0 ? AppColors.vipGold : AppColors.primary).withValues(alpha: 0.5),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          UserAvatar(
            url: user.avatar,
            size: 32,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    user.displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (user.vipLevel > 0) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.vipGold,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'VIP${user.vipLevel}',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const Text(
                'Joined the room',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          if (user.entryAnimation != null)
            Image.network(
              user.entryAnimation!,
              width: 40,
              height: 40,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
        ],
      ),
    )
        .animate()
        .slideX(begin: 1, duration: 400.ms, curve: Curves.easeOut)
        .fadeIn(duration: 300.ms);
  }
}



