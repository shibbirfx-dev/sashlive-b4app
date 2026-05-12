import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/wallet_controller.dart';

class RechargeScreen extends GetView<WalletController> {
  const RechargeScreen({super.key});

  static const List<Map<String, dynamic>> _diamondPacks = [
    {'amount': 10, 'price': '9.99', 'bonus': null, 'popular': false},
    {'amount': 50, 'price': '49.99', 'bonus': 5, 'popular': true},
    {'amount': 100, 'price': '99.99', 'bonus': 15, 'popular': false},
    {'amount': 500, 'price': '499.99', 'bonus': 100, 'popular': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Recharge SashCoins'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Current balance
          Obx(
            () => Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'Current Balance',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.monetization_on,
                        color: AppColors.coinGold,
                        size: 32,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${controller.coins.value}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.diamond,
                        color: AppColors.diamondBlue,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${controller.diamonds.value}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Coin packages
          const Text(
            'SashCoin Packages',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemCount: WalletController.coinPacks.length,
            itemBuilder: (context, index) {
              final package = WalletController.coinPacks[index];
              return _buildPackageCard(package);
            },
          ),
          const SizedBox(height: 24),
          // Diamond packages
          const Text(
            'Diamond Packages',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemCount: _diamondPacks.length,
            itemBuilder: (context, index) {
              final package = _diamondPacks[index];
              return _buildPackageCard(package, isDiamond: true);
            },
          ),
          const SizedBox(height: 24),
          // Payment methods
          const Text(
            'Payment Methods',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildPaymentMethod('Credit/Debit Card', Icons.credit_card),
          _buildPaymentMethod('PayPal', Icons.paypal),
          _buildPaymentMethod('Google Pay', Icons.payment),
          _buildPaymentMethod('Apple Pay', Icons.apple),
          _buildPaymentMethod('Bank Transfer', Icons.account_balance),
        ],
      ),
    );
  }

  Widget _buildPackageCard(
    Map<String, dynamic> package, {
    bool isDiamond = false,
  }) {
    final isPopular = package['popular'] as bool? ?? false;

    return GestureDetector(
      onTap: () => controller.purchaseCoins(package),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDiamond
                    ? [
                        AppColors.diamondBlue.withValues(alpha: 0.3),
                        AppColors.diamondBlue.withValues(alpha: 0.1),
                      ]
                    : [
                        AppColors.coinGold.withValues(alpha: 0.3),
                        AppColors.coinGold.withValues(alpha: 0.1),
                      ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isPopular
                    ? AppColors.primary
                    : (isDiamond ? AppColors.diamondBlue : AppColors.coinGold)
                        .withValues(alpha: 0.5),
                width: isPopular ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isDiamond ? Icons.diamond : Icons.monetization_on,
                  color: isDiamond ? AppColors.diamondBlue : AppColors.coinGold,
                  size: 48,
                ),
                const SizedBox(height: 8),
                Text(
                  '${package['amount']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (package['bonus'] != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '+${package['bonus']} Bonus',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  '\$${package['price']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (isPopular)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'POPULAR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethod(String name, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 32),
          const SizedBox(width: 16),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
