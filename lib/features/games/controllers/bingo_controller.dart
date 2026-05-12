import 'dart:async';
import 'dart:math';
import 'package:get/get.dart';
import 'game_controller.dart';

/// Bingo Game Controller
///
/// Classic bingo game with 5x5 card
/// Match numbers to complete lines
class BingoController extends GameController {
  final Random _random = Random();

  // Game state
  final RxList<List<BingoCell>> card = <List<BingoCell>>[].obs;
  final RxList<int> calledNumbers = <int>[].obs;
  final RxInt currentNumber = 0.obs;
  final RxInt completedLines = 0.obs;
  final RxBool hasBingo = false.obs;
  final RxBool autoPlay = false.obs;

  Timer? _autoPlayTimer;
  final List<int> availableNumbers = List.generate(75, (i) => i + 1);

  @override
  Future<void> initGame() async {
    await createGameSession(
      gameType: 'bingo',
      isMultiplayer: true,
      maxPlayers: 10,
    );
    _generateCard();
  }

  @override
  Future<void> startGame() async {
    isPlaying.value = true;
    _generateCard();
    calledNumbers.clear();
    completedLines.value = 0;
    hasBingo.value = false;

    if (autoPlay.value) {
      _startAutoPlay();
    }
  }

  @override
  Future<void> endGame() async {
    isPlaying.value = false;
    _autoPlayTimer?.cancel();

    await updateScore(completedLines.value * 100);

    if (hasBingo.value) {
      await awardCoins(500);
      Get.snackbar('BINGO!', 'You won 500 coins!');
    } else {
      await awardCoins(completedLines.value * 50);
    }
  }

  @override
  void updateGameState(Map<String, dynamic> state) {
    if (state.containsKey('calledNumbers')) {
      calledNumbers.value = List<int>.from(state['calledNumbers'] as Iterable);
      _updateCard();
    }
  }

  /// Call next number
  Future<void> callNumber() async {
    if (!isPlaying.value || availableNumbers.isEmpty) return;

    // Pick random number
    final index = _random.nextInt(availableNumbers.length);
    final number = availableNumbers.removeAt(index);

    currentNumber.value = number;
    calledNumbers.add(number);

    // Update card
    _updateCard();

    // Check for bingo
    _checkBingo();

    // Sync in multiplayer
    if (isMultiplayer.value) {
      await _syncGameState();
    }
  }

  /// Mark a number on the card
  void markNumber(int row, int col) {
    if (card[row][col].isMarked || !card[row][col].isCalled) return;

    card[row][col].isMarked = true;
    card.refresh();

    _checkBingo();
  }

  /// Toggle auto-play
  void toggleAutoPlay() {
    autoPlay.value = !autoPlay.value;

    if (autoPlay.value && isPlaying.value) {
      _startAutoPlay();
    } else {
      _autoPlayTimer?.cancel();
    }
  }

  /// Generate bingo card
  void _generateCard() {
    card.clear();

    // B: 1-15, I: 16-30, N: 31-45, G: 46-60, O: 61-75
    for (int row = 0; row < 5; row++) {
      final rowCells = <BingoCell>[];

      for (int col = 0; col < 5; col++) {
        // Free space in center
        if (row == 2 && col == 2) {
          rowCells.add(
            BingoCell(
              number: 0,
              isMarked: true,
              isFree: true,
            ),
          );
          continue;
        }

        // Generate number for column
        final min = (col * 15) + 1;
        final max = (col + 1) * 15;
        final number = _random.nextInt(max - min + 1) + min;

        rowCells.add(BingoCell(number: number));
      }

      card.add(rowCells);
    }
  }

  /// Update card based on called numbers
  void _updateCard() {
    for (var row in card) {
      for (var cell in row) {
        if (calledNumbers.contains(cell.number)) {
          cell.isCalled = true;
        }
      }
    }
    card.refresh();
  }

  /// Check for bingo
  void _checkBingo() {
    int lines = 0;

    // Check rows
    for (int row = 0; row < 5; row++) {
      if (card[row].every((cell) => cell.isMarked)) {
        lines++;
      }
    }

    // Check columns
    for (int col = 0; col < 5; col++) {
      if (card.every((row) => row[col].isMarked)) {
        lines++;
      }
    }

    // Check diagonals
    if (card[0][0].isMarked &&
        card[1][1].isMarked &&
        card[2][2].isMarked &&
        card[3][3].isMarked &&
        card[4][4].isMarked) {
      lines++;
    }

    if (card[0][4].isMarked &&
        card[1][3].isMarked &&
        card[2][2].isMarked &&
        card[3][1].isMarked &&
        card[4][0].isMarked) {
      lines++;
    }

    completedLines.value = lines;

    // Check for bingo (5 lines)
    if (lines >= 5 && !hasBingo.value) {
      hasBingo.value = true;
      endGame();
    }
  }

  /// Start auto-play
  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      callNumber();
    });
  }

  /// Sync game state in multiplayer
  Future<void> _syncGameState() async {
    if (gameId.value.isEmpty) return;

    // NOTE: In mock mode this is a local-only update — updateGameState just
    // refreshes the in-memory reactive state.  In production this method
    // should write the new state to Firestore (e.g. via _firestore.collection
    // ('games').doc(gameId.value).update({...})) so all players receive the
    // update through their real-time listeners.
    updateGameState({
      'calledNumbers': calledNumbers,
      'currentNumber': currentNumber.value,
    });
  }

  @override
  void onClose() {
    _autoPlayTimer?.cancel();
    super.onClose();
  }
}

/// Bingo cell model
class BingoCell {
  final int number;
  bool isMarked;
  bool isCalled;
  final bool isFree;

  BingoCell({
    required this.number,
    this.isMarked = false,
    this.isCalled = false,
    this.isFree = false,
  });
}
