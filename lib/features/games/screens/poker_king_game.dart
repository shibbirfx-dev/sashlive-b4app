import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

/// Poker King - Texas Hold'em Poker
class PokerKingGame extends StatefulWidget {
  const PokerKingGame({super.key});

  @override
  State<PokerKingGame> createState() => _PokerKingGameState();
}

class _PokerKingGameState extends State<PokerKingGame> {
  final GamesController controller = Get.find<GamesController>();
  final RxInt currentBet = 100.obs;
  final RxList<String> playerCards = <String>[].obs;
  final RxList<String> communityCards = <String>[].obs;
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

    // Deal 2 cards to player
    playerCards.value = List.generate(2, (_) => _getRandomCard());
    communityCards.value = [];

    // Deal community cards
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        communityCards.value = List.generate(5, (_) => _getRandomCard());
        _evaluateHand();
      }
    });
  }

  String _getRandomCard() {
    return '${ranks[random.nextInt(ranks.length)]}${suits[random.nextInt(suits.length)]}';
  }

  void _evaluateHand() {
    // Simplified poker hand evaluation
    final allCards = [...playerCards, ...communityCards];
    final handRank = _getHandRank(allCards);

    int winAmount = 0;
    if (handRank >= 8) {
      // Royal Flush / Straight Flush
      winAmount = currentBet.value * 100;
      gameResult.value = 'Royal Flush! +$winAmount';
    } else if (handRank >= 7) {
      // Four of a Kind
      winAmount = currentBet.value * 50;
      gameResult.value = 'Four of a Kind! +$winAmount';
    } else if (handRank >= 6) {
      // Full House
      winAmount = currentBet.value * 25;
      gameResult.value = 'Full House! +$winAmount';
    } else if (handRank >= 5) {
      // Flush
      winAmount = currentBet.value * 15;
      gameResult.value = 'Flush! +$winAmount';
    } else if (handRank >= 4) {
      // Straight
      winAmount = currentBet.value * 10;
      gameResult.value = 'Straight! +$winAmount';
    } else if (handRank >= 3) {
      // Three of a Kind
      winAmount = currentBet.value * 5;
      gameResult.value = 'Three of a Kind! +$winAmount';
    } else if (handRank >= 2) {
      // Two Pair
      winAmount = currentBet.value * 3;
      gameResult.value = 'Two Pair! +$winAmount';
    } else if (handRank >= 1) {
      // One Pair
      winAmount = currentBet.value * 2;
      gameResult.value = 'One Pair! +$winAmount';
    } else {
      gameResult.value = 'No Win';
    }

    if (winAmount > 0) {
      controller.gameBalance.value += winAmount;
    }

    isPlaying.value = false;
  }

  int _getHandRank(List<String> cards) {
    // Simplified hand ranking (random for demo)
    final chance = random.nextDouble();
    if (chance < 0.01) return 8; // Royal Flush
    if (chance < 0.05) return 7; // Four of a Kind
    if (chance < 0.10) return 6; // Full House
    if (chance < 0.20) return 5; // Flush
    if (chance < 0.30) return 4; // Straight
    if (chance < 0.45) return 3; // Three of a Kind
    if (chance < 0.60) return 2; // Two Pair
    if (chance < 0.80) return 1; // One Pair
    return 0; // High Card
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D5C0D),
      appBar: AppBar(
        title: const Text('Poker King'),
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

          // Community cards
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Community Cards',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Obx(() => _buildCardRow(communityCards, 5)),

          const Spacer(),

          // Result
          Obx(
            () => gameResult.value.isNotEmpty
                ? Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: gameResult.value.contains('+')
                          ? Colors.green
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

          // Player cards
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Your Hand',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Obx(() => _buildCardRow(playerCards, 2)),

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
                    children: [100, 500, 1000, 5000].map((bet) {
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

  Widget _buildCardRow(List<String> cards, int maxCards) {
    if (cards.isEmpty) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(maxCards, (_) => _buildCardBack()),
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
      width: 60,
      height: 90,
      margin: const EdgeInsets.symmetric(horizontal: 2),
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
            fontSize: 24,
            color: isRed ? Colors.red : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildCardBack() {
    return Container(
      width: 60,
      height: 90,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade700, Colors.blue.shade900],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: Text(
          '🂠',
          style: TextStyle(fontSize: 32),
        ),
      ),
    );
  }
}
