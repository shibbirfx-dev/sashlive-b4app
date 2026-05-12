import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Sound effects panel for live rooms - SashLive style
class LiveSoundEffectsPanel extends StatelessWidget {
  final VoidCallback onClose;

  const LiveSoundEffectsPanel({super.key, required this.onClose});

  static const _effects = [
    {'emoji': '??', 'label': 'Applause', 'color': 0xFFFF4D8D},
    {'emoji': '??', 'label': 'Laugh', 'color': 0xFF6A11CB},
    {'emoji': '??', 'label': 'Cheer', 'color': 0xFFFF8C42},
    {'emoji': '??', 'label': 'Boo', 'color': 0xFF2575FC},
    {'emoji': '??', 'label': 'Fire', 'color': 0xFFFF0844},
    {'emoji': '??', 'label': 'Boom', 'color': 0xFFFFD700},
    {'emoji': '??', 'label': 'Music', 'color': 0xFF11998E},
    {'emoji': '??', 'label': 'Shock', 'color': 0xFF9C27B0},
    {'emoji': '??', 'label': 'Strong', 'color': 0xFF00BCD4},
    {'emoji': '??', 'label': 'Love', 'color': 0xFFE91E63},
    {'emoji': '??', 'label': 'Party', 'color': 0xFFF44336},
    {'emoji': '?', 'label': 'Electric', 'color': 0xFFFFEB3B},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: const BoxDecoration(
        color: Color(0xEE1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
              const Text('Sound Effects',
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
              crossAxisCount: 4,
              childAspectRatio: 1.0,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _effects.length,
            itemBuilder: (_, i) {
              final effect = _effects[i];
              final color = Color(effect['color'] as int);
              return GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  // In production: play sound effect
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(effect['emoji'] as String,
                          style: const TextStyle(fontSize: 28),),
                      const SizedBox(height: 4),
                      Text(effect['label'] as String,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 10,),
                          textAlign: TextAlign.center,),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

