import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

/// Bingo — 5×5 card, auto-calls numbers every second, checks rows/cols/diagonals.
class BingoGame extends StatefulWidget {
  const BingoGame({super.key});

  @override
  State<BingoGame> createState() => _BingoGameState();
}

class _BingoGameState extends State<BingoGame> {
  final GamesController controller = Get.find<GamesController>();

  final RxInt currentBet = 10.obs;
  final RxList<int> bingoCard = <int>[].obs;
  final RxList<int> calledNumbers = <int>[].obs;
  final RxList<int> markedNumbers = <int>[].obs;
  final RxBool isPlaying = false.obs;

  // Pool of numbers 1–75 not yet called
  final List<int> _pool = [];
  Timer? _callTimer;

  @override
  void dispose() {
    _callTimer?.cancel();
    super.dispose();
  }

  // ── Game logic ──────────────────────────────────────────────────────────────

  Future<void> _startGame() async {
    isPlaying.value = true;

    // Request bingo game from server
    final result = await controller.playGameOnServer(
      gameType: 'bingo',
      betAmount: currentBet.value,
    );

    if (result == null || result['success'] == false) {
      isPlaying.value = false;
      return;
    }

    HapticFeedback.mediumImpact();

    // Initialize game with server results
    bingoCard.value = List<int>.from(result['bingoCard'] as List);
    calledNumbers.clear();
    markedNumbers.clear();

    _pool
      ..clear()
      ..addAll(List<int>.from(result['pool'] as List));

    final int winAmount = (result['winAmount'] as num).toInt();

    // Call a number every 1.2 seconds
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(milliseconds: 1200), (t) {
      if (!mounted || !isPlaying.value) {
        t.cancel();
        return;
      }
      _callNextNumber(t, winAmount);
    });
  }

  void _callNextNumber(Timer t, int winAmount) {
    if (_pool.isEmpty) {
      t.cancel();
      isPlaying.value = false;
      if (winAmount > 0) {
        HapticFeedback.heavyImpact();
        _showBingoDialog(winAmount);
      } else {
        Get.snackbar(
          '😔 Game Over',
          'No Bingo this time. Try again!',
          backgroundColor: AppColors.surface,
          colorText: AppColors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return;
    }

    final number = _pool.removeAt(0);
    calledNumbers.add(number);

    if (bingoCard.contains(number)) {
      markedNumbers.add(number);
    }
  }

  void _showBingoDialog(int winAmount) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A0A2E), Color(0xFF0D0D0D)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.coinGold, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.coinGold.withValues(alpha: 0.4),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              const Text(
                'BINGO!',
                style: TextStyle(
                  color: AppColors.coinGold,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '+$winAmount coins',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Center(
                          child: Text('Close',
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        _startGame();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Text('Play Again',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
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

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text('🎱 Bingo'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Obx(() => Row(
                  children: [
                    const Icon(Icons.monetization_on_rounded,
                        color: AppColors.coinGold, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${controller.gameBalance.value}',
                      style: const TextStyle(
                        color: AppColors.coinGold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )),
          ),
        ],
      ),
      body: Column(
        children: [
          // Called number display
          Obx(() => AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: calledNumbers.isNotEmpty
                    ? Container(
                        key: ValueKey(calledNumbers.last),
                        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2575FC), Color(0xFF6A11CB)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2575FC)
                                  .withValues(alpha: 0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('📢', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 10),
                            Text(
                              '${calledNumbers.last}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              '${calledNumbers.length} called',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox(height: 8),
              )),

          // BINGO header row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: ['B', 'I', 'N', 'G', 'O'].map((letter) {
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        letter,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Bingo card grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Obx(() => bingoCard.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('🎱', style: TextStyle(fontSize: 80)),
                          SizedBox(height: 12),
                          Text(
                            'Press Start to get your card!',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 14),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                      ),
                      itemCount: 25,
                      itemBuilder: (context, index) {
                        final number = bingoCard[index];
                        final isMarked = markedNumbers.contains(number);
                        final isCalled = calledNumbers.contains(number);

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            gradient: isMarked
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF00C853),
                                      Color(0xFF69F0AE)
                                    ],
                                  )
                                : null,
                            color: isMarked
                                ? null
                                : isCalled
                                    ? AppColors.surface
                                    : Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isMarked
                                  ? Colors.yellow
                                  : isCalled
                                      ? AppColors.primary.withValues(alpha: 0.5)
                                      : Colors.white24,
                              width: isMarked ? 2 : 1,
                            ),
                            boxShadow: isMarked
                                ? [
                                    BoxShadow(
                                      color:
                                          Colors.green.withValues(alpha: 0.4),
                                      blurRadius: 8,
                                    )
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              '$number',
                              style: TextStyle(
                                color: isMarked
                                    ? Colors.white
                                    : isCalled
                                        ? AppColors.primary
                                        : Colors.white70,
                                fontSize: 16,
                                fontWeight: isMarked
                                    ? FontWeight.w900
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                    )),
            ),
          ),

          // Controls
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Obx(() => !isPlaying.value
                ? Column(
                    children: [
                      const Text(
                        'Bet Amount',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [10, 50, 100, 500].map((bet) {
                          final sel = currentBet.value == bet;
                          return GestureDetector(
                            onTap: () => currentBet.value = bet,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 10),
                              decoration: BoxDecoration(
                                gradient:
                                    sel ? AppColors.primaryGradient : null,
                                color: sel ? null : AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: sel
                                      ? Colors.transparent
                                      : AppColors.border,
                                ),
                              ),
                              child: Text(
                                '$bet 🪙',
                                style: TextStyle(
                                  color: sel
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                  fontWeight:
                                      sel ? FontWeight.w700 : FontWeight.w400,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _startGame,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            '🎱 Start Game',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF8C42), Color(0xFFFF4D8D)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Obx(() => Text(
                              'Numbers Called: ${calledNumbers.length} / 30',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            )),
                      ],
                    ),
                  )),
          ),
        ],
      ),
    );
  }
}
