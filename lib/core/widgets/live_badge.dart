import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LiveBadge extends StatelessWidget {
  final double fontSize;
  const LiveBadge({super.key, this.fontSize = 10});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: fontSize * 0.8, vertical: fontSize * 0.2),
      decoration: BoxDecoration(
        gradient: AppColors.liveGradient,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: fontSize * 0.6,
            height: fontSize * 0.6,
            decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
          ),
          SizedBox(width: fontSize * 0.3),
          Text(
            'LIVE',
            style: TextStyle(
              color: AppColors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
