import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

/// Lucky Number - Number guessing game
class LuckyNumberGame extends StatefulWidget {
  const LuckyNumberGame({super.key});

  @override
  State<LuckyNumberGame> createState() => _LuckyNumberGameState();
}

class _LuckyNumberGameState extends State<LuckyNumberGame> {
  final GamesController controller = Get.find<GamesController>();
  final RxInt currentBet = 10.obs;
  final RxInt selectedNumber = 0.obs;
  final RxInt winningNumber = 0.obs;
  final RxBool isPlaying = false.obs;
  final RxString result = ''.obs;
  final Random random = Random();

  void _playGame() {
    if (selectedNumber.value == 0) {
      Get.snackbar('Select Number', 'Please select a number first');
      return;
    }

    if (controller.gameBalance.value < currentBet.value) {
      Get.snackbar('Insufficient Balance', 'Add more coins to continue');
      return;
    }

    controller.gameBalance.value -= currentBet.value;
    isPlaying.value = true;
    result.value = '';

    // Generate winning number
    winningNumber.value = random.nextInt(36) + 1;

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _checkResult();
        isPlaying.value = false;
      }
    });
  }

  void _checkResult() {
    if (selectedNumber.value == winningNumber.value) {
      // Exact match - 35x
      final winAmount = currentBet.value * 35;
      controller.gameBalance.value += winAmount;
      result.value = 'JACKPOT! +$winAmount coins';
    } else if ((selectedNumber.value - winningNumber.value).abs() == 1) {
      // Close - 5x
      final winAmount = currentBet.value * 5;
      controller.gameBalance.value += winAmount;
      result.value = 'Close! +$winAmount coins';
    } else if ((selectedNumber.value - winningNumber.value).abs() <= 3) {
      // Near - 2x
      final winAmount = currentBet.value * 2;
      controller.gameBalance.value += winAmount;
      result.value = 'Near! +$winAmount coins';
    } else {
      result.value = 'Try Again!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text('Lucky Number'),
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
                  const Icon(Icons.account_balance_wallet, color: Colors.yellow),
                  const SizedBox(width: 8),
                  Obx(() => Text(
                        '${controller.gameBalance.value} coins',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),),
                ],
              ),
            ),
          ),

          // Winning number display
          Obx(() => isPlaying.value || winningNumber.value > 0
              ? Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.purple.shade700, Colors.purple.shade900],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Winning Number',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      isPlaying.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              '${winningNumber.value}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ],
                  ),
                )
              : const SizedBox(),),

          // Result
          Obx(() => result.value.isNotEmpty
              ? Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: result.value.contains('JACKPOT')
                        ? Colors.green
                        : result.value.contains('+')
                            ? Colors.orange
                            : Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    result.value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : const SizedBox(),),

          const SizedBox(height: 24),

          // Number grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Obx(() => GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: 36,
                    itemBuilder: (context, index) {
                      final number = index + 1;
                      final isSelected = selectedNumber.value == number;
                      final isWinning = winningNumber.value == number && !isPlaying.value;

                      return GestureDetector(
                        onTap: isPlaying.value ? null : () => selectedNumber.value = number,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isWinning
                                ? Colors.green
                                : isSelected
                                    ? AppColors.primary
                                    : Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? Colors.yellow : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '$number',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: isSelected || isWinning
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),),
            ),
          ),

          // Bet controls
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Bet Amount',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Obx(() => Wrap(
                      spacing: 12,
                      children: [10, 50, 100, 500, 1000].map((bet) {
                        return ChoiceChip(
                          label: Text('$bet'),
                          selected: currentBet.value == bet,
                          onSelected: (selected) {
                            if (selected && !isPlaying.value) currentBet.value = bet;
                          },
                          selectedColor: AppColors.primary,
                        );
                      }).toList(),
                    ),),
                const SizedBox(height: 16),
                Obx(() => SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isPlaying.value ? null : _playGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          isPlaying.value ? 'Drawing...' : 'Play',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


