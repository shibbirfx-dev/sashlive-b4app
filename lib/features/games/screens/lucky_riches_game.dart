import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

/// Lucky Riches - Slot game with multipliers
class LuckyRichesGame extends StatefulWidget {
  const LuckyRichesGame({super.key});

  @override
  State<LuckyRichesGame> createState() => _LuckyRichesGameState();
}

class _LuckyRichesGameState extends State<LuckyRichesGame> {
  final GamesController controller = Get.find<GamesController>();
  final RxInt currentBet = 10.obs;
  final RxList<String> reels = ['🍒', '🍒', '🍒'].obs;
  final RxBool isSpinning = false.obs;
  final RxString result = ''.obs;
  final Random random = Random();

  final List<String> symbols = ['🍒', '🍇', '🍋', '🍉', '🍓', '7️⃣'];

  void _spin() {
    if (controller.gameBalance.value < currentBet.value) {
      Get.snackbar('Insufficient Balance', 'Add more coins to continue');
      return;
    }

    controller.gameBalance.value -= currentBet.value;
    isSpinning.value = true;
    result.value = '';

    int spins = 0;
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted) {
        reels.value =
            List.generate(3, (_) => symbols[random.nextInt(symbols.length)]);
        spins++;
        return spins < 20;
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
      final multipliers = {
        '7️⃣': 50,
        '🍒': 30,
        '🍋': 20,
        '🍇': 15,
        '🍉': 10,
        '🍓': 5,
      };
      final multiplier = multipliers[reels[0]] ?? 1;
      final winAmount = currentBet.value * multiplier;
      controller.gameBalance.value += winAmount;
      result.value = 'JACKPOT! +$winAmount coins';
    } else if (reels[0] == reels[1] || reels[1] == reels[2]) {
      final winAmount = currentBet.value * 2;
      controller.gameBalance.value += winAmount;
      result.value = 'Win! +$winAmount coins';
    } else {
      result.value = 'Try Again!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text('Lucky Riches'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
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
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.yellow.shade700, Colors.yellow.shade900],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text(
                  '💰 LUCKY RICHES 💰',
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
                    children:
                        reels.map((symbol) => _buildReel(symbol)).toList(),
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
                            color: result.value.contains('JACKPOT')
                                ? Colors.green
                                : result.value.contains('Win')
                                    ? Colors.orange
                                    : Colors.red,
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
                    children: [10, 50, 100, 500].map((bet) {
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

  Widget _buildReel(String symbol) {
    return Container(
      width: 90,
      height: 90,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(symbol, style: const TextStyle(fontSize: 50)),
      ),
    );
  }
}
