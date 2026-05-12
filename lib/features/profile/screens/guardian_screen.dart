import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

class GuardianScreen extends StatelessWidget {
  const GuardianScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final host = MockData.users[1]; // Luna Star as example host
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Guardian')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Host card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0080FF), Color(0xFFB9F2FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  UserAvatar(url: host.avatar, size: 64, isLive: host.isLive),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          host.displayName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${_fmt(host.followers)} followers',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        // FIX: replaced broken ?? placeholder with real emoji
                        const Text(
                          '💎 Diamond Guardian',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Guardian Tiers',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // FIX: replaced broken ?? placeholders with real emojis
            const _GuardianTierCard(
              tier: '💎 Diamond Guardian',
              requirement: '50,000 coins/month',
              color: Color(0xFFB9F2FF),
              benefits: [
                'Exclusive Diamond badge',
                'Special entry animation',
                'Priority in chat',
                'Guardian-only chat room',
                'Monthly 5000 coin reward',
              ],
              price: 50000,
            ),
            const SizedBox(height: 10),
            const _GuardianTierCard(
              tier: '🥇 Gold Guardian',
              requirement: '20,000 coins/month',
              color: AppColors.rankGold,
              benefits: [
                'Gold badge',
                'Entry animation',
                'Priority in chat',
                '2000 coin reward',
              ],
              price: 20000,
            ),
            const SizedBox(height: 10),
            const _GuardianTierCard(
              tier: '🥈 Silver Guardian',
              requirement: '5,000 coins/month',
              color: AppColors.rankSilver,
              benefits: [
                'Silver badge',
                'Special chat bubble',
                '500 coin reward',
              ],
              price: 5000,
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _GuardianTierCard extends StatelessWidget {
  final String tier, requirement;
  final Color color;
  final List<String> benefits;
  final int price;

  const _GuardianTierCard({
    required this.tier,
    required this.requirement,
    required this.color,
    required this.benefits,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  tier,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                requirement,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...benefits.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: color, size: 14),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      b,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GradientButton(
            text: 'Become Guardian ($price coins)',
            onPressed: () => Get.snackbar(
              'Guardian',
              'Guardian feature coming soon!',
              backgroundColor: AppColors.surface,
              colorText: AppColors.white,
              snackPosition: SnackPosition.BOTTOM,
            ),
            gradient:
                LinearGradient(colors: [color, color.withValues(alpha: 0.6)]),
            height: 42,
          ),
        ],
      ),
    );
  }
}
