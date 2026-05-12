import 'dart:async';
import 'dart:math';
import 'package:get/get.dart';
import 'game_controller.dart';

/// Dice Game Controller
///
/// Players roll dice and compete for highest score
/// Supports single-player and multiplayer modes
class DiceGameController extends GameController {
  final Random _random = Random();

  // Game state
  final RxList<int> diceValues = <int>[1, 1, 1].obs;
  final RxBool isRolling = false.obs;
  final RxInt rollsRemaining = 3.obs;
  final RxInt currentRound = 1.obs;
  final RxInt totalRounds = 5.obs;
  final RxInt betAmount = 10.obs;

  @override
  Future<void> initGame() async {
    await createGameSession(
      gameType: 'dice_game',
      isMultiplayer: false,
    );
    _resetGame();
  }

  @override
  Future<void> startGame() async {
    isPlaying.value = true;
    _resetGame();
    startTimer(60); // 60 seconds per round
  }

  @override
  Future<void> endGame() async {
    isPlaying.value = false;

    // Calculate final score
    final finalScore = score.value;
    await updateScore(finalScore);

    // Award coins based on performance
    if (finalScore > 50) {
      await awardCoins(betAmount.value * 3);
    } else if (finalScore > 30) {
      await awardCoins(betAmount.value * 2);
    } else if (finalScore > 15) {
      await awardCoins(betAmount.value);
    }

    Get.snackbar(
      'Game Over!',
      'Final Score: $finalScore\nCoins Earned: ${coins.value}',
    );
  }

  @override
  void updateGameState(Map<String, dynamic> state) {
    if (state.containsKey('diceValues')) {
      diceValues.value = List<int>.from(state['diceValues'] as Iterable);
    }
    if (state.containsKey('score')) {
      score.value = (state['score'] as num).toInt();
    }
    if (state.containsKey('currentRound')) {
      currentRound.value = (state['currentRound'] as num).toInt();
    }
  }

  /// Roll the dice
  Future<void> rollDice() async {
    if (isRolling.value || rollsRemaining.value <= 0) return;

    isRolling.value = true;

    // Animate rolling
    for (int i = 0; i < 10; i++) {
      diceValues.value = List.generate(3, (_) => _random.nextInt(6) + 1);
      await Future.delayed(const Duration(milliseconds: 100));
    }

    // Final values
    diceValues.value = List.generate(3, (_) => _random.nextInt(6) + 1);

    // Calculate score for this roll
    final rollScore = _calculateRollScore();
    score.value += rollScore;

    rollsRemaining.value--;
    isRolling.value = false;

    // Check if round is over
    if (rollsRemaining.value == 0) {
      await _nextRound();
    }
  }

  /// Calculate score for current dice values
  int _calculateRollScore() {
    final sum = diceValues.reduce((a, b) => a + b);

    // Check for special combinations
    if (diceValues[0] == diceValues[1] && diceValues[1] == diceValues[2]) {
      // Triple - 3x the sum
      return sum * 3;
    } else if (diceValues.contains(diceValues[0]) &&
        diceValues.where((d) => d == diceValues[0]).length == 2) {
      // Pair - 2x the sum
      return sum * 2;
    } else {
      // Regular sum
      return sum;
    }
  }

  /// Move to next round
  Future<void> _nextRound() async {
    if (currentRound.value >= totalRounds.value) {
      await endGame();
      return;
    }

    currentRound.value++;
    rollsRemaining.value = 3;

    Get.snackbar(
      'Round ${currentRound.value}',
      'Current Score: ${score.value}',
      duration: const Duration(seconds: 2),
    );
  }

  /// Reset game state
  void _resetGame() {
    diceValues.value = [1, 1, 1];
    rollsRemaining.value = 3;
    currentRound.value = 1;
    score.value = 0;
    coins.value = 0;
  }

  /// Set bet amount
  void setBet(int amount) {
    betAmount.value = amount;
  }
}
