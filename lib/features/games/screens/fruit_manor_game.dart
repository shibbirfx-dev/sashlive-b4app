import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

/// Fruit Manor - Slot machine game
class FruitManorGame extends StatefulWidget {
  const FruitManorGame({super.key});

  @override
  State<FruitManorGame> createState() => _FruitManorGameState();
}

class _FruitManorGameState extends State<FruitManorGame> {
  final GamesController controller = Get.find<GamesController>();
  final RxInt currentBet = 20.obs;
  final RxList<String> reels = ['🍒', '🍒', '🍒'].obs;
  final RxBool isSpinning = false.obs;
  final RxString result = ''.obs;
  final Random random = Random();

  final List<String> fruits = ['🍒', '💎', '🔔', '🍉', '🍇', '🍊', '🍋', '🍓'];
  final Map<String, int> payouts = {
    '🍒': 100,
    '💎': 50,
    '🔔': 20,
    '🍉': 15,
    '🍇': 10,
    '🍊': 8,
    '🍋': 5,
    '🍓': 3,
  };

  void _spin() {
    if (controller.gameBalance.value < currentBet.value) {
      Get.snackbar('Insufficient Balance', 'Add more coins to continue');
      return;
    }

    controller.gameBalance.value -= currentBet.value;
    isSpinning.value = true;
    result.value = '';

    // Animate spinning
    int spins = 0;
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted) {
        reels.value =
            List.generate(3, (_) => fruits[random.nextInt(fruits.length)]);
        spins++;
        return spins < 20 && isSpinning.value;
      }
      return false;
    }).then((_) {
      if (mounted) {
        _checkWin();
        isSpinning.value = false;
      }
    });
  }

  void _checkWin() {
    if (reels[0] == reels[1] && reels[1] == reels[2]) {
      // Three of a kind
      final multiplier = payouts[reels[0]] ?? 1;
      final winAmount = currentBet.value * multiplier;
      controller.gameBalance.value += winAmount;
      result.value = 'WIN! +$winAmount coins';
    } else if (reels[0] == reels[1] ||
        reels[1] == reels[2] ||
        reels[0] == reels[2]) {
      // Two of a kind
      final winAmount = currentBet.value * 2;
      controller.gameBalance.value += winAmount;
      result.value = 'Small Win! +$winAmount coins';
    } else {
      result.value = 'Try Again!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF8B0000),
      appBar: AppBar(
        title: const Text('Fruit Manor'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Balance
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.account_balance_wallet,
                    color: Colors.yellow,
                  ),
                  const SizedBox(width: 8),
                  Obx(
                    () => Text(
                      '${controller.gameBalance.value} coins',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          // Slot machine
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.amber.shade700, Colors.amber.shade900],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.yellow, width: 4),
            ),
            child: Column(
              children: [
                const Text(
                  '🍎 FRUIT MANOR 🍎',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: reels.map((fruit) => _buildReel(fruit)).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                Obx(
                  () => result.value.isNotEmpty
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: result.value.contains('WIN')
                                ? Colors.green
                                : Colors.orange,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            result.value,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : const SizedBox(height: 38),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Paytable
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text(
                  'Paytable (3 of a kind)',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: payouts.entries.map((entry) {
                    return Text(
                      '${entry.key} x${entry.value}',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // Controls
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Bet Amount',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => Wrap(
                    spacing: 12,
                    children: [20, 50, 100, 500, 1000].map((bet) {
                      return ChoiceChip(
                        label: Text('$bet'),
                        selected: currentBet.value == bet,
                        onSelected: (selected) {
                          if (selected && !isSpinning.value) {
                            currentBet.value = bet;
                          }
                        },
                        selectedColor: AppColors.vipGold,
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: isSpinning.value ? null : _spin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.vipGold,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        isSpinning.value ? 'SPINNING...' : 'SPIN',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReel(String fruit) {
    return Container(
      width: 90,
      height: 90,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
          ),
        ],
      ),
      child: Center(
        child: Text(
          fruit,
          style: const TextStyle(fontSize: 50),
        ),
      ),
    );
  }
}
