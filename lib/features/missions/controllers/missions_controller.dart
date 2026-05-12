import 'dart:async';
import 'package:get/get.dart';
import 'package:sashlive/core/models/mission_model.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../wallet/controllers/wallet_controller.dart';

class MissionsController extends GetxController {
  final _db = ParseRepository.to;
  final RxList<MissionModel> dailyMissions = <MissionModel>[].obs;
  final RxList<MissionModel> weeklyMissions = <MissionModel>[].obs;
  final RxList<MissionModel> bonusMissions = <MissionModel>[].obs;
  final RxList<MissionModel> specialMissions = <MissionModel>[].obs;

  final RxInt dailyProgress = 0.obs;
  final RxInt weeklyProgress = 0.obs;
  final RxString dailyResetTime = ''.obs;
  final RxString weeklyResetTime = ''.obs;
  final RxBool isLoading = false.obs;

  Timer? _resetTimer;

  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    _calculateResetTimes();
    // Load missions when user is available
    ever(Get.find<AuthController>().currentUser, (user) {
      if (user != null && dailyMissions.isEmpty) loadMissions();
    });
    if (Get.find<AuthController>().currentUser.value != null) {
      loadMissions();
    }
  }

  Future<void> loadMissions() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      if (_isMock) {
        _loadMockMissions();
        return;
      }
      await _loadFromParse();
    } catch (e) {
      Get.log('MissionsController error: $e');
      _loadMockMissions();
    } finally {
      isLoading.value = false;
    }
  }

  void _loadMockMissions() {
    dailyMissions.value = [
      MissionModel(
        id: 'dm_001',
        type: 'daily',
        category: 'live',
        title: 'Go Live for 2 Hours',
        description: 'Stream for at least 2 hours today',
        target: 120,
        progress: 45,
        reward: 20000,
        isCompleted: false,
        isClaimed: false,
      ),
      MissionModel(
        id: 'dm_002',
        type: 'daily',
        category: 'gift',
        title: 'Receive 10 Gifts',
        description: 'Get 10 gifts from viewers',
        target: 10,
        progress: 7,
        reward: 5000,
        isCompleted: false,
        isClaimed: false,
      ),
      MissionModel(
        id: 'dm_003',
        type: 'daily',
        category: 'follow',
        title: 'Gain 5 New Followers',
        description: 'Get 5 new followers today',
        target: 5,
        progress: 5,
        reward: 3000,
        isCompleted: true,
        isClaimed: false,
      ),
    ];
    weeklyMissions.value = [
      MissionModel(
        id: 'wm_001',
        type: 'weekly',
        category: 'live',
        title: 'Stream 7 Days in a Row',
        description: 'Go live every day this week',
        target: 7,
        progress: 3,
        reward: 100000,
        bonusReward: 50000,
        isCompleted: false,
        isClaimed: false,
      ),
      MissionModel(
        id: 'wm_002',
        type: 'weekly',
        category: 'follow',
        title: 'Gain 50 New Followers',
        description: 'Grow your audience by 50 followers this week',
        target: 50,
        progress: 22,
        reward: 30000,
        isCompleted: false,
        isClaimed: false,
      ),
      MissionModel(
        id: 'wm_003',
        type: 'weekly',
        category: 'comment',
        title: 'Leave 20 Comments',
        description: 'Comment on 20 different posts or streams',
        target: 20,
        progress: 20,
        reward: 10000,
        isCompleted: true,
        isClaimed: true,
      ),
    ];
    bonusMissions.value = [
      MissionModel(
        id: 'bm_001',
        type: 'bonus',
        category: 'gift',
        title: 'Earn 100,000 Points',
        description: 'Earn 100,000 points from gifts this week',
        target: 100000,
        progress: 28000,
        reward: 50000,
        isCompleted: false,
        isClaimed: false,
      ),
      MissionModel(
        id: 'bm_002',
        type: 'bonus',
        category: 'watch',
        title: 'Watch 10 Live Streams',
        description: 'Watch 10 different live streams today',
        target: 10,
        progress: 4,
        reward: 8000,
        isCompleted: false,
        isClaimed: false,
      ),
      MissionModel(
        id: 'bm_003',
        type: 'bonus',
        category: 'share',
        title: 'Share 5 Posts',
        description: 'Share 5 posts to your social media',
        target: 5,
        progress: 5,
        reward: 3000,
        isCompleted: true,
        isClaimed: false,
      ),
    ];
    specialMissions.value = [
      MissionModel(
        id: 'sm_001',
        type: 'special',
        category: 'live',
        title: '🎉 Weekend Warrior',
        description: 'Go live for 3 hours this weekend',
        instructions:
            'Stream for a total of 3 hours between Saturday and Sunday to claim this special reward.',
        target: 180,
        progress: 0,
        reward: 200000,
        bonusReward: 100000,
        isCompleted: false,
        isClaimed: false,
      ),
      MissionModel(
        id: 'sm_002',
        type: 'special',
        category: 'gift',
        title: '💎 Gift King',
        description: 'Receive 50 gifts in a single stream',
        instructions:
            'Receive 50 or more gifts during one live session to unlock this exclusive reward.',
        target: 50,
        progress: 12,
        reward: 500000,
        bonusReward: 250000,
        isCompleted: false,
        isClaimed: false,
      ),
    ];
    dailyProgress.value = dailyMissions.where((m) => m.isCompleted).length;
    weeklyProgress.value = weeklyMissions.where((m) => m.isCompleted).length;
  }

  Future<void> _loadFromParse() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    try {
      final dailyMissionsList = await _db.getCollection('Mission', where: [
        ['userId', '==', user.uid],
        ['type', '==', 'daily']
      ]);

      final weeklyMissionsList = await _db.getCollection('Mission', where: [
        ['userId', '==', user.uid],
        ['type', '==', 'weekly']
      ]);

      if (dailyMissionsList.isEmpty && weeklyMissionsList.isEmpty) {
        // First time — seed missions from template
        _loadMockMissions();
        await _seedMissionsToParse(user.uid);
        return;
      }

      dailyMissions.value = dailyMissionsList
          .map((d) => MissionModel.fromMap(d, id: d['objectId']))
          .toList();
      weeklyMissions.value = weeklyMissionsList
          .map((d) => MissionModel.fromMap(d, id: d['objectId']))
          .toList();

      dailyProgress.value = dailyMissions.where((m) => m.isCompleted).length;
      weeklyProgress.value = weeklyMissions.where((m) => m.isCompleted).length;
    } catch (e) {
      Get.log('MissionsController Parse error: $e');
      _loadMockMissions();
    }
  }

  Future<void> _seedMissionsToParse(String userId) async {
    try {
      for (final m in dailyMissions) {
        await _db.addDoc('Mission', {
          'userId': userId,
          ...m.toMap(),
        });
      }
      for (final m in weeklyMissions) {
        await _db.addDoc('Mission', {
          'userId': userId,
          ...m.toMap(),
        });
      }
    } catch (e) {
      Get.log('MissionsController seed error: $e');
    }
  }

  Future<void> claimMission(String missionId) async {
    // Find in all lists
    for (final list in [
      dailyMissions,
      weeklyMissions,
      bonusMissions,
      specialMissions,
    ]) {
      final idx = list.indexWhere((m) => m.id == missionId);
      if (idx >= 0) {
        final mission = list[idx];
        if (!mission.isCompleted || mission.isClaimed) {
          return;
        }

        final updated = mission.copyWith(isClaimed: true);
        list[idx] = updated;

        final reward = mission.reward + (mission.bonusReward ?? 0);

        // Award coins in mock mode
        if (_isMock) {
          if (Get.isRegistered<WalletController>()) {
            Get.find<WalletController>().coins.value += reward;
          }
        }

        // Persist to Parse in production
        if (!_isMock) {
          final user = Get.find<AuthController>().currentUser.value;
          if (user != null) {
            try {
              await _db.updateDoc('Mission', missionId, {'isClaimed': true});
              if (reward > 0) {
                final userData = await _db.getDoc('User', user.uid);
                final coins = (userData?['coins'] as num?)?.toInt() ?? 0;
                await _db.updateDoc('User', user.uid, {'coins': coins + reward});
                
                await _db.addDoc('Transaction', {
                  'userId': user.uid,
                  'type': 'mission_reward',
                  'amount': reward,
                  'description': 'Mission reward: ${mission.title}',
                  'missionId': missionId,
                  'createdAt': DateTime.now().toIso8601String(),
                });
              }
              // Sync local wallet
              if (Get.isRegistered<WalletController>()) {
                Get.find<WalletController>().coins.value += reward;
              }
            } catch (e) {
              Get.log('[MissionsController] claimMission error: $e');
            }
          }
        }

        Get.snackbar(
          '🎉 Mission Claimed!',
          'You earned $reward points!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.success,
          colorText: AppColors.white,
        );
        return;
      }
    }
  }

  Future<void> updateMissionProgress(String category, int amount) async {
    final user = _isMock ? null : Get.find<AuthController>().currentUser.value;

    for (final list in [dailyMissions, weeklyMissions, bonusMissions]) {
      for (int i = 0; i < list.length; i++) {
        final m = list[i];
        if (m.category == category && !m.isCompleted) {
          final newProgress = m.progress + amount;
          final isCompleted = newProgress >= m.target;
          final updated = m.copyWith(
            progress: newProgress,
            isCompleted: isCompleted,
          );
          list[i] = updated;

          // Persist to Parse
          if (!_isMock && user != null) {
            _db.updateDoc('Mission', m.id, {
              'progress': newProgress,
              'isCompleted': isCompleted,
            }).catchError((e) =>
                    Get.log('[MissionsController] progress update error: $e'));
          }
        }
      }
    }
    dailyProgress.value = dailyMissions.where((m) => m.isCompleted).length;
    weeklyProgress.value = weeklyMissions.where((m) => m.isCompleted).length;
  }

  void _calculateResetTimes() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final dailyDiff = tomorrow.difference(now);
    dailyResetTime.value = '${dailyDiff.inHours}h ${dailyDiff.inMinutes % 60}m';
    final daysUntilMonday = (8 - now.weekday) % 7;
    final nextMonday = DateTime(
      now.year,
      now.month,
      now.day + (daysUntilMonday == 0 ? 7 : daysUntilMonday),
    );
    final weeklyDiff = nextMonday.difference(now);
    weeklyResetTime.value = '${weeklyDiff.inDays}d ${weeklyDiff.inHours % 24}h';
    _resetTimer = Timer(const Duration(minutes: 1), _calculateResetTimes);
  }

  @override
  void onClose() {
    _resetTimer?.cancel();
    super.onClose();
  }
}
