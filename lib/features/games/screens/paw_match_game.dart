import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/games_controller.dart';

/// Paw Match - Memory matching game
class PawMatchGame extends StatefulWidget {
  const PawMatchGame({super.key});

  @override
  State<PawMatchGame> createState() => _PawMatchGameState();
}

class _PawMatchGameState extends State<PawMatchGame> {
  final GamesController controller = Get.find<GamesController>();
  final RxInt currentBet = 5.obs;
  final RxList<String> cards = <String>[].obs;
  final RxList<int> flippedIndices = <int>[].obs;
  final RxList<int> matchedIndices = <int>[].obs;
  final RxInt moves = 0.obs;
  final RxBool isPlaying = false.obs;
  final Random random = Random();

  final List<String> animals = ['🐱', '🐶', '🐼', '🦊', '🐸', '🐨', '🐯', '🦁'];

  void _startGame() {
    if (controller.gameBalance.value < currentBet.value) {
      Get.snackbar('Insufficient Balance', 'Add more coins to continue');
      return;
    }

    controller.gameBalance.value -= currentBet.value;
    isPlaying.value = true;
    moves.value = 0;
    flippedIndices.clear();
    matchedIndices.clear();

    // Create pairs
    final pairs = [...animals, ...animals];
    pairs.shuffle();
    cards.value = pairs;
  }

  void _flipCard(int index) {
    if (!isPlaying.value ||
        matchedIndices.contains(index) ||
        flippedIndices.contains(index)) {
      return;
    }

    if (flippedIndices.length < 2) {
      flippedIndices.add(index);

      if (flippedIndices.length == 2) {
        moves.value++;
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            if (cards[flippedIndices[0]] == cards[flippedIndices[1]]) {
              matchedIndices.addAll(flippedIndices);

              if (matchedIndices.length == cards.length) {
                final winAmount =
                    currentBet.value * (20 - moves.value).clamp(2, 10);
                controller.gameBalance.value += winAmount;
                isPlaying.value = false;
                _showWinDialog(winAmount);
              }
            }
            flippedIndices.clear();
          }
        });
      }
    }
  }

  void _showWinDialog(int winAmount) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.pink.shade900,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.pink.shade300, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🐾', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              const Text(
                'You Win!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Completed in ${moves.value} moves!',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                '+$winAmount coins',
                style: const TextStyle(
                  color: Colors.yellow,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink.shade700,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Exit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        _startGame();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Play Again'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFB6C1),
      appBar: AppBar(
        title: const Text('Paw Match'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet,
                        color: Colors.pink,
                      ),
                      const SizedBox(width: 8),
                      Obx(
                        () => Text(
                          '${controller.gameBalance.value}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.touch_app, color: Colors.pink),
                      const SizedBox(width: 8),
                      Obx(
                        () => Text(
                          'Moves: ${moves.value}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Game grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Obx(
                () => cards.isEmpty
                    ? const Center(
                        child: Text(
                          '🐾',
                          style: TextStyle(fontSize: 100),
                        ),
                      )
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                        itemCount: cards.length,
                        itemBuilder: (context, index) {
                          final isFlipped = flippedIndices.contains(index) ||
                              matchedIndices.contains(index);

                          return GestureDetector(
                            onTap: () => _flipCard(index),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isFlipped
                                    ? Colors.white
                                    : Colors.pink.shade300,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  isFlipped ? cards[index] : '🃏',
                                  style: const TextStyle(fontSize: 40),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),

          // Controls
          Padding(
            padding: const EdgeInsets.all(16),
            child: Obx(
              () => !isPlaying.value
                  ? Column(
                      children: [
                        const Text(
                          'Bet Amount',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          children: [5, 10, 20, 50].map((bet) {
                            return ChoiceChip(
                              label: Text('$bet'),
                              selected: currentBet.value == bet,
                              onSelected: (selected) {
                                if (selected) currentBet.value = bet;
                              },
                              selectedColor: Colors.pink,
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _startGame,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.pink,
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
                      ],
                    )
                  : const SizedBox(),
            ),
          ),
        ],
      ),
    );
  }
}
