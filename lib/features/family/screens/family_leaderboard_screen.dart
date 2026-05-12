import 'package:flutter/material.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/family_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

/// Family Leaderboard Screen — Rankings of families
class FamilyLeaderboardScreen extends StatefulWidget {
  const FamilyLeaderboardScreen({super.key});

  @override
  State<FamilyLeaderboardScreen> createState() =>
      _FamilyLeaderboardScreenState();
}

class _FamilyLeaderboardScreenState extends State<FamilyLeaderboardScreen> {
  int _selectedPeriod = 0;
  final _periods = ['This Week', 'This Month', 'All Time'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Family Rankings',
            style:
                TextStyle(fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: _showInfo,
          ),
        ],
      ),
      body: Column(
        children: [
          // Period selector
          Container(
            height: 48,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _periods.length,
              itemBuilder: (context, i) {
                final sel = i == _selectedPeriod;
                return GestureDetector(
                  onTap: () => setState(() => _selectedPeriod = i),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.primaryGradient : null,
                      color: sel ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: sel ? Colors.transparent : AppColors.border,
                      ),
                      boxShadow: sel
                          ? [
                              BoxShadow(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.3),
                                  blurRadius: 8)
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        _periods[i],
                        style: TextStyle(
                          color: sel ? Colors.white : AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Top 3 podium
          _buildPodium(),

          // Full list
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                physics: const BouncingScrollPhysics(),
                itemCount: MockData.families.length + 5,
                itemBuilder: (context, index) {
                  final rank = index + 4;
                  final family =
                      MockData.families[index % MockData.families.length];
                  return _FamilyRankRow(rank: rank, family: family);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodium() {
    final families = MockData.families;
    return Container(
      height: 240,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd
          _PodiumItem(
            family: families.length > 1 ? families[1] : families[0],
            rank: 2,
            height: 100,
            color: const Color(0xFFC0C0C0),
          ),
          const SizedBox(width: 12),
          // 1st
          _PodiumItem(
            family: families[0],
            rank: 1,
            height: 130,
            color: const Color(0xFFFFD700),
          ),
          const SizedBox(width: 12),
          // 3rd
          _PodiumItem(
            family: families.length > 2 ? families[2] : families[0],
            rank: 3,
            height: 80,
            color: const Color(0xFFCD7F32),
          ),
        ],
      ),
    );
  }

  void _showInfo() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Family Rankings',
          style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins'),
        ),
        content: const Text(
          'Families are ranked by total coins earned from gifts.\n\n'
          '• Weekly: Coins earned this week\n'
          '• Monthly: Coins earned this month\n'
          '• All Time: Total coins ever earned\n\n'
          'Top families win exclusive rewards and badges!',
          style: TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
              fontFamily: 'Poppins'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it',
                style: TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final FamilyModel family;
  final int rank;
  final double height;
  final Color color;
  const _PodiumItem({
    required this.family,
    required this.rank,
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isFirst = rank == 1;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isFirst ? AppColors.liveGradient : null,
                color: isFirst ? null : color.withValues(alpha: 0.5),
              ),
              child: UserAvatar(
                  url: family.logoUrl ?? '', size: isFirst ? 64 : 52),
            ),
            Positioned(
              top: -10,
              child: Text(
                  isFirst
                      ? '👑'
                      : rank == 2
                          ? '🥈'
                          : '🥉',
                  style: TextStyle(fontSize: isFirst ? 24 : 18)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 80,
          child: Text(
            family.name,
            style: const TextStyle(
                color: AppColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins'),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: isFirst ? 90 : 80,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.8),
                color.withValues(alpha: 0.1)
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            border: Border(top: BorderSide(color: color, width: 2)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('#$rank',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: isFirst ? 28 : 22,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins')),
            ],
          ),
        ),
      ],
    );
  }
}

class _FamilyRankRow extends StatelessWidget {
  final int rank;
  final FamilyModel family;
  const _FamilyRankRow({required this.rank, required this.family});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '$rank',
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  fontFamily: 'Poppins'),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 12),
          UserAvatar(url: family.logoUrl ?? '', size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(family.name,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        fontFamily: 'Poppins')),
                Text(
                  'Lv.${family.level} • ${family.memberCount} members',
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontFamily: 'Poppins'),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFFFFD700),
                    size: 14,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _fmt(family.weeklyCoins),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        fontFamily: 'Poppins'),
                  ),
                ],
              ),
              const Text(
                'this week',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins'),
              ),
            ],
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
