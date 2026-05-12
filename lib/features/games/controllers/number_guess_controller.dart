import 'dart:math';
import 'package:get/get.dart';
import 'game_controller.dart';

/// Number Guessing Game Controller
///
/// Guess the secret number within limited attempts
/// Higher/Lower hints provided
class NumberGuessController extends GameController {
  final Random _random = Random();

  // Game state
  final RxInt secretNumber = 0.obs;
  final RxInt minRange = 1.obs;
  final RxInt maxRange = 100.obs;
  final RxInt attemptsRemaining = 10.obs;
  final RxInt currentGuess = 50.obs;
  final RxString hint = ''.obs;
  final RxList<int> guessHistory = <int>[].obs;
  final RxString difficulty = 'medium'.obs;

  @override
  Future<void> initGame() async {
    await createGameSession(
      gameType: 'number_guess',
      isMultiplayer: false,
    );
    _setupGame();
  }

  @override
  Future<void> startGame() async {
    isPlaying.value = true;
    _setupGame();
    startTimer(120); // 2 minutes
  }

  @override
  Future<void> endGame() async {
    isPlaying.value = false;

    final won = secretNumber.value == guessHistory.lastOrNull;

    if (won) {
      // Calculate score based on attempts used
      const baseScore = 100;
      final bonus = attemptsRemaining.value * 10;
      final finalScore = baseScore + bonus;

      await updateScore(finalScore);
      await awardCoins(finalScore);

      Get.snackbar(
        '🎉 You Won!',
        'The number was ${secretNumber.value}\nScore: $finalScore',
      );
    } else {
      Get.snackbar(
        'Game Over',
        'The number was ${secretNumber.value}\nBetter luck next time!',
      );
    }
  }

  @override
  void updateGameState(Map<String, dynamic> state) {
    if (state.containsKey('attemptsRemaining')) {
      attemptsRemaining.value = state['attemptsRemaining'] as int;
    }
    if (state.containsKey('hint')) {
      hint.value = state['hint'] as String;
    }
  }

  /// Make a guess
  Future<void> makeGuess(int guess) async {
    if (!isPlaying.value || attemptsRemaining.value <= 0) return;

    guessHistory.add(guess);
    attemptsRemaining.value--;

    if (guess == secretNumber.value) {
      // Correct guess!
      hint.value = '🎉 Correct! You found it!';
      await endGame();
    } else if (guess < secretNumber.value) {
      hint.value = '📈 Higher! Try a bigger number';
      minRange.value = guess + 1;
    } else {
      hint.value = '📉 Lower! Try a smaller number';
      maxRange.value = guess - 1;
    }

    // Check if out of attempts
    if (attemptsRemaining.value == 0 && guess != secretNumber.value) {
      hint.value = '❌ Out of attempts!';
      await endGame();
    }
  }

  /// Set difficulty
  void setDifficulty(String level) {
    difficulty.value = level;

    switch (level) {
      case 'easy':
        maxRange.value = 50;
        attemptsRemaining.value = 15;
        break;
      case 'medium':
        maxRange.value = 100;
        attemptsRemaining.value = 10;
        break;
      case 'hard':
        maxRange.value = 500;
        attemptsRemaining.value = 8;
        break;
      case 'expert':
        maxRange.value = 1000;
        attemptsRemaining.value = 5;
        break;
    }

    _setupGame();
  }

  /// Setup new game
  void _setupGame() {
    secretNumber.value =
        _random.nextInt(maxRange.value - minRange.value + 1) + minRange.value;
    currentGuess.value = (minRange.value + maxRange.value) ~/ 2;
    guessHistory.clear();
    hint.value =
        'Guess a number between ${minRange.value} and ${maxRange.value}';

    // Reset range for new game
    minRange.value = 1;
    if (difficulty.value == 'easy') {
      maxRange.value = 50;
      attemptsRemaining.value = 15;
    } else if (difficulty.value == 'medium') {
      maxRange.value = 100;
      attemptsRemaining.value = 10;
    } else if (difficulty.value == 'hard') {
      maxRange.value = 500;
      attemptsRemaining.value = 8;
    } else {
      maxRange.value = 1000;
      attemptsRemaining.value = 5;
    }
  }

  /// Get hint (costs coins)
  Future<void> getHint() async {
    if (coins.value < 10) {
      Get.snackbar('Not Enough Coins', 'Hints cost 10 coins');
      return;
    }

    coins.value -= 10;

    // Provide range hint
    final range = maxRange.value - minRange.value;
    final quarter = range ~/ 4;

    if (secretNumber.value < minRange.value + quarter) {
      hint.value = '💡 Hint: The number is in the lower quarter';
    } else if (secretNumber.value < minRange.value + (quarter * 2)) {
      hint.value = '💡 Hint: The number is in the lower half';
    } else if (secretNumber.value < minRange.value + (quarter * 3)) {
      hint.value = '💡 Hint: The number is in the upper half';
    } else {
      hint.value = '💡 Hint: The number is in the upper quarter';
    }
  }
}
