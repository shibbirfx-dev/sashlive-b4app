import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';

/// Base controller for all games
///
/// Provides common functionality:
/// - Player management
/// - Score tracking
/// - Leaderboards
/// - Matchmaking
/// - Real-time sync
abstract class GameController extends GetxController {
  // Services
  final _db = ParseRepository.to;
  final _authController = Get.find<AuthController>();
  MockService? get _mockService =>
      MockService.enabled && Get.isRegistered<MockService>()
          ? Get.find<MockService>()
          : null;

  // Game state
  final RxString gameId = ''.obs;
  final RxString gameType = ''.obs;
  final RxBool isPlaying = false.obs;
  final RxBool isPaused = false.obs;
  final RxInt score = 0.obs;
  final RxInt highScore = 0.obs;
  final RxInt coins = 0.obs;

  // Multiplayer
  final RxList<UserModel> players = <UserModel>[].obs;
  final RxMap<String, int> playerScores = <String, int>{}.obs;
  final RxBool isMultiplayer = false.obs;
  final RxString roomId = ''.obs;

  // Timer
  final RxInt timeRemaining = 0.obs;
  Timer? _gameTimer;

  // Stream subscriptions
  StreamSubscription<Map<String, dynamic>?>? _gameSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _playersSubscription;

  @override
  void onClose() {
    _cleanup();
    super.onClose();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Abstract Methods (must be implemented by subclasses)
  // ═══════════════════════════════════════════════════════════════════════════

  /// Initialize game-specific logic
  Future<void> initGame();

  /// Start the game
  Future<void> startGame();

  /// End the game
  Future<void> endGame();

  /// Update game state
  void updateGameState(Map<String, dynamic> state);

  // ═══════════════════════════════════════════════════════════════════════════
  // Common Game Functions
  // ═══════════════════════════════════════════════════════════════════════════

  /// Create a new game session
  Future<String?> createGameSession({
    required String gameType,
    bool isMultiplayer = false,
    int maxPlayers = 2,
  }) async {
    try {
      if (MockService.enabled) {
        gameId.value = 'game_${DateTime.now().millisecondsSinceEpoch}';
        this.gameType.value = gameType;
        this.isMultiplayer.value = isMultiplayer;
        return gameId.value;
      }

      final user = _authController.currentUser.value;
      if (user == null) return null;
      
      final gameData = {
        'gameType': gameType,
        'hostId': user.uid,
        'hostName': user.displayName,
        'isMultiplayer': isMultiplayer,
        'maxPlayers': maxPlayers,
        'status': 'waiting',
        'players': [user.uid],
        'scores': {user.uid: 0},
        'createdAt': DateTime.now().toIso8601String(),
      };

      final newGameId = await _db.addDoc('Game', gameData);
      if (newGameId == null) return null;

      gameId.value = newGameId;
      this.gameType.value = gameType;
      this.isMultiplayer.value = isMultiplayer;

      // Listen to game updates
      _listenToGameUpdates();

      debugPrint('[GameController] Game session created: $newGameId');
      return newGameId;
    } catch (e) {
      debugPrint('[GameController] Error creating game session: $e');
      return null;
    }
  }

  /// Join an existing game session
  Future<bool> joinGameSession(String gameId) async {
    try {
      if (MockService.enabled) {
        this.gameId.value = gameId;
        return true;
      }

      final user = _authController.currentUser.value;
      if (user == null) return false;
      
      final gameData = await _db.getDoc('Game', gameId);

      if (gameData == null) {
        Get.snackbar('Error', 'Game not found');
        return false;
      }

      final playersList = List<String>.from(gameData['players'] as Iterable? ?? []);

      if (playersList.length >= (gameData['maxPlayers'] as num)) {
        Get.snackbar('Error', 'Game is full');
        return false;
      }

      if (playersList.contains(user.uid)) {
        Get.snackbar('Error', 'Already in this game');
        return false;
      }

      // Add player to game
      playersList.add(user.uid);
      final scores = Map<String, int>.from(gameData['scores'] as Map? ?? {});
      scores[user.uid] = 0;
      
      await _db.updateDoc('Game', gameId, {
        'players': playersList,
        'scores': scores,
      });

      this.gameId.value = gameId;
      gameType.value = (gameData['gameType'] as String?) ?? '';
      isMultiplayer.value = (gameData['isMultiplayer'] as bool?) ?? false;

      // Listen to game updates
      _listenToGameUpdates();

      debugPrint('[GameController] Joined game: $gameId');
      return true;
    } catch (e) {
      debugPrint('[GameController] Error joining game: $e');
      Get.snackbar('Error', 'Failed to join game');
      return false;
    }
  }

  /// Leave the current game
  Future<void> leaveGame() async {
    try {
      if (gameId.value.isEmpty) return;

      if (!MockService.enabled) {
        final user = _authController.currentUser.value;
        if (user != null) {
          final gameData = await _db.getDoc('Game', gameId.value);
          if (gameData != null) {
            final playersList = List<String>.from(gameData['players'] as Iterable? ?? []);
            playersList.remove(user.uid);
            await _db.updateDoc('Game', gameId.value, {'players': playersList});
          }
        }
      }

      _cleanup();
      debugPrint('[GameController] Left game');
    } catch (e) {
      debugPrint('[GameController] Error leaving game: $e');
    }
  }

  /// Update player score
  Future<void> updateScore(int newScore) async {
    score.value = newScore;

    if (newScore > highScore.value) {
      highScore.value = newScore;
      await _saveHighScore(newScore);
    }

    if (isMultiplayer.value && gameId.value.isNotEmpty) {
      await _syncScore(newScore);
    }
  }

  /// Award coins to player
  Future<void> awardCoins(int amount) async {
    coins.value += amount;

    try {
      if (MockService.enabled) {
        _mockService?.addCoins(amount);
        return;
      }

      final user = _authController.currentUser.value;
      if (user != null) {
        final userData = await _db.getDoc('User', user.uid);
        final currentCoins = (userData?['coins'] as num?)?.toInt() ?? 0;
        await _db.updateDoc('User', user.uid, {'coins': currentCoins + amount});
      }

      debugPrint('[GameController] Awarded $amount coins');
    } catch (e) {
      debugPrint('[GameController] Error awarding coins: $e');
    }
  }

  /// Start game timer
  void startTimer(int seconds) {
    timeRemaining.value = seconds;
    _gameTimer?.cancel();

    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timeRemaining.value > 0) {
        timeRemaining.value--;
      } else {
        timer.cancel();
        endGame();
      }
    });
  }

  /// Pause game
  void pauseGame() {
    isPaused.value = true;
    _gameTimer?.cancel();
  }

  /// Resume game
  void resumeGame() {
    isPaused.value = false;
    if (timeRemaining.value > 0) {
      startTimer(timeRemaining.value);
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Leaderboard Functions
  // ═══════════════════════════════════════════════════════════════════════════

  /// Get game leaderboard
  Future<List<Map<String, dynamic>>> getLeaderboard({
    String period = 'all_time',
    int limit = 100,
  }) async {
    try {
      if (MockService.enabled) {
        return _getMockLeaderboard();
      }

      final snapshot = await _db.getCollection(
        'GameScore',
        where: [['gameType', '==', gameType.value]],
        orderBy: 'score',
        descending: true,
        limit: limit,
      );
      
      // Period filtering would be done here by adding date constraints to where
      
      return snapshot;
    } catch (e) {
      debugPrint('[GameController] Error fetching leaderboard: $e');
      return [];
    }
  }

  /// Get player rank
  Future<int> getPlayerRank() async {
    try {
      if (MockService.enabled) return 1;

      final user = _authController.currentUser.value;
      if (user == null) return -1;
      final leaderboard = await getLeaderboard();

      final index =
          leaderboard.indexWhere((entry) => entry['userId'] == user.uid);
      return index >= 0 ? index + 1 : -1;
    } catch (e) {
      debugPrint('[GameController] Error getting rank: $e');
      return -1;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Private Methods
  // ═══════════════════════════════════════════════════════════════════════════

  /// Listen to game updates
  void _listenToGameUpdates() {
    if (gameId.value.isEmpty) return;

    _gameSubscription = _db.docStream('Game', gameId.value).listen((data) {
      if (data != null) {
        // Update player scores
        final scores = Map<String, int>.from(data['scores'] as Map? ?? {});
        playerScores.value = scores;

        // Update game status
        if (data['status'] == 'playing' && !isPlaying.value) {
          isPlaying.value = true;
          startGame();
        } else if (data['status'] == 'ended') {
          endGame();
        }
      }
    });
  }

  /// Sync score to Firestore
  Future<void> _syncScore(int score) async {
    if (gameId.value.isEmpty) return;

    try {
      final user = _authController.currentUser.value;
      if (user == null) return;
      
      final gameData = await _db.getDoc('Game', gameId.value);
      if (gameData != null) {
        final scores = Map<String, int>.from(gameData['scores'] as Map? ?? {});
        scores[user.uid] = score;
        await _db.updateDoc('Game', gameId.value, {'scores': scores});
      }
    } catch (e) {
      debugPrint('[GameController] Error syncing score: $e');
    }
  }

  /// Save high score
  Future<void> _saveHighScore(int score) async {
    try {
      if (MockService.enabled) return;

      final user = _authController.currentUser.value;
      if (user == null) return;
      
      await _db.addDoc('GameScore', {
        'userId': user.uid,
        'userName': user.displayName,
        'userAvatar': user.avatar,
        'gameType': gameType.value,
        'score': score,
        'createdAt': DateTime.now().toIso8601String(),
      });

      debugPrint('[GameController] High score saved: $score');
    } catch (e) {
      debugPrint('[GameController] Error saving high score: $e');
    }
  }

  /// Get mock leaderboard
  List<Map<String, dynamic>> _getMockLeaderboard() {
    return List.generate(
        10,
        (index) => {
              'userId': 'user_$index',
              'userName': 'Player ${index + 1}',
              'userAvatar': '',
              'score': 1000 - (index * 100),
              'rank': index + 1,
            },);
  }

  /// Cleanup resources
  void _cleanup() {
    _gameTimer?.cancel();
    _gameSubscription?.cancel();
    _playersSubscription?.cancel();

    gameId.value = '';
    isPlaying.value = false;
    isPaused.value = false;
    score.value = 0;
    coins.value = 0;
    players.clear();
    playerScores.clear();
  }
}

/// Example game implementation: Lucky Wheel
class LuckyWheelController extends GameController {
  final RxInt selectedSegment = 0.obs;
  final RxBool isSpinning = false.obs;
  final RxList<int> prizes = <int>[10, 20, 50, 100, 200, 500, 1000, 5000].obs;

  @override
  Future<void> initGame() async {
    await createGameSession(gameType: 'lucky_wheel');
  }

  @override
  Future<void> startGame() async {
    isPlaying.value = true;
  }

  @override
  Future<void> endGame() async {
    isPlaying.value = false;
    await awardCoins(prizes[selectedSegment.value]);
  }

  @override
  void updateGameState(Map<String, dynamic> state) {
    if (state.containsKey('selectedSegment')) {
      selectedSegment.value = (state['selectedSegment'] as num).toInt();
    }
  }

  /// Spin the wheel
  Future<void> spin() async {
    if (isSpinning.value) return;

    isSpinning.value = true;

    // Simulate spinning
    await Future.delayed(const Duration(seconds: 3));

    // Random result
    selectedSegment.value = DateTime.now().millisecond % prizes.length;

    isSpinning.value = false;
    await endGame();

    Get.snackbar(
      'Congratulations!',
      'You won ${prizes[selectedSegment.value]} coins!',
    );
  }
}

