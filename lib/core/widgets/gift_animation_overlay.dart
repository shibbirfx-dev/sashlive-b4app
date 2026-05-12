import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/gift_model.dart';
import '../theme/app_colors.dart';

// Z-order in live stream Stack:
// [0] video feed
// [1] gift animations  ← this widget must be at this level
// [2] stream controls
// [3] entry animations
// [4] notification banners
//
// IMPORTANT: When inserting GiftAnimationOverlay into the parent Stack,
// it MUST be placed BEFORE the stream controls layer so that stream
// controls remain tappable during gift animations. In a Stack, children
// are rendered in insertion order (first = bottom, last = top), so
// GiftAnimationOverlay must appear at index 1 (after the video feed but
// before stream controls).
class GiftAnimationOverlay extends StatelessWidget {
  final List<Map<String, dynamic>> animations;
  const GiftAnimationOverlay({super.key, required this.animations});

  @override
  Widget build(BuildContext context) {
    if (animations.isEmpty) return const SizedBox();
    return Positioned(
      left: 16,
      bottom: 160,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: animations.map((anim) {
          final gift = anim['gift'] as GiftModel;
          final userName = anim['userName'] as String;
          return _GiftAnimation(gift: gift, userName: userName);
        }).toList(),
      ),
    );
  }
}

class _GiftAnimation extends StatelessWidget {
  final GiftModel gift;
  final String userName;

  const _GiftAnimation({required this.gift, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.card_giftcard_rounded,
                  color: AppColors.white, size: 18,),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(userName,
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,),),
              Text('sent ${gift.name}',
                  style: const TextStyle(color: AppColors.white, fontSize: 12),),
            ],
          ),
          const SizedBox(width: 8),
          Text('+${gift.coins}',
              style: const TextStyle(
                  color: AppColors.coinGold,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,),),
        ],
      ),
    )
        .animate()
        .slideX(begin: -1, end: 0, duration: 400.ms, curve: Curves.easeOut)
        .fadeIn(duration: 300.ms);
  }
}
