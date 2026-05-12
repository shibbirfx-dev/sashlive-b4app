import 'dart:async';
import 'dart:math';
import 'package:get/get.dart';
import 'game_controller.dart';

/// BlackJack Game Controller
/// 
/// Classic 21 card game
/// Beat the dealer without going over 21
class BlackJackController extends GameController {
  final Random _random = Random();
  
  // Card deck
  final List<String> suits = ['♠️', '♥️', '♦️', '♣️'];
  final List<String> ranks = ['A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K'];
  final List<PlayingCard> deck = <PlayingCard>[];
  
  // Game state
  final RxList<PlayingCard> playerHand = <PlayingCard>[].obs;
  final RxList<PlayingCard> dealerHand = <PlayingCard>[].obs;
  final RxInt playerTotal = 0.obs;
  final RxInt dealerTotal = 0.obs;
  final RxInt betAmount = 10.obs;
  final RxString gameStatus = ''.obs;
  final RxBool canHit = true.obs;
  final RxBool canStand = true.obs;
  final RxBool canDouble = true.obs;
  final RxBool dealerTurn = false.obs;
  final RxInt wins = 0.obs;
  final RxInt losses = 0.obs;
  final RxInt pushes = 0.obs;

  @override
  Future<void> initGame() async {
    await createGameSession(
      gameType: 'blackjack',
      isMultiplayer: false,
    );
    _initializeDeck();
  }

  @override
  Future<void> startGame() async {
    isPlaying.value = true;
    _startNewRound();
  }

  @override
  Future<void> endGame() async {
    isPlaying.value = false;
    
    final totalGames = wins.value + losses.value + pushes.value;
    final winRate = totalGames > 0 ? (wins.value / totalGames * 100).toInt() : 0;
    
    await updateScore(wins.value * 100);
    
    Get.snackbar(
      'Game Over',
      'Wins: ${wins.value} | Losses: ${losses.value} | Pushes: ${pushes.value}\nWin Rate: $winRate%',
    );
  }

  @override
  void updateGameState(Map<String, dynamic> state) {
    if (state.containsKey('playerTotal')) {
      playerTotal.value = (state['playerTotal'] as num).toInt();
    }
    if (state.containsKey('dealerTotal')) {
      dealerTotal.value = (state['dealerTotal'] as num).toInt();
    }
  }

  /// Hit - Take another card
  Future<void> hit() async {
    if (!canHit.value) return;
    
    final card = _drawCard();
    playerHand.add(card);
    _calculateTotal();
    
    // Check for bust
    if (playerTotal.value > 21) {
      await _endRound('Bust! Dealer wins', false);
    } else if (playerTotal.value == 21) {
      await stand();
    }
    
    // Can't double after first hit
    canDouble.value = false;
  }

  /// Stand - End turn
  Future<void> stand() async {
    if (!canStand.value) return;
    
    canHit.value = false;
    canStand.value = false;
    canDouble.value = false;
    dealerTurn.value = true;
    
    // Dealer plays
    await _dealerPlay();
  }

  /// Double down - Double bet and take one card
  Future<void> doubleDown() async {
    if (!canDouble.value) return;
    
    betAmount.value *= 2;
    await hit();
    
    if (playerTotal.value <= 21) {
      await stand();
    }
  }

  /// Set bet amount
  void setBet(int amount) {
    if (!isPlaying.value) {
      betAmount.value = amount;
    }
  }

  /// Start new round
  void _startNewRound() {
    // Reset hands
    playerHand.clear();
    dealerHand.clear();
    
    // Reset deck if low
    if (deck.length < 20) {
      _initializeDeck();
    }
    
    // Deal initial cards
    playerHand.add(_drawCard());
    dealerHand.add(_drawCard());
    playerHand.add(_drawCard());
    dealerHand.add(_drawCard());
    
    _calculateTotal();
    
    // Reset controls
    canHit.value = true;
    canStand.value = true;
    canDouble.value = true;
    dealerTurn.value = false;
    gameStatus.value = 'Your turn';
    
    // Check for blackjack
    if (playerTotal.value == 21) {
      _endRound('Blackjack! You win!', true);
    }
  }

  /// Dealer plays
  Future<void> _dealerPlay() async {
    gameStatus.value = 'Dealer\'s turn';
    
    // Dealer must hit on 16 or less
    while (dealerTotal.value < 17) {
      await Future.delayed(const Duration(milliseconds: 500));
      dealerHand.add(_drawCard());
      _calculateTotal();
    }
    
    // Determine winner
    if (dealerTotal.value > 21) {
      await _endRound('Dealer busts! You win!', true);
    } else if (dealerTotal.value > playerTotal.value) {
      await _endRound('Dealer wins', false);
    } else if (dealerTotal.value < playerTotal.value) {
      await _endRound('You win!', true);
    } else {
      await _endRound('Push - tie game', null);
    }
  }

  /// End round
  Future<void> _endRound(String message, bool? playerWon) async {
    gameStatus.value = message;
    canHit.value = false;
    canStand.value = false;
    canDouble.value = false;
    
    if (playerWon == true) {
      wins.value++;
      await awardCoins(betAmount.value * 2);
      score.value += 100;
    } else if (playerWon == false) {
      losses.value++;
    } else {
      pushes.value++;
      await awardCoins(betAmount.value);
    }
    
    // Wait before next round
    await Future.delayed(const Duration(seconds: 2));
    
    if (isPlaying.value) {
      _startNewRound();
    }
  }

  /// Initialize deck
  void _initializeDeck() {
    deck.clear();
    
    for (var suit in suits) {
      for (var rank in ranks) {
        deck.add(PlayingCard(suit: suit, rank: rank));
      }
    }
    
    deck.shuffle(_random);
  }

  /// Draw a card from deck
  PlayingCard _drawCard() {
    if (deck.isEmpty) {
      _initializeDeck();
    }
    return deck.removeLast();
  }

  /// Calculate hand totals
  void _calculateTotal() {
    playerTotal.value = _calculateHandValue(playerHand);
    dealerTotal.value = _calculateHandValue(dealerHand);
  }

  /// Calculate hand value
  int _calculateHandValue(List<PlayingCard> hand) {
    int total = 0;
    int aces = 0;
    
    for (var card in hand) {
      if (card.rank == 'A') {
        aces++;
        total += 11;
      } else if (['J', 'Q', 'K'].contains(card.rank)) {
        total += 10;
      } else {
        total += int.parse(card.rank);
      }
    }
    
    // Adjust for aces
    while (total > 21 && aces > 0) {
      total -= 10;
      aces--;
    }
    
    return total;
  }
}

/// Playing card model
class PlayingCard {
  final String suit;
  final String rank;

  PlayingCard({required this.suit, required this.rank});

  @override
  String toString() => '$rank$suit';
}
