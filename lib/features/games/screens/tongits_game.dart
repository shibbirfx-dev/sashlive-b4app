import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

/// Tongits - Filipino card game
class TongitsGame extends StatefulWidget {
  const TongitsGame({super.key});

  @override
  State<TongitsGame> createState() => _TongitsGameState();
}

class _TongitsGameState extends State<TongitsGame> {
  final GamesController controller = Get.find<GamesController>();
  final RxInt currentBet = 10.obs;
  final RxList<String> playerHand = <String>[].obs;
  final RxInt playerScore = 0.obs;
  final RxInt opponentScore = 0.obs;
  final RxString gameResult = ''.obs;
  final RxBool isPlaying = false.obs;
  final Random random = Random();

  final List<String> suits = ['♠', '♥', '♦', '♣'];
  final List<String> ranks = [
    'A',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    'J',
    'Q',
    'K',
  ];

  void _startGame() {
    if (controller.gameBalance.value < currentBet.value) {
      Get.snackbar('Insufficient Balance', 'Add more coins to continue');
      return;
    }

    controller.gameBalance.value -= currentBet.value;
    isPlaying.value = true;
    gameResult.value = '';

    // Deal 12 cards to player
    playerHand.value = List.generate(12, (_) => _getRandomCard());
    playerScore.value = _calculateScore(playerHand);
    opponentScore.value = random.nextInt(50) + 10;

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _evaluateGame();
      }
    });
  }

  String _getRandomCard() {
    return '${ranks[random.nextInt(ranks.length)]}${suits[random.nextInt(suits.length)]}';
  }

  int _calculateScore(List<String> cards) {
    return random.nextInt(60);
  }

  void _evaluateGame() {
    int winAmount = 0;
    if (playerScore.value < opponentScore.value) {
      winAmount = currentBet.value * 2;
      gameResult.value = 'You Win! +$winAmount coins';
      controller.gameBalance.value += winAmount;
    } else if (playerScore.value == opponentScore.value) {
      winAmount = currentBet.value;
      gameResult.value = 'Draw! +$winAmount coins';
      controller.gameBalance.value += winAmount;
    } else {
      gameResult.value = 'You Lose!';
    }

    isPlaying.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C3E50),
      appBar: AppBar(
        title: const Text('Tongits'),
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

          // Opponent score
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Opponent Score: ',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  Obx(
                    () => Text(
                      isPlaying.value ? '?' : '${opponentScore.value}',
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

          // Result
          Obx(
            () => gameResult.value.isNotEmpty
                ? Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: gameResult.value.contains('Win')
                          ? Colors.green
                          : gameResult.value.contains('Draw')
                              ? Colors.orange
                              : Colors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      gameResult.value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : const SizedBox(),
          ),

          const Spacer(),

          // Player hand
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Your Score: ',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    Obx(
                      () => Text(
                        '${playerScore.value}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Obx(
                  () => playerHand.isEmpty
                      ? const Text(
                          '🂠',
                          style: TextStyle(fontSize: 80),
                        )
                      : Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: playerHand
                              .take(12)
                              .map((card) => _buildCard(card))
                              .toList(),
                        ),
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
                    children: [10, 50, 100, 500].map((bet) {
                      return ChoiceChip(
                        label: Text('$bet'),
                        selected: currentBet.value == bet,
                        onSelected: (selected) {
                          if (selected && !isPlaying.value) {
                            currentBet.value = bet;
                          }
                        },
                        selectedColor: AppColors.primary,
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
                      onPressed: isPlaying.value ? null : _startGame,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Start Game',
                        style: TextStyle(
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

  Widget _buildCard(String card) {
    final isRed = card.contains('♥') || card.contains('♦');
    return Container(
      width: 50,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Center(
        child: Text(
          card,
          style: TextStyle(
            fontSize: 18,
            color: isRed ? Colors.red : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
