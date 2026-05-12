import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// SashLive-style "More" panel for live rooms
/// Shows all extra features: games, effects, music, beauty, etc.
class LiveMorePanel extends StatelessWidget {
  final bool isHost;
  final VoidCallback? onBeauty;
  final VoidCallback? onEffects;
  final VoidCallback? onMusic;
  final VoidCallback? onGames;
  final VoidCallback? onLuckyBag;
  final VoidCallback? onTreasureBox;
  final VoidCallback? onPkBattle;
  final VoidCallback? onSeatManage;
  final VoidCallback? onShare;
  final VoidCallback? onReport;
  final VoidCallback onClose;

  const LiveMorePanel({
    super.key,
    required this.isHost,
    this.onBeauty,
    this.onEffects,
    this.onMusic,
    this.onGames,
    this.onLuckyBag,
    this.onTreasureBox,
    this.onPkBattle,
    this.onSeatManage,
    this.onShare,
    this.onReport,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final hostItems = [
      _PanelItem(
          icon: '??',
          label: 'Beauty',
          color: const Color(0xFFFF4D8D),
          onTap: onBeauty ?? () {},),
      _PanelItem(
          icon: '?',
          label: 'Effects',
          color: const Color(0xFF6A11CB),
          onTap: onEffects ?? () {},),
      _PanelItem(
          icon: '??',
          label: 'Music',
          color: const Color(0xFF2575FC),
          onTap: onMusic ?? () {},),
      _PanelItem(
          icon: '??',
          label: 'Games',
          color: const Color(0xFFFF8C42),
          onTap: onGames ?? () {},),
      _PanelItem(
          icon: '??',
          label: 'Lucky Bag',
          color: const Color(0xFF11998E),
          onTap: onLuckyBag ?? () {},),
      _PanelItem(
          icon: '??',
          label: 'Treasure',
          color: const Color(0xFFFFD700),
          onTap: onTreasureBox ?? () {},),
      _PanelItem(
          icon: '??',
          label: 'PK Battle',
          color: const Color(0xFF9C27B0),
          onTap: onPkBattle ?? () {},),
      _PanelItem(
          icon: '??',
          label: 'Seats',
          color: const Color(0xFF00BCD4),
          onTap: onSeatManage ?? () {},),
      _PanelItem(
          icon: '??',
          label: 'Share',
          color: const Color(0xFF4CAF50),
          onTap: onShare ?? () {},),
    ];

    final viewerItems = [
      _PanelItem(
          icon: '??',
          label: 'Music',
          color: const Color(0xFF2575FC),
          onTap: onMusic ?? () {},),
      _PanelItem(
          icon: '??',
          label: 'Games',
          color: const Color(0xFFFF8C42),
          onTap: () => Get.toNamed(AppRoutes.gamesLobby),),
      _PanelItem(
          icon: '??',
          label: 'Share',
          color: const Color(0xFF4CAF50),
          onTap: onShare ?? () {},),
      _PanelItem(
          icon: '??',
          label: 'Report',
          color: const Color(0xFFFF4444),
          onTap: onReport ?? () {},),
      _PanelItem(
          icon: '??',
          label: 'Spin',
          color: const Color(0xFF6A11CB),
          onTap: () => Get.toNamed(AppRoutes.dailySpin),),
      _PanelItem(
          icon: '??',
          label: 'Earn',
          color: const Color(0xFFFFD700),
          onTap: () => Get.toNamed(AppRoutes.earnCoins),),
    ];

    final items = isHost ? hostItems : viewerItems;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: const BoxDecoration(
        color: Color(0xEE1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('More',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,),),
              Semantics(
                label: 'Close',
                button: true,
                child: GestureDetector(
                  onTap: onClose,
                  child: const Icon(Icons.close_rounded,
                      color: AppColors.grey, size: 20,),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              childAspectRatio: 0.85,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final item = items[i];
              return GestureDetector(
                onTap: () {
                  onClose();
                  item.onTap();
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: item.color.withValues(alpha: 0.3),),
                      ),
                      child: Center(
                          child: Text(item.icon,
                              style: const TextStyle(fontSize: 22),),),
                    ),
                    const SizedBox(height: 4),
                    Text(item.label,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 10,),
                        textAlign: TextAlign.center,),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PanelItem {
  final String icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PanelItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

