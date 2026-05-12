import 'dart:async';
import 'dart:math';
import 'package:get/get.dart';
import 'game_controller.dart';

/// Slot Machine Game Controller
///
/// Classic slot machine with 3 reels
/// Match symbols to win coins
class SlotMachineController extends GameController {
  final Random _random = Random();

  // Symbols
  final List<String> symbols = ['🍒', '🍋', '🍊', '🍇', '🔔', '💎', '7️⃣'];
  final Map<String, int> symbolValues = {
    '🍒': 5,
    '🍋': 10,
    '🍊': 15,
    '🍇': 20,
    '🔔': 50,
    '💎': 100,
    '7️⃣': 500,
  };

  // Game state
  final RxList<String> reels = <String>['🍒', '🍒', '🍒'].obs;
  final RxBool isSpinning = false.obs;
  final RxInt betAmount = 10.obs;
  final RxInt winAmount = 0.obs;
  final RxInt spinsRemaining = 10.obs;

  @override
  Future<void> initGame() async {
    await createGameSession(
      gameType: 'slot_machine',
      isMultiplayer: false,
    );
    _resetGame();
  }

  @override
  Future<void> startGame() async {
    isPlaying.value = true;
    _resetGame();
  }

  @override
  Future<void> endGame() async {
    isPlaying.value = false;

    final profit = score.value - (betAmount.value * 10);

    Get.snackbar(
      'Game Over!',
      profit > 0 ? 'You won $profit coins!' : 'Better luck next time!',
    );
  }

  @override
  void updateGameState(Map<String, dynamic> state) {
    if (state.containsKey('reels')) {
      reels.value = List<String>.from(state['reels'] as Iterable);
    }
    if (state.containsKey('score')) {
      score.value = state['score'] as int;
    }
  }

  /// Spin the reels
  Future<void> spin() async {
    if (isSpinning.value || spinsRemaining.value <= 0) return;

    isSpinning.value = true;
    winAmount.value = 0;

    // Animate spinning
    for (int i = 0; i < 20; i++) {
      reels.value =
          List.generate(3, (_) => symbols[_random.nextInt(symbols.length)]);
      await Future.delayed(const Duration(milliseconds: 100));
    }

    // Final result
    reels.value = _generateResult();

    // Calculate win
    final win = _calculateWin();
    winAmount.value = win;
    score.value += win;

    if (win > 0) {
      await awardCoins(win);
      Get.snackbar(
        'Winner!',
        'You won $win coins!',
        duration: const Duration(seconds: 2),
      );
    }

    spinsRemaining.value--;
    isSpinning.value = false;

    // Check if game is over
    if (spinsRemaining.value == 0) {
      await endGame();
    }
  }

  /// Generate spin result
  List<String> _generateResult() {
    // 10% chance for jackpot (all same)
    if (_random.nextInt(100) < 10) {
      final symbol = symbols[_random.nextInt(symbols.length)];
      return [symbol, symbol, symbol];
    }

    // 20% chance for two matching
    if (_random.nextInt(100) < 20) {
      final symbol = symbols[_random.nextInt(symbols.length)];
      final other = symbols[_random.nextInt(symbols.length)];
      return [symbol, symbol, other];
    }

    // Random result
    return List.generate(3, (_) => symbols[_random.nextInt(symbols.length)]);
  }

  /// Calculate win amount
  int _calculateWin() {
    // All three match - jackpot!
    if (reels[0] == reels[1] && reels[1] == reels[2]) {
      return symbolValues[reels[0]]! * betAmount.value * 10;
    }

    // Two match
    if (reels[0] == reels[1] || reels[1] == reels[2] || reels[0] == reels[2]) {
      final matchingSymbol = reels[0] == reels[1] ? reels[0] : reels[2];
      return (symbolValues[matchingSymbol] ?? 0) * betAmount.value * 2;
    }

    // No match
    return 0;
  }

  /// Reset game state
  void _resetGame() {
    reels.value = ['🍒', '🍒', '🍒'];
    spinsRemaining.value = 10;
    score.value = 0;
    winAmount.value = 0;
  }

  /// Set bet amount
  void setBet(int amount) {
    betAmount.value = amount;
  }
}
