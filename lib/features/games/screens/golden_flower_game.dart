import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

/// Golden Flower - Card game (Three Card Poker style)
class GoldenFlowerGame extends StatefulWidget {
  const GoldenFlowerGame({super.key});

  @override
  State<GoldenFlowerGame> createState() => _GoldenFlowerGameState();
}

class _GoldenFlowerGameState extends State<GoldenFlowerGame> {
  final GamesController controller = Get.find<GamesController>();
  final RxInt currentBet = 50.obs;
  final RxList<String> playerCards = <String>[].obs;
  final RxList<String> dealerCards = <String>[].obs;
  final RxString gameResult = ''.obs;
  final RxBool isPlaying = false.obs;
  final Random random = Random();

  final List<String> suits = ['♠', '♥', '♦', '♣'];
  final List<String> ranks = [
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
    'A',
  ];

  void _dealCards() {
    if (controller.gameBalance.value < currentBet.value) {
      Get.snackbar('Insufficient Balance', 'Add more coins to continue');
      return;
    }

    controller.gameBalance.value -= currentBet.value;
    isPlaying.value = true;
    gameResult.value = '';

    // Deal 3 cards to player and dealer
    playerCards.value = List.generate(3, (_) => _getRandomCard());
    dealerCards.value = List.generate(3, (_) => _getRandomCard());

    Future.delayed(const Duration(seconds: 1), () {
      _evaluateHands();
    });
  }

  String _getRandomCard() {
    return '${ranks[random.nextInt(ranks.length)]}${suits[random.nextInt(suits.length)]}';
  }

  void _evaluateHands() {
    final playerScore = _getHandScore(playerCards);
    final dealerScore = _getHandScore(dealerCards);

    int winAmount = 0;
    if (playerScore > dealerScore) {
      winAmount = currentBet.value * 2;
      gameResult.value = 'You Win!';
      controller.gameBalance.value += winAmount;
    } else if (playerScore < dealerScore) {
      gameResult.value = 'Dealer Wins';
    } else {
      winAmount = currentBet.value;
      gameResult.value = 'Push';
      controller.gameBalance.value += winAmount;
    }

    isPlaying.value = false;
  }

  int _getHandScore(List<String> cards) {
    // Simplified scoring: higher cards win
    int score = 0;
    for (var card in cards) {
      final rank = card.substring(0, card.length - 1);
      score += ranks.indexOf(rank);
    }
    return score;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D5C0D),
      appBar: AppBar(
        title: const Text('Golden Flower'),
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

          // Dealer cards
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Dealer',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Obx(() => _buildCardRow(dealerCards)),

          const Spacer(),

          // Result
          Obx(
            () => gameResult.value.isNotEmpty
                ? Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: gameResult.value == 'You Win!'
                          ? Colors.green
                          : gameResult.value == 'Push'
                              ? Colors.orange
                              : Colors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      gameResult.value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : const SizedBox(),
          ),

          const Spacer(),

          // Player cards
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'You',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Obx(() => _buildCardRow(playerCards)),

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
                    children: [50, 100, 500, 1000].map((bet) {
                      return ChoiceChip(
                        label: Text('$bet'),
                        selected: currentBet.value == bet,
                        onSelected: (selected) {
                          if (selected && !isPlaying.value) {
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
                      onPressed: isPlaying.value ? null : _dealCards,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.vipGold,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Deal Cards',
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

  Widget _buildCardRow(List<String> cards) {
    if (cards.isEmpty) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (_) => _buildCardBack()),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: cards.map((card) => _buildCard(card)).toList(),
    );
  }

  Widget _buildCard(String card) {
    final isRed = card.contains('♥') || card.contains('♦');
    return Container(
      width: 80,
      height: 120,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
          ),
        ],
      ),
      child: Center(
        child: Text(
          card,
          style: TextStyle(
            fontSize: 32,
            color: isRed ? Colors.red : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildCardBack() {
    return Container(
      width: 80,
      height: 120,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade700, Colors.blue.shade900],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: Text(
          '🂠',
          style: TextStyle(fontSize: 40),
        ),
      ),
    );
  }
}
