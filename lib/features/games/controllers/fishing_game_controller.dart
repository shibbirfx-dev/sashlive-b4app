import 'dart:async';
import 'dart:math';
import 'package:get/get.dart';
import 'game_controller.dart';

/// Fishing Era Game Controller
/// 
/// Catch fish to earn points and coins
/// Different fish have different values
class FishingGameController extends GameController {
  final Random _random = Random();
  
  // Fish types with values
  final Map<String, int> fishTypes = {
    '🐟': 10,      // Small fish
    '🐠': 20,      // Tropical fish
    '🐡': 30,      // Pufferfish
    '🦈': 50,      // Shark
    '🐙': 75,      // Octopus
    '🦑': 100,     // Squid
    '🐳': 200,     // Whale
    '🦞': 150,     // Lobster
  };
  
  // Game state
  final RxList<FishModel> activeFish = <FishModel>[].obs;
  final RxBool isCasting = false.obs;
  final RxInt castsRemaining = 20.obs;
  final RxInt combo = 0.obs;
  final RxInt bestCombo = 0.obs;
  final RxString lastCatch = ''.obs;
  
  Timer? _spawnTimer;

  @override
  Future<void> initGame() async {
    await createGameSession(
      gameType: 'fishing_era',
      isMultiplayer: false,
    );
    _resetGame();
  }

  @override
  Future<void> startGame() async {
    isPlaying.value = true;
    _resetGame();
    _startSpawning();
    startTimer(120); // 2 minutes
  }

  @override
  Future<void> endGame() async {
    isPlaying.value = false;
    _spawnTimer?.cancel();
    
    await updateScore(score.value);
    
    // Award coins based on score
    final coinReward = (score.value * 0.5).toInt();
    await awardCoins(coinReward);
    
    Get.snackbar(
      'Fishing Complete!',
      'Score: ${score.value}\nBest Combo: ${bestCombo.value}x\nCoins: $coinReward',
    );
  }

  @override
  void updateGameState(Map<String, dynamic> state) {
    if (state.containsKey('score')) {
      score.value = state['score'] as int;
    }
    if (state.containsKey('combo')) {
      combo.value = state['combo'] as int;
    }
  }

  /// Cast fishing line
  Future<void> castLine() async {
    if (isCasting.value || castsRemaining.value <= 0 || activeFish.isEmpty) {
      return;
    }
    
    isCasting.value = true;
    castsRemaining.value--;
    
    // Simulate casting delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Check if caught a fish (70% success rate)
    if (_random.nextInt(100) < 70 && activeFish.isNotEmpty) {
      final caughtFish = activeFish[_random.nextInt(activeFish.length)];
      await _catchFish(caughtFish);
    } else {
      // Missed
      combo.value = 0;
      lastCatch.value = 'Missed!';
    }
    
    isCasting.value = false;
    
    // Check if game over
    if (castsRemaining.value == 0) {
      await endGame();
    }
  }

  /// Catch a specific fish
  Future<void> _catchFish(FishModel fish) async {
    // Remove fish from active list
    activeFish.remove(fish);
    
    // Calculate points with combo multiplier
    combo.value++;
    if (combo.value > bestCombo.value) {
      bestCombo.value = combo.value;
    }
    
    final points = fishTypes[fish.type]! * combo.value;
    score.value += points;
    lastCatch.value = '${fish.type} +$points (${combo.value}x combo)';
    
    // Visual feedback
    Get.snackbar(
      'Caught!',
      lastCatch.value,
      duration: const Duration(seconds: 1),
    );
  }

  /// Start spawning fish
  void _startSpawning() {
    _spawnTimer?.cancel();
    _spawnTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (activeFish.length < 8) {
        _spawnFish();
      }
    });
  }

  /// Spawn a new fish
  void _spawnFish() {
    final fishList = fishTypes.keys.toList();
    final fishType = fishList[_random.nextInt(fishList.length)];
    
    activeFish.add(FishModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: fishType,
      value: fishTypes[fishType]!,
      x: _random.nextDouble(),
      y: _random.nextDouble(),
    ),);
  }

  /// Reset game state
  void _resetGame() {
    activeFish.clear();
    castsRemaining.value = 20;
    combo.value = 0;
    bestCombo.value = 0;
    score.value = 0;
    lastCatch.value = '';
    
    // Spawn initial fish
    for (int i = 0; i < 5; i++) {
      _spawnFish();
    }
  }

  @override
  void onClose() {
    _spawnTimer?.cancel();
    super.onClose();
  }
}

/// Fish model
class FishModel {
  final String id;
  final String type;
  final int value;
  final double x;
  final double y;

  FishModel({
    required this.id,
    required this.type,
    required this.value,
    required this.x,
    required this.y,
  });
}
