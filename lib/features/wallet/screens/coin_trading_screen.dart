import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/wallet_controller.dart';

class CoinTradingScreen extends StatefulWidget {
  const CoinTradingScreen({super.key});

  @override
  State<CoinTradingScreen> createState() => _CoinTradingScreenState();
}

class _CoinTradingScreenState extends State<CoinTradingScreen> {
  final _amountController = TextEditingController();
  final _userIdController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WalletController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Coin Trading')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  gradient: AppColors.pkGradient,
                  borderRadius: BorderRadius.circular(16)),
              child: const Row(
                children: [
                  Icon(Icons.swap_horiz_rounded,
                      color: AppColors.white, size: 32),
                  SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('P2P Coin Trading',
                          style: TextStyle(
                              color: AppColors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700)),
                      Text('Trade coins securely with other users',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text('Recipient User ID',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 8),
            TextField(
              controller: _userIdController,
              style: const TextStyle(color: AppColors.white),
              decoration: InputDecoration(
                hintText: 'Enter user ID or username',
                hintStyle: const TextStyle(color: AppColors.hintText),
                filled: true,
                fillColor: AppColors.inputFill,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.person_outline_rounded,
                    color: AppColors.grey),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Amount (Coins)',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.white),
              decoration: InputDecoration(
                hintText: 'Enter amount',
                hintStyle: const TextStyle(color: AppColors.hintText),
                filled: true,
                fillColor: AppColors.inputFill,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.monetization_on_rounded,
                    color: AppColors.coinGold),
                suffixText: 'SashCoins',
                suffixStyle: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 8),
            Obx(() => Text('Available: ${controller.coins.value} coins',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12))),
            const SizedBox(height: 32),
            GradientButton(
              text: 'Send Coins',
              onPressed: () {
                final amount = int.tryParse(_amountController.text) ?? 0;
                if (amount > 0 && _userIdController.text.isNotEmpty) {
                  controller.tradeCoin(_userIdController.text.trim(), amount);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
