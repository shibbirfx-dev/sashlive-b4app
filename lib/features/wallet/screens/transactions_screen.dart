import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/wallet_controller.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WalletController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Transaction History')),
      body: Obx(() => controller.transactions.isEmpty
          ? const Center(child: Text('No transactions yet', style: TextStyle(color: AppColors.textSecondary)))
          : ListView.separated(
              itemCount: controller.transactions.length,
              separatorBuilder: (_, __) => const Divider(color: AppColors.divider, height: 1),
              itemBuilder: (context, index) {
                final tx = controller.transactions[index];
                final isPositive = (tx['amount'] as int? ?? 0) > 0;
                return ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isPositive ? AppColors.success.withValues(alpha: 0.2) : AppColors.error.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getIcon(tx['type'] as String? ?? ''),
                      color: isPositive ? AppColors.success : AppColors.error,
                      size: 20,
                    ),
                  ),
                  title: Text(tx['description'] as String? ?? '', style: const TextStyle(color: AppColors.white, fontSize: 14)),
                  subtitle: Text(tx['type'] as String? ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  trailing: Text(
                    '${isPositive ? '+' : '-'}${tx['amount']}',
                    style: TextStyle(color: isPositive ? AppColors.success : AppColors.error, fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                );
              },
            ),),
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'purchase': return Icons.shopping_cart_rounded;
      case 'gift': return Icons.card_giftcard_rounded;
      case 'trade': return Icons.swap_horiz_rounded;
      case 'withdrawal': return Icons.account_balance_rounded;
      case 'reward': return Icons.emoji_events_rounded;
      default: return Icons.monetization_on_rounded;
    }
  }
}


