import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/live_controller.dart';

/// Gift combo/streak overlay — shown when a viewer sends the same gift multiple times.
class GiftComboOverlay extends StatelessWidget {
  const GiftComboOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<LiveController>();
    return Obx(() {
      if (!ctrl.showGiftCombo.value || ctrl.giftComboCount.value == 0) {
        return const SizedBox();
      }
      return Positioned(
        right: 16,
        bottom: 200,
        child: _ComboWidget(
          giftName: ctrl.giftComboName.value,
          count: ctrl.giftComboCount.value,
        ),
      );
    });
  }
}

class _ComboWidget extends StatelessWidget {
  final String giftName;
  final int count;
  const _ComboWidget({required this.giftName, required this.count});

  Color get _comboColor {
    if (count >= 50) return AppColors.coinGold;
    if (count >= 20) return AppColors.pkPurple;
    if (count >= 10) return AppColors.secondary;
    return AppColors.primary;
  }

  String get _comboLabel {
    if (count >= 50) return '🏆 LEGENDARY';
    if (count >= 20) return '⭐ EPIC';
    if (count >= 10) return '🔥 SUPER';
    return '🎁 COMBO';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: _comboColor.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _comboLabel,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        )
            .animate(key: ValueKey('label_$count'))
            .fadeIn(duration: 200.ms)
            .slideY(begin: 0.3, end: 0),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: _comboColor.withValues(alpha: 0.6), width: 1.5,),
            boxShadow: [
              BoxShadow(
                color: _comboColor.withValues(alpha: 0.3),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(Icons.card_giftcard_rounded,
                    color: _comboColor, size: 18,),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    giftName,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'x$count',
                    style: TextStyle(
                      color: _comboColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        )
            .animate(key: ValueKey('combo_$count'))
            .scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1.0, 1.0),
              duration: 200.ms,
              curve: Curves.elasticOut,
            )
            .fadeIn(duration: 150.ms),
      ],
    );
  }
}

