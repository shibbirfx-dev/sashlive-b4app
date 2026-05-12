import 'package:flutter/material.dart';

import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

/// Live room leaderboard overlay
class LiveLeaderboardOverlay extends StatelessWidget {
  final List<Map<String, dynamic>> topGifters;
  final VoidCallback onClose;

  const LiveLeaderboardOverlay({
    super.key,
    required this.topGifters,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Top Gifters',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: onClose,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Top 3 podium
          if (topGifters.length >= 3)
            SizedBox(
              height: 180,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildPodiumItem(topGifters[1], 2, 140),
                  const SizedBox(width: 8),
                  _buildPodiumItem(topGifters[0], 1, 180),
                  const SizedBox(width: 8),
                  _buildPodiumItem(topGifters[2], 3, 120),
                ],
              ),
            ),
          const SizedBox(height: 16),
          // Rest of the list
          Expanded(
            child: ListView.builder(
              itemCount: topGifters.length > 3 ? topGifters.length - 3 : 0,
              itemBuilder: (context, index) {
                final gifter = topGifters[index + 3];
                final user = gifter['user'] as UserModel;
                final coins = gifter['coins'] as int;
                return ListTile(
                  leading: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${index + 4}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      UserAvatar(url: user.avatar, size: 40),
                    ],
                  ),
                  title: Text(
                    user.displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on, color: AppColors.coinGold, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        coins.toString(),
                        style: const TextStyle(
                          color: AppColors.coinGold,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumItem(Map<String, dynamic> gifter, int rank, double height) {
    final user = gifter['user'] as UserModel;
    final coins = gifter['coins'] as int;
    final colors = [
      AppColors.vipGold,
      const Color(0xFFC0C0C0),
      const Color(0xFFCD7F32),
    ];
    final color = colors[rank - 1];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            UserAvatar(
              url: user.avatar,
              size: rank == 1 ? 64 : 56,
            ),
            Positioned(
              top: -8,
              right: -8,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Text(
                  rank.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          user.displayName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.monetization_on, color: AppColors.coinGold, size: 16),
            const SizedBox(width: 2),
            Text(
              coins.toString(),
              style: const TextStyle(
                color: AppColors.coinGold,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: 80,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.5)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Center(
            child: Icon(
              rank == 1 ? Icons.emoji_events : Icons.military_tech,
              color: Colors.white,
              size: rank == 1 ? 40 : 32,
            ),
          ),
        ),
      ],
    );
  }
}



