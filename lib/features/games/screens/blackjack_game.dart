import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

/// BlackJack - Classic card game
class BlackJackGame extends StatefulWidget {
  const BlackJackGame({super.key});

  @override
  State<BlackJackGame> createState() => _BlackJackGameState();
}

class _BlackJackGameState extends State<BlackJackGame> {
  final GamesController controller = Get.find<GamesController>();
  final RxInt currentBet = 50.obs;
  final RxList<String> playerCards = <String>[].obs;
  final RxList<String> dealerCards = <String>[].obs;
  final RxInt playerScore = 0.obs;
  final RxInt dealerScore = 0.obs;
  final RxString gameResult = ''.obs;
  final RxBool isPlaying = false.obs;
  final RxBool canHit = false.obs;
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

  void _dealCards() {
    if (controller.gameBalance.value < currentBet.value) {
      Get.snackbar('Insufficient Balance', 'Add more coins to continue');
      return;
    }

    controller.gameBalance.value -= currentBet.value;
    isPlaying.value = true;
    canHit.value = true;
    gameResult.value = '';

    playerCards.value = [_getRandomCard(), _getRandomCard()];
    dealerCards.value = [_getRandomCard()];

    playerScore.value = _calculateScore(playerCards);
    dealerScore.value = _calculateScore(dealerCards);

    if (playerScore.value == 21) {
      _stand();
    }
  }

  void _hit() {
    playerCards.add(_getRandomCard());
    playerScore.value = _calculateScore(playerCards);

    if (playerScore.value > 21) {
      gameResult.value = 'Bust! You Lose';
      canHit.value = false;
      isPlaying.value = false;
    } else if (playerScore.value == 21) {
      _stand();
    }
  }

  void _stand() {
    canHit.value = false;

    // Dealer draws until 17 or higher
    while (_calculateScore(dealerCards) < 17) {
      dealerCards.add(_getRandomCard());
    }

    dealerScore.value = _calculateScore(dealerCards);
    _evaluateWinner();
  }

  void _evaluateWinner() {
    int winAmount = 0;

    if (dealerScore.value > 21) {
      winAmount = currentBet.value * 2;
      gameResult.value = 'Dealer Bust! You Win! +$winAmount';
    } else if (playerScore.value > dealerScore.value) {
      winAmount = currentBet.value * 2;
      gameResult.value = 'You Win! +$winAmount';
    } else if (playerScore.value == dealerScore.value) {
      winAmount = currentBet.value;
      gameResult.value = 'Push! +$winAmount';
    } else {
      gameResult.value = 'Dealer Wins!';
    }

    if (winAmount > 0) {
      controller.gameBalance.value += winAmount;
    }

    isPlaying.value = false;
  }

  String _getRandomCard() {
    return '${ranks[random.nextInt(ranks.length)]}${suits[random.nextInt(suits.length)]}';
  }

  int _calculateScore(List<String> cards) {
    int score = 0;
    int aces = 0;

    for (var card in cards) {
      final rank = card.substring(0, card.length - 1);
      if (rank == 'A') {
        aces++;
        score += 11;
      } else if (['J', 'Q', 'K'].contains(rank)) {
        score += 10;
      } else {
        score += int.parse(rank);
      }
    }

    while (score > 21 && aces > 0) {
      score -= 10;
      aces--;
    }

    return score;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D5C0D),
      appBar: AppBar(
        title: const Text('BlackJack'),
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

          // Dealer
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Dealer: ',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    Obx(
                      () => Text(
                        '${dealerScore.value}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Obx(() => _buildCardRow(dealerCards)),
              ],
            ),
          ),

          const Spacer(),

          Obx(
            () => gameResult.value.isNotEmpty
                ? Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: gameResult.value.contains('Win')
                          ? Colors.green
                          : gameResult.value.contains('Push')
                              ? Colors.orange
                              : Colors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      gameResult.value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : const SizedBox(),
          ),

          const Spacer(),

          // Player
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'You: ',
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
                const SizedBox(height: 8),
                Obx(() => _buildCardRow(playerCards)),
              ],
            ),
          ),

          // Controls
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Obx(
                  () => canHit.value
                      ? Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _hit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                ),
                                child: const Text(
                                  'Hit',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _stand,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                ),
                                child: const Text(
                                  'Stand',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            const Text(
                              'Bet Amount',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 16),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              children: [50, 100, 500, 1000].map((bet) {
                                return ChoiceChip(
                                  label: Text('$bet'),
                                  selected: currentBet.value == bet,
                                  onSelected: (selected) {
                                    if (selected) currentBet.value = bet;
                                  },
                                  selectedColor: AppColors.vipGold,
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: _dealCards,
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
                          ],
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
    if (cards.isEmpty) return const SizedBox();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: cards.map((card) => _buildCard(card)).toList(),
    );
  }

  Widget _buildCard(String card) {
    final isRed = card.contains('♥') || card.contains('♦');
    return Container(
      width: 60,
      height: 90,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          card,
          style: TextStyle(
            fontSize: 24,
            color: isRed ? Colors.red : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
