import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LiveButton extends StatelessWidget {
  final VoidCallback onTap;
  const LiveButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: AppColors.liveGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.5),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: const Icon(Icons.videocam_rounded,
            color: AppColors.white, size: 28,),
      ),
    );
  }
}
