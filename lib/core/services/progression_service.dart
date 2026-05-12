import 'dart:async';
import 'package:get/get.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';
import 'package:sashlive/features/wallet/controllers/wallet_controller.dart';
import '../mock/mock_service.dart';
import 'parse_repository.dart';

/// Progression Service
/// Handles XP earning, level-ups, badge granting, and rewards
class ProgressionService extends GetxService {
  ParseRepository get _parseRepo => ParseRepository.to;
  
  final RxInt currentXP = 0.obs;
  final RxInt currentLevel = 1.obs;
  final RxList<String> earnedBadges = <String>[].obs;
  final RxMap<String, DateTime> levelUpEvents = <String, DateTime>{}.obs;

  // XP thresholds per level
  static const Map<int, int> _levelThresholds = {
    1: 0,
    2: 100,
    3: 300,
    4: 600,
    5: 1000,
    6: 1500,
    7: 2100,
    8: 2800,
    9: 3600,
    10: 4500,
    11: 5500,
    12: 6600,
    13: 7800,
    14: 9100,
    15: 10500,
    16: 12000,
    17: 13600,
    18: 15300,
    19: 17100,
    20: 20000,
  };

  // Badge definitions
  static const Map<String, BadgeDef> _badges = {
    'first_live': BadgeDef(
      id: 'first_live',
      name: 'First Stream',
      description: 'Hosted your first live stream',
      icon: '🎥',
    ),
    'first_gift': BadgeDef(
      id: 'first_gift',
      name: 'First Gift',
      description: 'Sent your first gift',
      icon: '🎁',
    ),
    'first_follow': BadgeDef(
      id: 'first_follow',
      name: 'Social Butterfly',
      description: 'Followed your first user',
      icon: '👤',
    ),
    '100_followers': BadgeDef(
      id: '100_followers',
      name: 'Getting Popular',
      description: 'Reached 100 followers',
      icon: '⭐',
    ),
    '1000_followers': BadgeDef(
      id: '1000_followers',
      name: 'Rising Star',
      description: 'Reached 1000 followers',
      icon: '🌟',
    ),
    '10_live_hours': BadgeDef(
      id: '10_live_hours',
      name: 'Dedicated Host',
      description: 'Streamed for 10+ hours total',
      icon: '⏱️',
    ),
    '100_gifts_sent': BadgeDef(
      id: '100_gifts_sent',
      name: 'Generous Gifter',
      description: 'Sent 100+ gifts',
      icon: '💎',
    ),
    'vip_member': BadgeDef(
      id: 'vip_member',
      name: 'VIP Member',
      description: 'Became a VIP member',
      icon: '👑',
    ),
    'noble_knight': BadgeDef(
      id: 'noble_knight',
      name: 'Noble Knight',
      description: 'Reached Nobility rank: Knight',
      icon: '⚔️',
    ),
  };

  @override
  void onInit() {
    super.onInit();
    _loadProgression();
  }

  void _loadProgression() {
    if (MockService.enabled) {
      currentXP.value = 1250;
      currentLevel.value = 6;
      earnedBadges.value = ['first_live', 'first_gift', 'first_follow'];
      return;
    }

    final authCtrl = Get.find<AuthController>();
    final user = authCtrl.currentUser.value;
    if (user != null) {
      currentXP.value = user.exp;
      currentLevel.value = _calculateLevel(user.exp);
      earnedBadges.assignAll(List<String>.from(user.badges));
    }
  }

  int _calculateLevel(int xp) {
    int level = 1;
    for (final entry in _levelThresholds.entries) {
      if (xp >= entry.value) {
        level = entry.key;
      }
    }
    return level;
  }

  /// Earn XP from various actions
  Future<void> earnXP(String action, {int? customAmount}) async {
    int amount = customAmount ?? _getXPAmount(action);
    if (amount == 0) return;

    currentXP.value += amount;
    final newLevel = _calculateLevel(currentXP.value);

    if (newLevel > currentLevel.value) {
      _handleLevelUp(currentLevel.value, newLevel);
      currentLevel.value = newLevel;
    }

    // Persist in production
    if (!MockService.enabled) {
      try {
        final user = Get.find<AuthController>().currentUser.value;
        if (user != null) {
          final userData = await _parseRepo.getById('users', user.uid);
          final currentExp = (userData?['exp'] as int? ?? 0);
          
          await _parseRepo.update('users', user.uid, {
            'exp': currentExp + amount,
            'level': currentLevel.value,
          });
        }
      } catch (e) {
        Get.log('[Progression] XP persist error: $e');
      }
    }

    Get.log('[Progression] Earned $amount XP for $action');
  }

  int _getXPAmount(String action) {
    switch (action) {
      case 'watch_live_1min':
        return 1;
      case 'host_live_1min':
        return 2;
      case 'send_gift':
        return 5;
      case 'receive_gift':
        return 3;
      case 'follow_user':
        return 2;
      case 'get_follower':
        return 1;
      case 'share_content':
        return 3;
      case 'daily_checkin':
        return 10;
      case 'complete_profile':
        return 50;
      case 'invite_friend':
        return 20;
      case 'pk_win':
        return 30;
      case 'post_vlog':
        return 15;
      default:
        return 0;
    }
  }

  void _handleLevelUp(int oldLevel, int newLevel) {
    for (int i = oldLevel + 1; i <= newLevel; i++) {
      levelUpEvents['level_$i'] = DateTime.now();
      _grantLevelRewards(i);
    }

    Get.snackbar(
      'Level Up! 🎉',
      'You reached level $newLevel!',
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
    );
  }

  void _grantLevelRewards(int level) {
    final rewards = _getLevelRewards(level);
    if (rewards.coins > 0) {
      try {
        final walletCtrl = Get.find<WalletController>();
        walletCtrl.coins.value += rewards.coins;
        // Keep MockService in sync so both sources of truth agree
        if (MockService.enabled) {
          try {
            Get.find<MockService>().addCoins(rewards.coins);
          } catch (_) {}
        }
      } catch (_) {
        // Wallet not initialized yet
      }
    }

    Get.log('[Progression] Level $level rewards: ${rewards.coins} coins');
  }

  LevelReward _getLevelRewards(int level) {
    // Define rewards per level
    if (level % 5 == 0) {
      return LevelReward(coins: level * 10, gems: 5);
    } else if (level % 3 == 0) {
      return LevelReward(coins: level * 5);
    }
    return LevelReward(coins: level * 2);
  }

  /// Check and grant badges
  Future<void> checkBadge(String badgeId) async {
    if (earnedBadges.contains(badgeId)) return;

    final badge = _badges[badgeId];
    if (badge == null) return;

    earnedBadges.add(badgeId);

    // Persist badge to Parse in production
    if (!MockService.enabled) {
      try {
        final user = Get.find<AuthController>().currentUser.value;
        if (user != null) {
          final userData = await _parseRepo.getById('users', user.uid);
          final currentBadges = List<String>.from(userData?['badges'] ?? []);
          if (!currentBadges.contains(badgeId)) {
            currentBadges.add(badgeId);
            await _parseRepo.update('users', user.uid, {
              'badges': currentBadges,
            });
          }
        }
      } catch (e) {
        Get.log('[Progression] Badge persist error: $e');
      }
    }

    Get.snackbar(
      'Badge Earned! ${badge.icon}',
      'You earned the "${badge.name}" badge!',
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
    );

    Get.log('[Progression] Badge earned: $badgeId');
  }

  /// Get all available badges
  List<BadgeDef> get allBadges => _badges.values.toList();

  /// Get badge by ID
  BadgeDef? getBadge(String id) => _badges[id];

  /// Get XP progress to next level
  double get progressToNextLevel {
    final currentThreshold = _levelThresholds[currentLevel.value] ?? 0;
    final nextThreshold =
        _levelThresholds[currentLevel.value + 1] ?? currentThreshold + 1000;
    final xpInLevel = currentXP.value - currentThreshold;
    final xpNeeded = nextThreshold - currentThreshold;
    return (xpNeeded > 0) ? xpInLevel / xpNeeded : 1.0;
  }

  /// Get XP needed for next level
  int get xpForNextLevel {
    return _levelThresholds[currentLevel.value + 1] ?? currentXP.value + 1000;
  }

  @override
  void onClose() {
    levelUpEvents.clear();
    super.onClose();
  }
}

class BadgeDef {
  final String id;
  final String name;
  final String description;
  final String icon;

  const BadgeDef({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
  });
}

class LevelReward {
  final int coins;
  final int gems;

  LevelReward({this.coins = 0, this.gems = 0});
}
