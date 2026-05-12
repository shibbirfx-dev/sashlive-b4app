import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/achievement_model.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class AchievementsController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;
  bool get _isMock => MockService.enabled;

  final RxList<AchievementModel> achievements = <AchievementModel>[].obs;
  final RxInt totalPoints = 0.obs;
  final RxBool isLoading = false.obs;
  final RxString selectedCategory = 'All'.obs;

  final List<String> categories = [
    'All',
    'Streaming',
    'Social',
    'Gifting',
    'Gaming',
    'Milestones',
  ];

  StreamSubscription? _achievementsSub;

  @override
  void onInit() {
    super.onInit();
    loadAchievements();
  }

  @override
  void onClose() {
    _achievementsSub?.cancel();
    super.onClose();
  }

  Future<void> loadAchievements() async {
    isLoading.value = true;
    try {
      if (_isMock) {
        _loadMockAchievements();
        return;
      }
      await _loadFromParse();
    } catch (e) {
      debugPrint('[AchievementsController] loadAchievements error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadFromParse() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    try {
      final docs = await _parseRepo.getCollection(
        'user_achievements',
        filters: {'userId': user.uid},
      );

      achievements.assignAll(docs
          .map((d) => AchievementModel.fromMap(d, id: d['objectId']))
          .toList());

      _calculateTotalPoints();
      _startAchievementsListener(user.uid);
    } catch (e) {
      debugPrint('[AchievementsController] _loadFromParse error: $e');
    }
  }
  
  void _startAchievementsListener(String userId) {
    _achievementsSub?.cancel();
    _achievementsSub = _parseRepo.collectionStream(
      'user_achievements',
      filters: {'userId': userId},
    ).listen((docs) {
      achievements.assignAll(docs
          .map((d) => AchievementModel.fromMap(d, id: d['objectId']))
          .toList());
      _calculateTotalPoints();
    });
  }

  void _loadMockAchievements() {
    achievements.assignAll([
      // Streaming
      AchievementModel(
        id: 'first_live',
        title: 'First Broadcast',
        description: 'Go live for the first time',
        icon: Icons.videocam_rounded,
        color: const Color(0xFFFF4D8D),
        progress: 1,
        target: 1,
        points: 500,
        isUnlocked: true,
        category: 'Streaming',
        rarity: 'common',
      ),
      AchievementModel(
        id: 'stream_10h',
        title: 'Dedicated Streamer',
        description: 'Stream for a total of 10 hours',
        icon: Icons.timer_rounded,
        color: const Color(0xFFFF8C42),
        progress: 7,
        target: 10,
        points: 2000,
        isUnlocked: false,
        category: 'Streaming',
        rarity: 'rare',
      ),
      // Social
      AchievementModel(
        id: 'followers_100',
        title: 'Rising Star',
        description: 'Reach 100 followers',
        icon: Icons.star_rounded,
        color: const Color(0xFFFFD700),
        progress: 100,
        target: 100,
        points: 1000,
        isUnlocked: true,
        category: 'Social',
        rarity: 'common',
      ),
      AchievementModel(
        id: 'influencer_1000',
        title: 'Influencer',
        description: 'Reach 1,000 followers',
        icon: Icons.trending_up_rounded,
        color: const Color(0xFFFF4D8D),
        progress: 450,
        target: 1000,
        points: 5000,
        isUnlocked: false,
        category: 'Social',
        rarity: 'epic',
      ),
      // Gifting
      AchievementModel(
        id: 'gift_king',
        title: 'Gift King',
        description: 'Send 10,000 coins worth of gifts',
        icon: Icons.card_giftcard_rounded,
        color: const Color(0xFF00C9FF),
        progress: 2500,
        target: 10000,
        points: 10000,
        isUnlocked: false,
        category: 'Gifting',
        rarity: 'legendary',
      ),
      // Gaming
      AchievementModel(
        id: 'win_10_ludo',
        title: 'Ludo Master',
        description: 'Win 10 matches of Ludo',
        icon: Icons.grid_view_rounded,
        color: const Color(0xFF92FE9D),
        progress: 8,
        target: 10,
        points: 1500,
        isUnlocked: false,
        category: 'Gaming',
        rarity: 'rare',
      ),
    ]);

    _calculateTotalPoints();
  }

  void _calculateTotalPoints() {
    totalPoints.value = achievements
        .where((a) => a.isUnlocked)
        .fold(0, (sum, a) => sum + a.points);
  }

  List<AchievementModel> get filteredAchievements {
    if (selectedCategory.value == 'All') return achievements;
    return achievements.where((a) => a.category == selectedCategory.value).toList();
  }

  void changeCategory(String category) {
    selectedCategory.value = category;
  }

  Future<void> updateProgress(String id, int progress) async {
    final idx = achievements.indexWhere((a) => a.id == id);
    if (idx == -1) return;

    final achievement = achievements[idx];
    final newProgress = progress.clamp(0, achievement.target);
    final isNowUnlocked = newProgress >= achievement.target;

    achievements[idx] = achievement.copyWith(
      progress: newProgress,
      isUnlocked: achievement.isUnlocked || isNowUnlocked,
      unlockedAt: (isNowUnlocked && !achievement.isUnlocked) ? DateTime.now() : achievement.unlockedAt,
    );

    _calculateTotalPoints();

    if (!_isMock) {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null) {
        await _parseRepo.update('user_achievements', achievement.id, {
          'progress': newProgress,
          'isUnlocked': achievements[idx].isUnlocked,
          if (isNowUnlocked && !achievement.isUnlocked) 
            'unlockedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        });
      }
    }

    if (isNowUnlocked && !achievement.isUnlocked) {
      Get.snackbar(
        '🎉 Achievement Unlocked!',
        achievement.title,
        backgroundColor: Colors.amber,
        colorText: Colors.black,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

