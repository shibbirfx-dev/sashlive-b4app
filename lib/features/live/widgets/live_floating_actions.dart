import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/live_controller.dart';

/// Floating action buttons shown during live streams (SashLive-style)
class LiveFloatingActions extends StatelessWidget {
  final VoidCallback onGiftTap;
  final VoidCallback onGameTap;
  final VoidCallback onPkTap;
  final VoidCallback onShareTap;
  final VoidCallback onMoreTap;
  final VoidCallback? onBeautyTap;
  final VoidCallback? onFilterTap;
  final VoidCallback? onEffectTap;
  final VoidCallback? onScreenShareTap; // New: screen share callback
  final bool isHost;
  final int unreadMessages;

  const LiveFloatingActions({
    super.key,
    required this.onGiftTap,
    required this.onGameTap,
    required this.onPkTap,
    required this.onShareTap,
    required this.onMoreTap,
    this.onBeautyTap,
    this.onFilterTap,
    this.onEffectTap,
    this.onScreenShareTap, // New
    this.isHost = false,
    this.unreadMessages = 0,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LiveController>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Gift button with badge
        _FloatingBtn(
          icon: Icons.card_giftcard_rounded,
          color: AppColors.giftPink,
          onTap: onGiftTap,
          badge: null,
        ),
        const SizedBox(height: 12),
        
        // Game button
        _FloatingBtn(
          icon: Icons.games_rounded,
          color: AppColors.secondary,
          onTap: onGameTap,
        ),
        const SizedBox(height: 12),
        
        // PK button (host only)
        if (isHost) ...[
          _FloatingBtn(
            icon: Icons.sports_kabaddi_rounded,
            color: AppColors.pkPurple,
            onTap: onPkTap,
          ),
          const SizedBox(height: 12),
        ],
        
        // Screen Share toggle (host only)
        if (isHost)
          Obx(() => _FloatingBtn(
                icon: controller.isScreenSharing.value
                    ? Icons.stop_screen_share_rounded
                    : Icons.screen_share_rounded,
                color: controller.isScreenSharing.value
                    ? Colors.redAccent
                    : Colors.greenAccent,
                onTap: onScreenShareTap ?? () => controller.toggleScreenShare(),
              ),),
        if (isHost) const SizedBox(height: 12),
        
        // Beauty filter (host only)
        if (isHost && onBeautyTap != null) ...[
          _FloatingBtn(
            icon: Icons.face_retouching_natural_rounded,
            color: AppColors.accent,
            onTap: onBeautyTap!,
          ),
          const SizedBox(height: 12),
        ],
        
        // Effects (host only)
        if (isHost && onEffectTap != null) ...[
          _FloatingBtn(
            icon: Icons.auto_awesome_rounded,
            color: Colors.amber,
            onTap: onEffectTap!,
          ),
          const SizedBox(height: 12),
        ],
        
        // Share button
        _FloatingBtn(
          icon: Icons.share_rounded,
          color: AppColors.info,
          onTap: onShareTap,
        ),
        const SizedBox(height: 12),
        
        // More options
        _FloatingBtn(
          icon: Icons.more_horiz_rounded,
          color: AppColors.grey,
          onTap: onMoreTap,
          badge: unreadMessages > 0 ? unreadMessages.toString() : null,
        ),
      ],
    );
  }
}

class _FloatingBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? badge;

  const _FloatingBtn({
    required this.icon,
    required this.color,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
                border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            if (badge != null)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


