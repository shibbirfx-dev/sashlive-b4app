import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

class TeenPattiGame extends StatefulWidget {
  const TeenPattiGame({super.key});

  @override
  State<TeenPattiGame> createState() => _TeenPattiGameState();
}

class _TeenPattiGameState extends State<TeenPattiGame> {
  final GamesController controller = Get.find<GamesController>();
  final Random _random = Random();
  final RxInt currentBet = 50.obs;
  final RxList<String> playerCards = <String>[].obs;
  final RxList<String> dealerCards = <String>[].obs;
  final RxString gameResult = ''.obs;
  final RxBool isPlaying = false.obs;
  final RxBool showDealerCards = false.obs;
  int _pot = 0;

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

  String _getRandomCard() =>
      '${ranks[_random.nextInt(ranks.length)]}${suits[_random.nextInt(suits.length)]}';

  int _cardValue(String card) {
    final rank = card.substring(0, card.length - 1);
    if (rank == 'A') return 14;
    if (rank == 'K') return 13;
    if (rank == 'Q') return 12;
    if (rank == 'J') return 11;
    return int.tryParse(rank) ?? 0;
  }

  int _handScore(List<String> cards) =>
      cards.fold(0, (sum, c) => sum + _cardValue(c));

  void _deal() {
    if (controller.gameBalance.value < currentBet.value) {
      Get.snackbar(
        'Insufficient Balance',
        'Add more coins',
        backgroundColor: AppColors.error,
      );
      return;
    }
    controller.gameBalance.value -= currentBet.value;
    _pot = currentBet.value * 2;
    isPlaying.value = true;
    showDealerCards.value = false;
    gameResult.value = '';
    playerCards.value = [_getRandomCard(), _getRandomCard(), _getRandomCard()];
    dealerCards.value = [_getRandomCard(), _getRandomCard(), _getRandomCard()];
  }

  void _show() {
    showDealerCards.value = true;
    final playerScore = _handScore(playerCards);
    final dealerScore = _handScore(dealerCards);
    if (playerScore > dealerScore) {
      controller.gameBalance.value += _pot;
      gameResult.value = '🏆 You Win! +$_pot coins';
    } else if (playerScore == dealerScore) {
      controller.gameBalance.value += currentBet.value;
      gameResult.value = '🤝 Tie! Bet returned';
    } else {
      gameResult.value = '😔 Dealer Wins!';
    }
    isPlaying.value = false;
  }

  void _fold() {
    gameResult.value = '🏳️ You Folded';
    isPlaying.value = false;
    showDealerCards.value = true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D5C0D),
      appBar: AppBar(
        title: const Text('Teen Patti'),
        backgroundColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Obx(
              () => Row(
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: AppColors.coinGold,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${controller.gameBalance.value}',
                    style: const TextStyle(
                      color: AppColors.coinGold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Dealer cards
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Dealer',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: dealerCards
                        .map(
                          (card) => _buildCard(card, showDealerCards.value),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),

          // Pot
          Obx(
            () => gameResult.value.isNotEmpty
                ? Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: gameResult.value.contains('Win')
                          ? Colors.green
                          : gameResult.value.contains('Tie')
                              ? Colors.orange
                              : Colors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      gameResult.value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Pot: $_pot coins',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ),
          ),

          const Spacer(),

          // Player cards
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Your Hand',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: playerCards
                        .map((card) => _buildCard(card, true))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),

          // Controls
          Padding(
            padding: const EdgeInsets.all(16),
            child: Obx(
              () => isPlaying.value
                  ? Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _fold,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text(
                              'Fold',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _show,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text(
                              'Show',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Wrap(
                          spacing: 10,
                          children: [50, 100, 200, 500]
                              .map(
                                (bet) => ChoiceChip(
                                  label: Text('$bet'),
                                  selected: currentBet.value == bet,
                                  onSelected: (s) {
                                    if (s) currentBet.value = bet;
                                  },
                                  selectedColor: AppColors.vipGold,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _deal,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.vipGold,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Obx(
                              () => Text(
                                'Deal Cards (${currentBet.value} coins)',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(String card, bool faceUp) {
    final isRed = card.contains('♥') || card.contains('♦');
    return Container(
      width: 64,
      height: 90,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: faceUp ? Colors.white : Colors.blue.shade800,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4),
        ],
      ),
      child: faceUp
          ? Center(
              child: Text(
                card,
                style: TextStyle(
                  fontSize: 18,
                  color: isRed ? Colors.red : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : const Center(child: Text('🂠', style: TextStyle(fontSize: 36))),
    );
  }
}
