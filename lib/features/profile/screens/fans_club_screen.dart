import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/animated_badge.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

class FansClubScreen extends StatelessWidget {
  const FansClubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Fans Club'),
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            tabs: [
              Tab(text: '🛡️ Guardians'),
              Tab(text: '💎 Top Fans'),
              Tab(text: '👥 All Fans'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _GuardiansTab(),
            _TopFansTab(),
            _AllFansTab(),
          ],
        ),
      ),
    );
  }
}

// ── Guardians Tab ─────────────────────────────────────────────────────────────

class _GuardiansTab extends StatelessWidget {
  const _GuardiansTab();

  static final List<Map<String, dynamic>> _guardians = [
    {
      'user': MockData.users[1],
      'tier': 'Diamond',
      'contribution': 45000,
      'since': '3 months',
    },
    {
      'user': MockData.users[2],
      'tier': 'Gold',
      'contribution': 28000,
      'since': '2 months',
    },
    {
      'user': MockData.users[3],
      'tier': 'Silver',
      'contribution': 12000,
      'since': '1 month',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Guardian benefits banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0080FF), Color(0xFFB9F2FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            children: [
              Text(
                '👑 Guardian Benefits',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Exclusive badge • Special entry animation\nPriority in chat • Monthly rewards',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Current Guardians',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ..._guardians.map((g) => _GuardianCard(data: g)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Become a Guardian',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Send gifts to become a guardian and unlock exclusive privileges!',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 12),
              const _TierRow(
                '💎 Diamond Guardian',
                '50,000+ coins/month',
                Color(0xFFB9F2FF),
              ),
              const _TierRow(
                '🥇 Gold Guardian',
                '20,000+ coins/month',
                AppColors.rankGold,
              ),
              const _TierRow(
                '🥈 Silver Guardian',
                '5,000+ coins/month',
                AppColors.rankSilver,
              ),
              const SizedBox(height: 12),
              // FIX: added actionable CTA to navigate to guardian screen
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.guardian),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Text(
                      'View Guardian Tiers →',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GuardianCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _GuardianCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final user = data['user'] as UserModel;
    final tier = data['tier'] as String;
    final tierColor = tier == 'Diamond'
        ? const Color(0xFFB9F2FF)
        : tier == 'Gold'
            ? AppColors.rankGold
            : AppColors.rankSilver;

    return GestureDetector(
      // FIX: tapping a guardian card now navigates to their profile
      onTap: () =>
          Get.toNamed(AppRoutes.userProfile, arguments: {'userId': user.uid}),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tierColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: tierColor.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            UserAvatar(url: user.avatar, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Guardian for ${data['since']}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                GuardianBadge(tier: tier),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: AppColors.coinGold,
                      size: 12,
                    ),
                    Text(
                      ' ${_fmt(data['contribution'] as int)}',
                      style: const TextStyle(
                        color: AppColors.coinGold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K';
    return n.toString();
  }
}

class _TierRow extends StatelessWidget {
  final String tier, requirement;
  final Color color;
  const _TierRow(this.tier, this.requirement, this.color);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              tier,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const Spacer(),
            Text(
              requirement,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
}

// ── Top Fans Tab ──────────────────────────────────────────────────────────────

class _TopFansTab extends StatelessWidget {
  const _TopFansTab();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: MockData.users.length,
      itemBuilder: (context, index) {
        final user = MockData.users[index];
        // FIX: tapping a top-fan row navigates to their profile
        return InkWell(
          onTap: () => Get.toNamed(
            AppRoutes.userProfile,
            arguments: {'userId': user.uid},
          ),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                // Rank badge
                SizedBox(
                  width: 48,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      UserAvatar(
                          url: user.avatar, size: 46, isOnline: user.isOnline),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: index == 0
                                ? AppColors.rankGold
                                : index == 1
                                    ? AppColors.rankSilver
                                    : AppColors.rankBronze,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.background, width: 1.5),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Fan Level ${user.level ~/ 3 + 1}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on_rounded,
                        color: AppColors.coinGold, size: 14),
                    Text(
                      ' ${_fmt(user.totalGiftsSent)}',
                      style: const TextStyle(
                        color: AppColors.coinGold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ── All Fans Tab ──────────────────────────────────────────────────────────────

class _AllFansTab extends StatelessWidget {
  const _AllFansTab();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.8,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: MockData.users.length * 3,
      itemBuilder: (context, index) {
        final user = MockData.users[index % MockData.users.length];
        // FIX: tapping a fan avatar navigates to their profile
        return GestureDetector(
          onTap: () => Get.toNamed(
            AppRoutes.userProfile,
            arguments: {'userId': user.uid},
          ),
          child: Column(
            children: [
              UserAvatar(url: user.avatar, size: 56, isOnline: user.isOnline),
              const SizedBox(height: 4),
              Text(
                user.displayName.split(' ').first,
                style: const TextStyle(color: AppColors.white, fontSize: 10),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}
