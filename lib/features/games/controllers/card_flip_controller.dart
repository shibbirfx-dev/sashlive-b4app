import 'dart:async';
import 'dart:math';
import 'package:get/get.dart';
import 'game_controller.dart';

/// Card Flip Memory Game Controller
///
/// Match pairs of cards to win
/// Classic memory matching game
class CardFlipController extends GameController {
  final Random _random = Random();

  // Card emojis
  final List<String> cardSymbols = [
    '🎮',
    '🎯',
    '🎲',
    '🎪',
    '🎨',
    '🎭',
    '🎬',
    '🎤',
    '🎧',
    '🎸',
    '🎹',
    '🎺',
    '🎻',
    '🥁',
    '🎼',
    '🎵',
  ];

  // Game state
  final RxList<CardModel> cards = <CardModel>[].obs;
  final RxList<int> flippedIndices = <int>[].obs;
  final RxInt matchedPairs = 0.obs;
  final RxInt totalPairs = 8.obs;
  final RxInt moves = 0.obs;
  final RxInt timeElapsed = 0.obs;
  final RxBool isChecking = false.obs;

  Timer? _gameTimer;

  @override
  Future<void> initGame() async {
    await createGameSession(
      gameType: 'card_flip',
      isMultiplayer: false,
    );
    _setupCards();
  }

  @override
  Future<void> startGame() async {
    isPlaying.value = true;
    _setupCards();
    _startTimer();
  }

  @override
  Future<void> endGame() async {
    isPlaying.value = false;
    _gameTimer?.cancel();

    // Calculate score based on moves and time
    const baseScore = 1000;
    final movePenalty = moves.value * 5;
    final timePenalty = timeElapsed.value;
    final finalScore = (baseScore - movePenalty - timePenalty).clamp(0, 1000);

    await updateScore(finalScore);

    // Award coins
    if (finalScore > 800) {
      await awardCoins(100);
    } else if (finalScore > 600) {
      await awardCoins(50);
    } else if (finalScore > 400) {
      await awardCoins(25);
    }

    Get.snackbar(
      'Congratulations!',
      'Score: $finalScore\nMoves: ${moves.value}\nTime: ${timeElapsed.value}s',
    );
  }

  @override
  void updateGameState(Map<String, dynamic> state) {
    if (state.containsKey('matchedPairs')) {
      matchedPairs.value = (state['matchedPairs'] as num).toInt();
    }
    if (state.containsKey('moves')) {
      moves.value = (state['moves'] as num).toInt();
    }
  }

  /// Flip a card
  Future<void> flipCard(int index) async {
    if (isChecking.value ||
        flippedIndices.length >= 2 ||
        cards[index].isFlipped ||
        cards[index].isMatched) {
      return;
    }

    // Flip the card
    cards[index].isFlipped = true;
    flippedIndices.add(index);
    cards.refresh();

    // Check if two cards are flipped
    if (flippedIndices.length == 2) {
      isChecking.value = true;
      moves.value++;

      await Future.delayed(const Duration(milliseconds: 500));

      // Check for match
      final firstCard = cards[flippedIndices[0]];
      final secondCard = cards[flippedIndices[1]];

      if (firstCard.symbol == secondCard.symbol) {
        // Match found!
        firstCard.isMatched = true;
        secondCard.isMatched = true;
        matchedPairs.value++;

        // Check if game is complete
        if (matchedPairs.value == totalPairs.value) {
          await endGame();
        }
      } else {
        // No match, flip back
        firstCard.isFlipped = false;
        secondCard.isFlipped = false;
      }

      flippedIndices.clear();
      cards.refresh();
      isChecking.value = false;
    }
  }

  /// Setup cards for new game
  void _setupCards() {
    cards.clear();
    flippedIndices.clear();
    matchedPairs.value = 0;
    moves.value = 0;
    timeElapsed.value = 0;

    // Select random symbols
    final selectedSymbols = List<String>.from(cardSymbols)..shuffle(_random);
    final gameSymbols = selectedSymbols.take(totalPairs.value).toList();

    // Create pairs
    final allSymbols = [...gameSymbols, ...gameSymbols];
    allSymbols.shuffle(_random);

    // Create card models
    cards.value =
        allSymbols.map((symbol) => CardModel(symbol: symbol)).toList();
  }

  /// Start game timer
  void _startTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      timeElapsed.value++;
    });
  }

  /// Reset game
  void resetGame() {
    _setupCards();
    _startTimer();
  }

  @override
  void onClose() {
    _gameTimer?.cancel();
    super.onClose();
  }
}

/// Card model
class CardModel {
  final String symbol;
  bool isFlipped;
  bool isMatched;

  CardModel({
    required this.symbol,
    this.isFlipped = false,
    this.isMatched = false,
  });
}
