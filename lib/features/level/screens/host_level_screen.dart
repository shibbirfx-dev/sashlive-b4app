import 'package:flutter/material.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// SashLive-style Host Level / Star System Screen
class HostLevelScreen extends StatelessWidget {
  const HostLevelScreen({super.key});

  static const _levels = [
    {
      'level': 1,
      'name': 'Newcomer',
      'emoji': '🌱',
      'giftsRequired': 0,
      'color': 0xFF888888,
    },
    {
      'level': 2,
      'name': 'Rising',
      'emoji': '📈',
      'giftsRequired': 100,
      'color': 0xFF4CAF50,
    },
    {
      'level': 3,
      'name': 'Popular',
      'emoji': '🔥',
      'giftsRequired': 500,
      'color': 0xFF2196F3,
    },
    {
      'level': 4,
      'name': 'Star',
      'emoji': '⭐',
      'giftsRequired': 2000,
      'color': 0xFF9C27B0,
    },
    {
      'level': 5,
      'name': 'Super Star',
      'emoji': '🌟',
      'giftsRequired': 8000,
      'color': 0xFFFF8C42,
    },
    {
      'level': 6,
      'name': 'Legend',
      'emoji': '👑',
      'giftsRequired': 25000,
      'color': 0xFFFFD700,
    },
    {
      'level': 7,
      'name': 'Elite',
      'emoji': '💎',
      'giftsRequired': 80000,
      'color': 0xFF00BFFF,
    },
    {
      'level': 8,
      'name': 'Master',
      'emoji': '🏅',
      'giftsRequired': 200000,
      'color': 0xFFFF4D8D,
    },
    {
      'level': 9,
      'name': 'Grand Master',
      'emoji': '🏆',
      'giftsRequired': 500000,
      'color': 0xFF6A11CB,
    },
    {
      'level': 10,
      'name': 'Icon',
      'emoji': '🌌',
      'giftsRequired': 1000000,
      'color': 0xFFFF0844,
    },
  ];

  static const _levelBenefits = {
    1: ['Basic profile badge', 'Standard gift animations'],
    2: ['Rising star badge', 'Priority in search results'],
    3: ['Popular badge', 'Custom room theme unlock'],
    4: ['Star badge + frame', 'Entry animation unlock', 'Gift discount 5%'],
    5: [
      'Super Star badge',
      'Exclusive entry animation',
      'Gift discount 10%',
      'Priority support',
    ],
    6: [
      'Legend badge + frame',
      'Legendary entry animation',
      'Gift discount 15%',
      'Exclusive events',
    ],
    7: [
      'Elite badge',
      'Elite entry animation',
      'Gift discount 20%',
      'Dedicated manager',
    ],
    8: [
      'Master badge + crown',
      'Master entry animation',
      'Gift discount 25%',
      'Revenue boost 5%',
    ],
    9: [
      'Grand Master title',
      'Exclusive grand animation',
      'Gift discount 30%',
      'Revenue boost 10%',
    ],
    10: [
      'Icon status',
      'Legendary icon animation',
      'Gift discount 40%',
      'Revenue boost 15%',
      'Custom features',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final user = MockData.currentUser;
    final currentGifts = user.totalGiftsReceived;
    final currentLevelIdx = _getCurrentLevelIndex(currentGifts);
    final currentLevel = _levels[currentLevelIdx];
    final nextLevel = currentLevelIdx < _levels.length - 1
        ? _levels[currentLevelIdx + 1]
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.background,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(currentLevel['color'] as int)
                          .withValues(alpha: 0.8),
                      Color(currentLevel['color'] as int)
                          .withValues(alpha: 0.3),
                      AppColors.background,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Text(currentLevel['emoji'] as String,
                          style: const TextStyle(fontSize: 52),),
                      const SizedBox(height: 8),
                      Text(currentLevel['name'] as String,
                          style: TextStyle(
                              color: Color(currentLevel['color'] as int),
                              fontSize: 24,
                              fontWeight: FontWeight.w900,),),
                      Text('Host Level ${currentLevel['level']}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13,),),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Current progress card
          SliverToBoxAdapter(
            child: _buildProgressCard(currentLevel, nextLevel, currentGifts),
          ),

          // Benefits
          SliverToBoxAdapter(
            child: _buildBenefitsCard(currentLevel),
          ),

          // All levels
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text('All Levels',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,),),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => _buildLevelRow(_levels[i], currentGifts),
              childCount: _levels.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  int _getCurrentLevelIndex(int gifts) {
    for (int i = _levels.length - 1; i >= 0; i--) {
      if (gifts >= (_levels[i]['giftsRequired'] as int)) return i;
    }
    return 0;
  }

  Widget _buildProgressCard(
      Map<String, dynamic> current, Map<String, dynamic>? next, int gifts,) {
    final color = Color(current['color'] as int);
    final nextRequired = next != null ? next['giftsRequired'] as int : null;
    final currentRequired = current['giftsRequired'] as int;
    final progress = nextRequired != null
        ? ((gifts - currentRequired) / (nextRequired - currentRequired))
            .clamp(0.0, 1.0)
        : 1.0;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(current['emoji'] as String,
                  style: const TextStyle(fontSize: 28),),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(current['name'] as String,
                        style: TextStyle(
                            color: color,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,),),
                    Text('${_fmt(gifts)} gifts received',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12,),),
                  ],
                ),
              ),
              if (next != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Next: ${next['name']}',
                        style: const TextStyle(
                            color: AppColors.grey, fontSize: 11,),),
                    Text('${_fmt((nextRequired ?? 0) - gifts)} more',
                        style: const TextStyle(
                            color: AppColors.coinGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,),),
                  ],
                ),
            ],
          ),
          if (next != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_fmt(currentRequired),
                    style:
                        const TextStyle(color: AppColors.grey, fontSize: 10),),
                Text('${(progress * 100).toInt()}%',
                    style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,),),
                Text(_fmt(nextRequired ?? 0),
                    style:
                        const TextStyle(color: AppColors.grey, fontSize: 10),),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBenefitsCard(Map<String, dynamic> level) {
    final benefits = _levelBenefits[level['level'] as int] ?? [];
    final color = Color(level['color'] as int);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Current Benefits',
              style: TextStyle(
                  color: color, fontSize: 14, fontWeight: FontWeight.w800,),),
          const SizedBox(height: 10),
          ...benefits.map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: color, size: 14),
                    const SizedBox(width: 8),
                    Text(b,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12,),),
                  ],
                ),
              ),),
        ],
      ),
    );
  }

  Widget _buildLevelRow(Map<String, dynamic> level, int currentGifts) {
    final color = Color(level['color'] as int);
    final required = level['giftsRequired'] as int;
    final isUnlocked = currentGifts >= required;
    final isCurrent =
        _getCurrentLevelIndex(currentGifts) == (level['level'] as int) - 1;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrent ? color.withValues(alpha: 0.1) : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrent
              ? color
              : isUnlocked
                  ? color.withValues(alpha: 0.3)
                  : AppColors.border,
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Text(level['emoji'] as String, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(level['name'] as String,
                        style: TextStyle(
                            color: isUnlocked ? color : AppColors.grey,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,),),
                    if (isCurrent) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2,),
                        decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(6),),
                        child: const Text('CURRENT',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.w800,),),
                      ),
                    ],
                  ],
                ),
                Text('${_fmt(required)} gifts required',
                    style:
                        const TextStyle(color: AppColors.grey, fontSize: 10),),
              ],
            ),
          ),
          Icon(
            isUnlocked ? Icons.check_circle_rounded : Icons.lock_rounded,
            color: isUnlocked ? color : AppColors.grey,
            size: 20,
          ),
        ],
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

