import 'package:get/get.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/task_model.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../wallet/controllers/wallet_controller.dart';

class TasksController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;

  final RxList<TaskModel> dailyTasks = <TaskModel>[].obs;
  final RxList<TaskModel> weeklyTasks = <TaskModel>[].obs;
  final RxList<TaskModel> achievements = <TaskModel>[].obs;
  final RxBool isLoading = false.obs;

  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    // Load tasks when user becomes available
    ever(Get.find<AuthController>().currentUser, (user) {
      if (user != null && dailyTasks.isEmpty) loadTasks();
    });
    // Load immediately if user already logged in
    if (Get.find<AuthController>().currentUser.value != null) {
      loadTasks();
    }
  }

  Future<void> loadTasks() async {
    isLoading.value = true;
    try {
      if (_isMock) {
        await _loadMockTasks();
        return;
      }
      await _loadFromParse();
    } catch (e) {
      Get.log('TasksController error: $e');
      // Fallback to defaults on any error
      dailyTasks.value = TaskModel.getDefaultDailyTasks();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadMockTasks() async {
    await Future.delayed(const Duration(milliseconds: 300));
    dailyTasks.value = TaskModel.getDefaultDailyTasks();
    weeklyTasks.value = TaskModel.getDefaultWeeklyTasks();
    achievements.value = TaskModel.getDefaultAchievements();
  }

  Future<void> _loadFromParse() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    try {
      final uid = user.uid;

      // Load all user tasks
      final allTasks = await _parseRepo.getCollection(
        'UserTask',
        where: [['userId', '==', uid]],
      );

      if (allTasks.isEmpty) {
        // First time — seed from defaults
        await _seedTasksToParse(uid);
        return;
      }

      dailyTasks.value = allTasks
          .where((d) => d['type'] == 'daily')
          .map((d) => TaskModel.fromMap({...d, 'id': d['objectId']}))
          .toList();
      weeklyTasks.value = allTasks
          .where((d) => d['type'] == 'weekly')
          .map((d) => TaskModel.fromMap({...d, 'id': d['objectId']}))
          .toList();
      achievements.value = allTasks
          .where((d) => d['type'] == 'achievement')
          .map((d) => TaskModel.fromMap({...d, 'id': d['objectId']}))
          .toList();
    } catch (e) {
      Get.log('[TasksController] _loadFromParse error: $e');
      dailyTasks.value = TaskModel.getDefaultDailyTasks();
      weeklyTasks.value = TaskModel.getDefaultWeeklyTasks();
      achievements.value = TaskModel.getDefaultAchievements();
    }
  }

  Future<void> _seedTasksToParse(String uid) async {
    final defaults = [
      ...TaskModel.getDefaultDailyTasks(),
      ...TaskModel.getDefaultWeeklyTasks(),
      ...TaskModel.getDefaultAchievements(),
    ];
    
    for (final task in defaults) {
      await _parseRepo.create('UserTask', {
        ...task.toMap(),
        'userId': uid,
      });
    }
    
    dailyTasks.value = TaskModel.getDefaultDailyTasks();
    weeklyTasks.value = TaskModel.getDefaultWeeklyTasks();
    achievements.value = TaskModel.getDefaultAchievements();
  }

  Future<void> updateTaskProgress(String taskId, int increment) async {
    final idx = dailyTasks.indexWhere((t) => t.id == taskId);
    if (idx < 0) return;

    final task = dailyTasks[idx];
    final newValue = (task.currentValue + increment).clamp(0, task.targetValue);
    final newStatus = newValue >= task.targetValue
        ? TaskStatus.completed
        : TaskStatus.inProgress;

    final completedAt = newStatus == TaskStatus.completed ? DateTime.now() : task.completedAt;

    dailyTasks[idx] = task.copyWith(
      currentValue: newValue,
      status: newStatus,
      completedAt: completedAt,
    );

    if (!_isMock) {
      final uid = Get.find<AuthController>().currentUser.value?.uid;
      if (uid != null) {
        _parseRepo.update('UserTask', taskId, {
          'currentValue': newValue,
          'status': newStatus.name,
          if (newStatus == TaskStatus.completed)
            'completedAt': DateTime.now(),
        }).catchError((e) =>
                Get.log('[TasksController] updateTaskProgress error: $e'));
      }
    }
  }

  Future<void> claimReward(TaskModel task) async {
    if (!task.canClaim) return;

    final idx = dailyTasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) {
      dailyTasks[idx] = task.copyWith(
        status: TaskStatus.claimed,
        claimedAt: DateTime.now(),
      );
    }

    Get.snackbar(
      '🎉 Reward Claimed!',
      'You received ${task.rewardCoins} coins'
          '${task.rewardDiamonds > 0 ? ' and ${task.rewardDiamonds} diamonds' : ''}',
      backgroundColor: AppColors.success,
      colorText: AppColors.white,
      duration: const Duration(seconds: 3),
    );

    if (!_isMock) {
      final uid = Get.find<AuthController>().currentUser.value?.uid;
      if (uid != null) {
        try {
          // Call Parse Cloud Code for atomic transaction
          final response = await ParseCloudFunction('claimTaskReward')
              .execute(parameters: {'taskId': task.id});

          if (response.success && response.result != null) {
            // Sync local wallet
            if (Get.isRegistered<WalletController>()) {
              final wallet = Get.find<WalletController>();
              wallet.coins.value = (response.result['newCoins'] as num?)?.toInt() ?? wallet.coins.value;
              wallet.diamonds.value = (response.result['newDiamonds'] as num?)?.toInt() ?? wallet.diamonds.value;
            }
          } else {
            throw response.error?.message ?? 'Failed to claim reward';
          }
        } catch (e) {
          Get.log('[TasksController] claimReward error: $e');
          Get.snackbar('Error', 'Failed to claim reward');
        }
      }
    }
  }

  int get completedTasksCount => dailyTasks.where((t) => t.isCompleted).length;

  double get dailyProgress =>
      dailyTasks.isEmpty ? 0 : completedTasksCount / dailyTasks.length;

  int get totalRewards => dailyTasks.fold(
        0,
        (sum, task) => sum + (task.isCompleted ? task.rewardCoins : 0),
      );
}
