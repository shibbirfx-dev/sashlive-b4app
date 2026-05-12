import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

/// Contribution Board - shows top gift senders in the live room.
/// Appears as a bottom sheet when the host or viewer taps the leaderboard icon.
class ContributionBoard extends StatelessWidget {
  const ContributionBoard({super.key});

  static final _contributors = [
    {
      'rank': 1,
      'name': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'coins': 45000,
      'gifts': 89,
      'badge': '??',
    },
    {
      'rank': 2,
      'name': 'Alex Gamer',
      'avatar': 'https://i.pravatar.cc/150?img=8',
      'coins': 28000,
      'gifts': 56,
      'badge': '??',
    },
    {
      'rank': 3,
      'name': 'Sofia',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'coins': 15000,
      'gifts': 34,
      'badge': '??',
    },
    {
      'rank': 4,
      'name': 'Kai',
      'avatar': 'https://i.pravatar.cc/150?img=12',
      'coins': 8000,
      'gifts': 18,
      'badge': '',
    },
    {
      'rank': 5,
      'name': 'User123',
      'avatar': 'https://i.pravatar.cc/150?img=15',
      'coins': 3500,
      'gifts': 9,
      'badge': '',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                ShaderMask(
                  shaderCallback: (b) => AppColors.goldGradient.createShader(b),
                  child: const Text(
                    '?? Contribution Board',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Semantics(
                  label: 'Close',
                  button: true,
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.grey,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Top 3 podium
          _Podium(contributors: _contributors.take(3).toList()),
          const SizedBox(height: 16),
          // Rest of the list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _contributors.length - 3,
              itemBuilder: (_, i) {
                final c = _contributors[i + 3];
                return _ContributorTile(contributor: c);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  final List<Map<String, dynamic>> contributors;
  const _Podium({required this.contributors});

  @override
  Widget build(BuildContext context) {
    if (contributors.length < 3) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd place
          _PodiumItem(
            contributor: contributors[1],
            height: 80,
            color: AppColors.rankSilver,
          ),
          // 1st place
          _PodiumItem(
            contributor: contributors[0],
            height: 110,
            color: AppColors.rankGold,
            isFirst: true,
          ),
          // 3rd place
          _PodiumItem(
            contributor: contributors[2],
            height: 60,
            color: AppColors.rankBronze,
          ),
        ],
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final Map<String, dynamic> contributor;
  final double height;
  final Color color;
  final bool isFirst;
  const _PodiumItem({
    required this.contributor,
    required this.height,
    required this.color,
    this.isFirst = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isFirst) const Text('👑', style: TextStyle(fontSize: 20)),
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            UserAvatar(
              url: contributor['avatar'] as String,
              size: isFirst ? 60 : 48,
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 1.5),
              ),
              child: Center(
                child: Text(
                  '${contributor['rank']}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          contributor['name'] as String,
          style: TextStyle(
            color: AppColors.white,
            fontSize: isFirst ? 12 : 10,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.monetization_on_rounded,
              color: AppColors.coinGold,
              size: 11,
            ),
            const SizedBox(width: 2),
            Text(
              _fmt(contributor['coins'] as int),
              style: const TextStyle(
                color: AppColors.coinGold,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: 60,
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.3),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Center(
            child: Text(
              '${contributor['rank']}',
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ContributorTile extends StatelessWidget {
  final Map<String, dynamic> contributor;
  const _ContributorTile({required this.contributor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${contributor['rank']}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          UserAvatar(url: contributor['avatar'] as String, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contributor['name'] as String,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${contributor['gifts']} gifts sent',
                  style: const TextStyle(
                    color: AppColors.grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: AppColors.coinGold,
                size: 14,
              ),
              const SizedBox(width: 3),
              Text(
                _fmt(contributor['coins'] as int),
                style: const TextStyle(
                  color: AppColors.coinGold,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _fmt(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return n.toString();
}
