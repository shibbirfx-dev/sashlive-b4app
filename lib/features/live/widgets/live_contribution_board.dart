import 'package:flutter/material.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

/// Live Contribution Leaderboard - shows top contributors in current live
class LiveContributionBoard extends StatelessWidget {
  final List<Map<String, dynamic>> topContributors;
  final String period; // 'daily', 'weekly', 'monthly', 'all'

  const LiveContributionBoard({
    super.key,
    required this.topContributors,
    this.period = 'daily',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Top Contributors',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          // Period selector
          _buildPeriodSelector(),
          const SizedBox(height: 16),
          // Top 3 podium
          if (topContributors.length >= 3) _buildPodium(),
          const SizedBox(height: 16),
          // Rest of the list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: topContributors.length > 3 ? topContributors.length - 3 : 0,
              itemBuilder: (context, index) {
                final contributor = topContributors[index + 3];
                return _ContributorCard(
                  rank: index + 4,
                  name: contributor['name'] as String,
                  avatar: contributor['avatar'] as String,
                  contribution: contributor['contribution'] as int,
                  level: (contributor['level'] as int?) ?? 1,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _PeriodTab(label: 'Daily', isSelected: period == 'daily'),
          _PeriodTab(label: 'Weekly', isSelected: period == 'weekly'),
          _PeriodTab(label: 'Monthly', isSelected: period == 'monthly'),
          _PeriodTab(label: 'All Time', isSelected: period == 'all'),
        ],
      ),
    );
  }

  Widget _buildPodium() {
    final first = topContributors.isNotEmpty ? topContributors[0] : null;
    final second = topContributors.length > 1 ? topContributors[1] : null;
    final third = topContributors.length > 2 ? topContributors[2] : null;

    return Container(
      height: 200,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 2nd place
          if (second != null)
            Expanded(
              child: _PodiumCard(
                rank: 2,
                name: second['name'] as String,
                avatar: second['avatar'] as String,
                contribution: second['contribution'] as int,
                height: 140,
                color: Colors.grey.shade400,
              ),
            ),
          const SizedBox(width: 8),
          // 1st place
          if (first != null)
            Expanded(
              child: _PodiumCard(
                rank: 1,
                name: first['name'] as String,
                avatar: first['avatar'] as String,
                contribution: first['contribution'] as int,
                height: 180,
                color: AppColors.vipGold,
              ),
            ),
          const SizedBox(width: 8),
          // 3rd place
          if (third != null)
            Expanded(
              child: _PodiumCard(
                rank: 3,
                name: third['name'] as String,
                avatar: third['avatar'] as String,
                contribution: third['contribution'] as int,
                height: 120,
                color: Colors.brown.shade400,
              ),
            ),
        ],
      ),
    );
  }
}

class _PeriodTab extends StatelessWidget {
  final String label;
  final bool isSelected;

  const _PeriodTab({required this.label, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.primaryGradient : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white54,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _PodiumCard extends StatelessWidget {
  final int rank;
  final String name;
  final String avatar;
  final int contribution;
  final double height;
  final Color color;

  const _PodiumCard({
    required this.rank,
    required this.name,
    required this.avatar,
    required this.contribution,
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Crown for 1st place
        if (rank == 1)
          const Icon(Icons.emoji_events, color: AppColors.vipGold, size: 32)
        else
          const SizedBox(height: 32),
        const SizedBox(height: 4),
        // Avatar
        UserAvatar(
          url: avatar,
          size: rank == 1 ? 56 : 48,
        ),
        const SizedBox(height: 8),
        // Name
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        // Contribution
        Text(
          _formatNumber(contribution),
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        // Podium
        Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.6)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Center(
            child: Text(
              '$rank',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}

class _ContributorCard extends StatelessWidget {
  final int rank;
  final String name;
  final String avatar;
  final int contribution;
  final int level;

  const _ContributorCard({
    required this.rank,
    required this.name,
    required this.avatar,
    required this.contribution,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Rank
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Colors.white12,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Avatar
          UserAvatar(url: avatar, size: 44),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'LV$level',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.monetization_on, color: AppColors.vipGold, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      _formatNumber(contribution),
                      style: const TextStyle(
                        color: AppColors.vipGold,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Action
          const Icon(Icons.chevron_right, color: Colors.white54),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}

/// Mini contribution widget - shows in live room
class MiniContributionWidget extends StatelessWidget {
  final List<Map<String, dynamic>> topThree;
  final VoidCallback onTap;

  const MiniContributionWidget({
    super.key,
    required this.topThree,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.vipGold.withValues(alpha: 0.3), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, color: AppColors.vipGold, size: 18),
            const SizedBox(width: 6),
            ...topThree.take(3).map((contributor) {
              return Padding(
                padding: const EdgeInsets.only(left: 2),
                child: UserAvatar(
                  url: contributor['avatar'] as String,
                  size: 24,
                ),
              );
            }),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, color: Colors.white70, size: 16),
          ],
        ),
      ),
    );
  }
}




