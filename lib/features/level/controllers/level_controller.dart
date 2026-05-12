import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';

class LevelReward {
  final int level;
  final String title;
  final String description;
  final String icon;
  final String rewardType;
  final int rewardValue;

  LevelReward({
    required this.level,
    required this.title,
    required this.description,
    required this.icon,
    required this.rewardType,
    required this.rewardValue,
  });
}

class LevelController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;

  bool get _isMock => MockService.enabled;

  // User Level (Viewer/User Level)
  final RxInt userLevel = 1.obs;
  final RxInt userXP = 0.obs;
  final RxInt userXPForNextLevel = 100.obs;

  // Host Level (Broadcaster Level)
  final RxInt hostLevel = 1.obs;
  final RxInt hostXP = 0.obs;
  final RxInt hostXPForNextLevel = 500.obs;

  // Star Level (Gifter Level)
  final RxInt starLevel = 1.obs;
  final RxInt starXP = 0.obs;
  final RxInt starXPForNextLevel = 200.obs;

  final RxBool isLoading = false.obs;
  final RxString selectedLevelType = 'user'.obs; // 'user', 'host', 'star'

  @override
  void onInit() {
    super.onInit();
    loadLevels();
  }

  double get userProgressPercentage => userXPForNextLevel.value > 0
      ? (userXP.value / userXPForNextLevel.value) * 100
      : 0;

  double get hostProgressPercentage => hostXPForNextLevel.value > 0
      ? (hostXP.value / hostXPForNextLevel.value) * 100
      : 0;

  double get starProgressPercentage => starXPForNextLevel.value > 0
      ? (starXP.value / starXPForNextLevel.value) * 100
      : 0;

  Future<void> loadLevels() async {
    if (_isMock) {
      _loadMockLevels();
      return;
    }

    try {
      isLoading.value = true;
      final user = Get.find<AuthController>().currentUser.value;
      if (user == null) return;

      final data = await _parseRepo.getById('users', user.uid);

      if (data != null) {
        // User Level
        userLevel.value = (data['userLevel'] as int?) ?? 1;
        userXP.value = (data['userXP'] as int?) ?? 0;
        userXPForNextLevel.value = _calculateXPForLevel(userLevel.value + 1);

        // Host Level
        hostLevel.value = (data['hostLevel'] as int?) ?? 1;
        hostXP.value = (data['hostXP'] as int?) ?? 0;
        hostXPForNextLevel.value =
            _calculateXPForLevel(hostLevel.value + 1, multiplier: 5);

        // Star Level
        starLevel.value = (data['starLevel'] as int?) ?? 1;
        starXP.value = (data['starXP'] as int?) ?? 0;
        starXPForNextLevel.value =
            _calculateXPForLevel(starLevel.value + 1, multiplier: 2);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load levels: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _loadMockLevels() {
    // User Level
    userLevel.value = 12;
    userXP.value = 450;
    userXPForNextLevel.value = 1300;

    // Host Level
    hostLevel.value = 8;
    hostXP.value = 2100;
    hostXPForNextLevel.value = 4500;

    // Star Level
    starLevel.value = 15;
    starXP.value = 1800;
    starXPForNextLevel.value = 3200;
  }

  int _calculateXPForLevel(int level, {int multiplier = 1}) {
    // Formula: baseXP * level^1.5 * multiplier
    return (100 * (level * level * level / 2) * multiplier).round();
  }

  Future<void> addUserXP(int xp) async {
    userXP.value += xp;

    while (userXP.value >= userXPForNextLevel.value) {
      userXP.value -= userXPForNextLevel.value;
      userLevel.value++;
      userXPForNextLevel.value = _calculateXPForLevel(userLevel.value + 1);

      Get.snackbar(
        '🎉 Level Up!',
        'You reached User Level ${userLevel.value}',
        duration: const Duration(seconds: 3),
      );

      _grantLevelReward('user', userLevel.value);
    }

    if (!_isMock) {
      await _saveLevels();
    }
  }

  Future<void> addHostXP(int xp) async {
    hostXP.value += xp;

    while (hostXP.value >= hostXPForNextLevel.value) {
      hostXP.value -= hostXPForNextLevel.value;
      hostLevel.value++;
      hostXPForNextLevel.value =
          _calculateXPForLevel(hostLevel.value + 1, multiplier: 5);

      Get.snackbar(
        '🎥 Host Level Up!',
        'You reached Host Level ${hostLevel.value}',
        duration: const Duration(seconds: 3),
      );

      _grantLevelReward('host', hostLevel.value);
    }

    if (!_isMock) {
      await _saveLevels();
    }
  }

  Future<void> addStarXP(int xp) async {
    starXP.value += xp;

    while (starXP.value >= starXPForNextLevel.value) {
      starXP.value -= starXPForNextLevel.value;
      starLevel.value++;
      starXPForNextLevel.value =
          _calculateXPForLevel(starLevel.value + 1, multiplier: 2);

      Get.snackbar(
        '⭐ Star Level Up!',
        'You reached Star Level ${starLevel.value}',
        duration: const Duration(seconds: 3),
      );

      _grantLevelReward('star', starLevel.value);
    }

    if (!_isMock) {
      await _saveLevels();
    }
  }

  void _grantLevelReward(String type, int level) {
    // Grant rewards based on level milestones
    if (level % 5 == 0) {
      // Every 5 levels
      Get.snackbar(
        '🎁 Milestone Reward!',
        'You received ${level * 100} coins!',
        duration: const Duration(seconds: 3),
      );
    }

    if (level % 10 == 0) {
      // Every 10 levels
      Get.snackbar(
        '🏆 Special Reward!',
        'You unlocked a special badge!',
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> _saveLevels() async {
    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user == null) return;

      await _parseRepo.update('users', user.uid, {
        'userLevel': userLevel.value,
        'userXP': userXP.value,
        'hostLevel': hostLevel.value,
        'hostXP': hostXP.value,
        'starLevel': starLevel.value,
        'starXP': starXP.value,
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to save levels: $e');
    }
  }

  List<LevelReward> getUserLevelRewards() {
    return List.generate(
      50,
      (index) => LevelReward(
        level: index + 1,
        title: 'Level ${index + 1} Reward',
        description: 'Unlock at User Level ${index + 1}',
        icon: _getRewardIcon(index),
        rewardType: 'coins',
        rewardValue: (index + 1) * 100,
      ),
    );
  }

  List<LevelReward> getHostLevelRewards() {
    return List.generate(
      50,
      (index) => LevelReward(
        level: index + 1,
        title: 'Host Level ${index + 1} Reward',
        description: 'Unlock at Host Level ${index + 1}',
        icon: _getRewardIcon(index),
        rewardType: 'diamonds',
        rewardValue: (index + 1) * 50,
      ),
    );
  }

  List<LevelReward> getStarLevelRewards() {
    return List.generate(
      50,
      (index) => LevelReward(
        level: index + 1,
        title: 'Star Level ${index + 1} Reward',
        description: 'Unlock at Star Level ${index + 1}',
        icon: _getRewardIcon(index),
        rewardType: 'badge',
        rewardValue: index + 1,
      ),
    );
  }

  String _getRewardIcon(int index) {
    final icons = ['🪙', '💎', '🏆', '🎁', '⭐', '👑', '🎨', '🖼️'];
    return icons[index % icons.length];
  }

  void changeLevelType(String type) {
    selectedLevelType.value = type;
  }

  String getLevelTitle(String type, int level) {
    if (level < 10) return 'Beginner';
    if (level < 20) return 'Novice';
    if (level < 30) return 'Intermediate';
    if (level < 40) return 'Advanced';
    if (level < 50) return 'Expert';
    if (level < 60) return 'Master';
    if (level < 70) return 'Grandmaster';
    if (level < 80) return 'Legend';
    if (level < 90) return 'Mythic';
    return 'Divine';
  }
}

