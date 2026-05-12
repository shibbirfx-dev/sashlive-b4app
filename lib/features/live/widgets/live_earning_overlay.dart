import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/live_controller.dart';

/// Floating earnings ticker shown to the host during a live stream.
class LiveEarningOverlay extends StatefulWidget {
  const LiveEarningOverlay({super.key});

  @override
  State<LiveEarningOverlay> createState() => _LiveEarningOverlayState();
}

class _LiveEarningOverlayState extends State<LiveEarningOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  bool _expanded = false;
  int _sessionCoins = 0;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _ticker = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() => _sessionCoins += 15);
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<LiveController>();
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: _expanded ? 14 : 10,
          vertical: _expanded ? 10 : 7,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.coinGold.withValues(alpha: 0.4),
          ),
        ),
        child: _expanded
            ? _ExpandedView(ctrl: ctrl, coins: _sessionCoins)
            : _CompactView(ctrl: ctrl, coins: _sessionCoins, pulse: _pulse),
      ),
    );
  }
}

class _CompactView extends StatelessWidget {
  final LiveController ctrl;
  final int coins;
  final AnimationController pulse;
  const _CompactView(
      {required this.ctrl, required this.coins, required this.pulse,});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: pulse,
          builder: (_, __) => Icon(
            Icons.monetization_on_rounded,
            color: Color.lerp(
                AppColors.coinGold, AppColors.secondary, pulse.value,)!,
            size: 16,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$coins',
          style: const TextStyle(
            color: AppColors.coinGold,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 6),
        const Icon(Icons.keyboard_arrow_down_rounded,
            color: AppColors.grey, size: 14,),
      ],
    );
  }
}

class _ExpandedView extends StatelessWidget {
  final LiveController ctrl;
  final int coins;
  const _ExpandedView({required this.ctrl, required this.coins});

  @override
  Widget build(BuildContext context) {
    final pts = (coins * 0.7).toStringAsFixed(0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.trending_up_rounded, color: AppColors.success, size: 14),
            SizedBox(width: 4),
            Text('Live Earnings',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,),),
            SizedBox(width: 8),
            Icon(Icons.keyboard_arrow_up_rounded,
                color: AppColors.grey, size: 14,),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.monetization_on_rounded,
                color: AppColors.coinGold, size: 18,),
            const SizedBox(width: 4),
            Text(
              '$coins coins',
              style: const TextStyle(
                  color: AppColors.coinGold,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '💎 $pts pts (70%)',
          style: const TextStyle(color: AppColors.grey, fontSize: 10),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() => _MiniStat(
                  icon: Icons.remove_red_eye_rounded,
                  value: '${ctrl.viewerCount.value}',
                  color: AppColors.info,
                ),),
            const SizedBox(width: 10),
            Obx(() => _MiniStat(
                  icon: Icons.favorite_rounded,
                  value: '${ctrl.likeCount.value}',
                  color: AppColors.error,
                ),),
            const SizedBox(width: 10),
            Obx(() => _MiniStat(
                  icon: Icons.card_giftcard_rounded,
                  value: '${ctrl.currentLive.value?.totalGifts ?? 0}',
                  color: AppColors.giftPink,
                ),),
          ],
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  const _MiniStat(
      {required this.icon, required this.value, required this.color,});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 12),
        const SizedBox(width: 3),
        Text(value,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w700,),),
      ],
    );
  }
}

