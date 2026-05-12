import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';
import 'package:sashlive/features/wallet/controllers/wallet_controller.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WalletController>();
    final auth = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Wallet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Get.toNamed(AppRoutes.transactions),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main balance card
            _MainBalanceCard(controller: controller),
            const SizedBox(height: 16),

            // Points to USD card (SashLive-style)
            Obx(() {
              final user = auth.currentUser.value;
              if (user == null || !user.isHost) return const SizedBox();
              return Column(
                children: [
                  _EarningsCard(controller: controller),
                  const SizedBox(height: 16),
                ],
              );
            }),

            // Quick actions
            const Text(
              'Quick Actions',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              childAspectRatio: 0.9,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                _QuickAction(
                  icon: Icons.add_circle_rounded,
                  label: 'Buy SashCoins',
                  color: AppColors.coinGold,
                  onTap: () => Get.toNamed(AppRoutes.buyCoins),
                ),
                _QuickAction(
                  icon: Icons.swap_horiz_rounded,
                  label: 'Trade',
                  color: AppColors.primary,
                  onTap: () => Get.toNamed(AppRoutes.coinTrading),
                ),
                _QuickAction(
                  icon: Icons.account_balance_rounded,
                  label: 'Withdraw',
                  color: AppColors.success,
                  onTap: () => Get.toNamed(AppRoutes.withdrawal),
                ),
                _QuickAction(
                  icon: Icons.card_giftcard_rounded,
                  label: 'Gifts',
                  color: AppColors.giftPink,
                  onTap: () => Get.toNamed(AppRoutes.giftHistory),
                ),
                _QuickAction(
                  icon: Icons.people_rounded,
                  label: 'Invite',
                  color: AppColors.secondary,
                  onTap: () => Get.toNamed(AppRoutes.invite),
                ),
                _QuickAction(
                  icon: Icons.emoji_events_rounded,
                  label: 'Ranking',
                  color: AppColors.rankGold,
                  onTap: () => Get.toNamed(AppRoutes.ranking),
                ),
                _QuickAction(
                  icon: Icons.workspace_premium,
                  label: 'VIP',
                  color: AppColors.vipGold,
                  onTap: () => Get.toNamed(AppRoutes.nobility),
                ),
                _QuickAction(
                  icon: Icons.monetization_on_rounded,
                  label: 'Earnings',
                  color: AppColors.pkBlue,
                  onTap: () => Get.toNamed(AppRoutes.hostEarnings),
                ),
                _QuickAction(
                  icon: Icons.stars_rounded,
                  label: 'Earn Free',
                  color: AppColors.success,
                  onTap: () => Get.toNamed(AppRoutes.earnCoins),
                ),
                _QuickAction(
                  icon: Icons.swap_horiz_rounded,
                  label: 'SC Seller',
                  color: AppColors.info,
                  onTap: () => Get.toNamed(AppRoutes.coinSeller),
                ),
                _QuickAction(
                  icon: Icons.local_offer_rounded,
                  label: 'Recharge',
                  color: AppColors.secondary,
                  onTap: () => Get.toNamed(AppRoutes.rechargeCenter),
                ),
                _QuickAction(
                  icon: Icons.swap_horiz_rounded,
                  label: 'P2P Trade',
                  color: AppColors.info,
                  onTap: () => Get.toNamed(AppRoutes.p2pTrading),
                ),
                _QuickAction(
                  icon: Icons.currency_exchange_rounded,
                  label: 'Exchange',
                  color: AppColors.coinGold,
                  onTap: () => Get.toNamed(AppRoutes.coinExchange),
                ),
                _QuickAction(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Gift Streak',
                  color: AppColors.error,
                  onTap: () => Get.toNamed(AppRoutes.giftStreak),
                ),
                _QuickAction(
                  icon: Icons.security_rounded,
                  label: 'Security',
                  color: AppColors.primary,
                  onTap: () => Get.toNamed(AppRoutes.walletSecurity),
                ),
                _QuickAction(
                  icon: Icons.card_giftcard_rounded,
                  label: 'Gift Catalog',
                  color: AppColors.giftPink,
                  onTap: () => Get.toNamed(AppRoutes.giftCatalog),
                ),
                _QuickAction(
                  icon: Icons.history_rounded,
                  label: 'SC History',
                  color: AppColors.coinGold,
                  onTap: () => Get.toNamed(AppRoutes.coinHistory),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Coin packages promo
            _CoinPromo(),
            const SizedBox(height: 24),

            // Recent transactions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Transactions',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () => Get.toNamed(AppRoutes.transactions),
                  child: const Text(
                    'See All',
                    style: TextStyle(color: AppColors.primary, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Obx(
              () => controller.transactions.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No transactions yet',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    )
                  : Column(
                      children: controller.transactions
                          .take(5)
                          .map((tx) => _TransactionItem(tx: tx))
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MainBalanceCard extends StatelessWidget {
  final WalletController controller;
  const _MainBalanceCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'My Balance',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: AppColors.coinGold,
                            size: 28,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _fmt(controller.coins.value),
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'SashCoins',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Get.toNamed(AppRoutes.buyCoins),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.add_rounded, color: Colors.black, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Top Up',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white12),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Obx(
                  () => _BalanceStat(
                    icon: Icons.diamond_rounded,
                    label: 'Diamonds',
                    value: _fmt(controller.diamonds.value),
                    color: AppColors.diamondBlue,
                  ),
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white12),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Get.toNamed(AppRoutes.withdrawal),
                    borderRadius: BorderRadius.circular(12),
                    child: const _BalanceStat(
                      icon: Icons.account_balance_rounded,
                      label: 'Withdraw',
                      value: 'Available',
                      color: AppColors.success,
                    ),
                  ),
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white12),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Get.toNamed(AppRoutes.transactions),
                    borderRadius: BorderRadius.circular(12),
                    child: const _BalanceStat(
                      icon: Icons.history_rounded,
                      label: 'History',
                      value: 'View All',
                      color: AppColors.info,
                    ),
                  ),
                ),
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

class _BalanceStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _BalanceStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 10),
        ),
      ],
    );
  }
}

class _EarningsCard extends StatelessWidget {
  final WalletController controller;
  const _EarningsCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.hostEarnings),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            children: [
              Icon(Icons.monetization_on_rounded, color: Colors.white, size: 36),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Host Earnings',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '10,000 SashCoins = \$1 USD • 70% payout',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white70,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoinPromo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.buyCoins),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.goldGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Text('💰', style: TextStyle(fontSize: 40)),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Buy SashCoins & Save!',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Get up to 50% bonus on select packages',
                      style: TextStyle(color: Colors.black87, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Shop',
                  style: TextStyle(
                    color: AppColors.coinGold,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TransactionItem extends StatelessWidget {
  final Map<String, dynamic> tx;
  const _TransactionItem({required this.tx});

  @override
  Widget build(BuildContext context) {
    final amount = tx['amount'] as int? ?? 0;
    final isPositive = amount > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isPositive
                  ? AppColors.success.withValues(alpha: 0.15)
                  : AppColors.error.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPositive
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              color: isPositive ? AppColors.success : AppColors.error,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx['description'] as String? ?? '',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  tx['type'] as String? ?? '',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isPositive ? '+' : '-'}$amount',
            style: TextStyle(
              color: isPositive ? AppColors.success : AppColors.error,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
