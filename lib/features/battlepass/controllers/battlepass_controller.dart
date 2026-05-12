import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';

class BattlePassReward {
  final int tier;
  final String title;
  final String description;
  final String icon;
  final bool isPremium;
  final bool isUnlocked;
  final bool isClaimed;
  final String rewardType; // 'coins', 'gift', 'frame', 'badge', etc.
  final int rewardValue;

  BattlePassReward({
    required this.tier,
    required this.title,
    required this.description,
    required this.icon,
    this.isPremium = false,
    this.isUnlocked = false,
    this.isClaimed = false,
    required this.rewardType,
    required this.rewardValue,
  });

  factory BattlePassReward.fromMap(Map<String, dynamic> map) {
    return BattlePassReward(
      tier: (map['tier'] as num?)?.toInt() ?? 0,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      icon: map['icon'] as String? ?? '🎁',
      isPremium: map['isPremium'] as bool? ?? false,
      isUnlocked: map['isUnlocked'] as bool? ?? false,
      isClaimed: map['isClaimed'] as bool? ?? false,
      rewardType: map['rewardType'] as String? ?? 'coins',
      rewardValue: (map['rewardValue'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tier': tier,
      'title': title,
      'description': description,
      'icon': icon,
      'isPremium': isPremium,
      'isUnlocked': isUnlocked,
      'isClaimed': isClaimed,
      'rewardType': rewardType,
      'rewardValue': rewardValue,
    };
  }

  BattlePassReward copyWith({
    bool? isUnlocked,
    bool? isClaimed,
  }) {
    return BattlePassReward(
      tier: tier,
      title: title,
      description: description,
      icon: icon,
      isPremium: isPremium,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isClaimed: isClaimed ?? this.isClaimed,
      rewardType: rewardType,
      rewardValue: rewardValue,
    );
  }
}

class BattlePassController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;
  bool get _isMock => MockService.enabled;

  final RxInt currentTier = 0.obs;
  final RxInt currentXP = 0.obs;
  final RxInt xpForNextTier = 1000.obs;
  final RxBool hasPremiumPass = false.obs;
  final RxBool isLoading = false.obs;
  final RxList<BattlePassReward> rewards = <BattlePassReward>[].obs;
  final RxInt daysRemaining = 30.obs;
  final Rx<DateTime?> seasonEndDate = Rx<DateTime?>(null);

  @override
  void onInit() {
    super.onInit();
    loadBattlePass();
  }

  double get progressPercentage =>
      xpForNextTier.value > 0 ? (currentXP.value / xpForNextTier.value) : 0;

  Future<void> loadBattlePass() async {
    if (_isMock) {
      _loadMockBattlePass();
      return;
    }

    try {
      isLoading.value = true;
      final user = Get.find<AuthController>().currentUser.value;
      if (user == null) return;

      final docs = await _parseRepo.getCollection(
        'user_battlepass',
        filters: {'userId': user.uid, 'seasonId': 'season_current'},
        limit: 1,
      );

      if (docs.isNotEmpty) {
        final data = docs.first;
        currentTier.value = (data['currentTier'] as num?)?.toInt() ?? 0;
        currentXP.value = (data['currentXP'] as num?)?.toInt() ?? 0;
        xpForNextTier.value = (data['xpForNextTier'] as num?)?.toInt() ?? 1000;
        hasPremiumPass.value = data['hasPremiumPass'] as bool? ?? false;
        
        final endDateValue = data['seasonEndDate'];
        if (endDateValue is DateTime) {
           seasonEndDate.value = endDateValue;
        } else if (endDateValue is Map && endDateValue['__type'] == 'Date') {
           seasonEndDate.value = DateTime.parse(endDateValue['iso']);
        }

        if (seasonEndDate.value != null) {
          daysRemaining.value =
              seasonEndDate.value!.difference(DateTime.now()).inDays;
        }
      }

      await _loadRewards();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load battle pass: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _loadMockBattlePass() {
    currentTier.value = 12;
    currentXP.value = 450;
    xpForNextTier.value = 1000;
    hasPremiumPass.value = false;
    seasonEndDate.value = DateTime.now().add(const Duration(days: 18));
    daysRemaining.value = 18;

    final List<BattlePassReward> mockRewards = [];
    for (int i = 1; i <= 50; i++) {
      // Free Reward
      mockRewards.add(BattlePassReward(
        tier: i,
        title: _getRewardTitle(i, false),
        description: 'Free Tier $i reward',
        icon: _getRewardIcon(i, false),
        isPremium: false,
        isUnlocked: i <= currentTier.value,
        isClaimed: i < currentTier.value,
        rewardType: _getRewardType(i),
        rewardValue: i * 100,
      ));
      // Premium Reward
      mockRewards.add(BattlePassReward(
        tier: i,
        title: _getRewardTitle(i, true),
        description: 'Premium Tier $i reward',
        icon: _getRewardIcon(i, true),
        isPremium: true,
        isUnlocked: i <= currentTier.value,
        isClaimed: i < currentTier.value && hasPremiumPass.value,
        rewardType: _getRewardType(i + 1),
        rewardValue: i * 250,
      ));
    }
    rewards.value = mockRewards;
  }

  String _getRewardTitle(int tier, bool isPremium) {
    if (tier % 10 == 0) return isPremium ? 'Legendary Frame' : 'Epic Frame';
    if (tier % 5 == 0) return isPremium ? 'Diamond Chest' : 'Gold Chest';
    return isPremium ? 'Big Coin Pack' : 'Small Coin Pack';
  }

  String _getRewardIcon(int tier, bool isPremium) {
    if (tier % 10 == 0) return '🖼️';
    if (tier % 5 == 0) return '🎁';
    return '🪙';
  }

  String _getRewardType(int index) {
    final types = [
      'coins',
      'gift',
      'frame',
      'badge',
      'diamonds',
      'xp',
      'vip',
      'skin'
    ];
    return types[index % types.length];
  }

  Future<void> _loadRewards() async {
    try {
      final docs = await _parseRepo.getCollection(
        'battlepass_rewards',
        filters: {'seasonId': 'season_current'},
        orderBy: 'tier',
      );

      rewards.value = docs
          .map((d) => BattlePassReward.fromMap(d))
          .toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load rewards: $e');
    }
  }

  Future<void> addXP(int xp) async {
    currentXP.value += xp;

    while (currentXP.value >= xpForNextTier.value) {
      currentXP.value -= xpForNextTier.value;
      currentTier.value++;
      _unlockTierRewards(currentTier.value);
      Get.snackbar(
        '🎉 Level Up!',
        'You reached Level ${currentTier.value}',
        backgroundColor: Colors.green.withValues(alpha: 0.8),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }

    if (!_isMock) {
      await _saveBattlePassProgress();
    }
  }

  void _unlockTierRewards(int tier) {
    for (var i = 0; i < rewards.length; i++) {
      if (rewards[i].tier == tier) {
        rewards[i] = rewards[i].copyWith(isUnlocked: true);
      }
    }
  }

  Future<void> _saveBattlePassProgress() async {
    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user == null) return;

      final docs = await _parseRepo.getCollection(
        'user_battlepass',
        filters: {'userId': user.uid, 'seasonId': 'season_current'},
        limit: 1,
      );

      final data = {
        'userId': user.uid,
        'seasonId': 'season_current',
        'currentTier': currentTier.value,
        'currentXP': currentXP.value,
        'xpForNextTier': xpForNextTier.value,
        'hasPremiumPass': hasPremiumPass.value,
      };

      if (docs.isNotEmpty) {
        await _parseRepo.update('user_battlepass', docs.first['objectId'], data);
      } else {
        await _parseRepo.create('user_battlepass', data);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save progress: $e');
    }
  }

  Future<void> purchasePremiumPass() async {
    isLoading.value = true;
    await Future.delayed(const Duration(seconds: 1)); // Simulate processing
    hasPremiumPass.value = true;
    isLoading.value = false;
    Get.snackbar(
      '👑 Premium Unlocked!',
      'You now have access to all premium rewards!',
      backgroundColor: const Color(0xFFFFA500),
      colorText: Colors.black,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
    );
    if (!_isMock) {
      await _saveBattlePassProgress();
    }
  }

  Future<void> claimReward(BattlePassReward reward) async {
    if (!reward.isUnlocked) return;
    if (reward.isPremium && !hasPremiumPass.value) return;
    if (reward.isClaimed) return;

    final index = rewards.indexWhere(
        (r) => r.tier == reward.tier && r.isPremium == reward.isPremium);
    if (index != -1) {
      rewards[index] = rewards[index].copyWith(isClaimed: true);
    }

    Get.snackbar(
      '🎁 Reward Claimed!',
      'You received ${reward.title}',
      backgroundColor: Colors.amber,
      colorText: Colors.black,
    );

    // Logic to actually add reward to user profile...
  }

  List<BattlePassReward> getFreeRewards() =>
      rewards.where((r) => !r.isPremium).toList();
  List<BattlePassReward> getPremiumRewards() =>
      rewards.where((r) => r.isPremium).toList();
}
