import 'package:flutter/material.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  final List<Map<String, dynamic>> _referrals = const [
    {
      'name': 'User_A1B2',
      'avatar': 'https://i.pravatar.cc/150?img=20',
      'joined': '2 days ago',
      'earned': 100,
      'status': 'active',
    },
    {
      'name': 'User_C3D4',
      'avatar': 'https://i.pravatar.cc/150?img=21',
      'joined': '5 days ago',
      'earned': 100,
      'status': 'active',
    },
    {
      'name': 'User_E5F6',
      'avatar': 'https://i.pravatar.cc/150?img=22',
      'joined': '1 week ago',
      'earned': 100,
      'status': 'active',
    },
    {
      'name': 'User_G7H8',
      'avatar': 'https://i.pravatar.cc/150?img=23',
      'joined': '2 weeks ago',
      'earned': 100,
      'status': 'inactive',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final totalEarned =
        _referrals.fold<int>(0, (sum, r) => sum + (r['earned'] as int));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Invite Earnings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Total earnings card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),),
              child: Column(
                children: [
                  const Text('Total Earned from Invites',
                      style: TextStyle(color: Colors.white70, fontSize: 14),),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.monetization_on_rounded,
                          color: AppColors.coinGold, size: 32,),
                      const SizedBox(width: 8),
                      Text('$totalEarned',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.w900,),),
                      const Text(' coins',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 16),),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _InviteStat('${_referrals.length}', 'Total Invites'),
                      _InviteStat(
                          '${_referrals.where((r) => r['status'] == 'active').length}',
                          'Active',),
                      const _InviteStat('100', 'Coins/Invite'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // How it works
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('How It Works',
                      style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,),),
                  SizedBox(height: 12),
                  _HowStep('1', 'Share your invite link or code with friends'),
                  _HowStep(
                      '2', 'Friend downloads and registers with your code',),
                  _HowStep('3', 'You earn 100 coins instantly!'),
                  _HowStep('4', 'Earn 10% of their first purchase'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Referral list
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('My Referrals',
                    style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,),),
                Text('${_referrals.length} total',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13,),),
              ],
            ),
            const SizedBox(height: 12),
            ..._referrals.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),),
                  child: Row(
                    children: [
                      UserAvatar(url: r['avatar'] as String, size: 42),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r['name'] as String,
                                style: const TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w600,),),
                            Text('Joined ${r['joined']}',
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,),),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(children: [
                            const Icon(Icons.monetization_on_rounded,
                                color: AppColors.coinGold, size: 14,),
                            Text(' +${r['earned']}',
                                style: const TextStyle(
                                    color: AppColors.coinGold,
                                    fontWeight: FontWeight.w700,),),
                          ],),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2,),
                            decoration: BoxDecoration(
                              color: r['status'] == 'active'
                                  ? AppColors.success.withValues(alpha: 0.15)
                                  : AppColors.grey.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(r['status'] as String,
                                style: TextStyle(
                                    color: r['status'] == 'active'
                                        ? AppColors.success
                                        : AppColors.grey,
                                    fontSize: 10,),),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),),
          ],
        ),
      ),
    );
  }
}

class _InviteStat extends StatelessWidget {
  final String value, label;
  const _InviteStat(this.value, this.label);
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,),),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 11),),
        ],
      );
}

class _HowStep extends StatelessWidget {
  final String step, text;
  const _HowStep(this.step, this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient, shape: BoxShape.circle,),
              child: Center(
                  child: Text(step,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,),),),
            ),
            const SizedBox(width: 10),
            Expanded(
                child: Text(text,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13,),),),
          ],
        ),
      );
}



