import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

import 'package:sashlive/core/constants/app_strings.dart';
import 'package:sashlive/core/models/task_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/tasks_controller.dart';

class TasksScreen extends GetView<TasksController> {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Daily Tasks & Rewards'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(text: 'Daily'),
              Tab(text: 'Weekly'),
              Tab(text: 'Achievements'),
            ],
          ),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // ── Daily Progress Banner ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _DailyProgressCard(controller: controller),
              ),
              const SizedBox(height: 12),
              // ── Tab Content ────────────────────────────────────────────
              Expanded(
                child: TabBarView(
                  children: [
                    _TaskList(
                      tasks: controller.dailyTasks,
                      onClaim: controller.claimReward,
                    ),
                    _TaskList(
                      tasks: controller.weeklyTasks,
                      onClaim: controller.claimReward,
                    ),
                    _TaskList(
                      tasks: controller.achievements,
                      onClaim: controller.claimReward,
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ── Daily Progress Banner ──────────────────────────────────────────────────────

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({required this.controller});

  final TasksController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daily Progress',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${controller.completedTasksCount}/${controller.dailyTasks.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearPercentIndicator(
            padding: EdgeInsets.zero,
            lineHeight: 12,
            percent: controller.dailyProgress,
            backgroundColor: Colors.white24,
            progressColor: Colors.white,
            barRadius: const Radius.circular(6),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.monetization_on,
                color: AppColors.coinGold,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Total Rewards: ${controller.totalRewards} ${AppStrings.sashCoins}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Task List ──────────────────────────────────────────────────────────────────

class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.tasks,
    required this.onClaim,
  });

  final List<TaskModel> tasks;
  final Future<void> Function(TaskModel) onClaim;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const Center(
        child: Text(
          'No tasks available',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        return _TaskCard(task: tasks[index], onClaim: onClaim);
      },
    );
  }
}

// ── Task Card ──────────────────────────────────────────────────────────────────

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onClaim});

  final TaskModel task;
  final Future<void> Function(TaskModel) onClaim;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: task.isCompleted ? AppColors.success : Colors.white12,
          width: task.isCompleted ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // ── Icon ──────────────────────────────────────────────────
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: task.isCompleted
                      ? AppColors.success.withValues(alpha: 0.2)
                      : Colors.white12,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: task.iconUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          task.iconUrl!,
                          width: 28,
                          height: 28,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.task_alt_rounded,
                            color: Colors.white70,
                            size: 24,
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.task_alt_rounded,
                        color: Colors.white70,
                        size: 24,
                      ),
              ),
              const SizedBox(width: 12),
              // ── Title & Description ───────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.description,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // ── Claim / Completed indicator ───────────────────────────
              if (task.canClaim)
                GestureDetector(
                  onTap: () => onClaim(task),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Claim',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
              else if (task.status == TaskStatus.claimed)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 28,
                )
              else if (task.isExpired)
                const Icon(
                  Icons.timer_off_outlined,
                  color: Colors.white38,
                  size: 24,
                ),
            ],
          ),
          const SizedBox(height: 12),
          // ── Progress Bar ──────────────────────────────────────────────
          LinearPercentIndicator(
            padding: EdgeInsets.zero,
            lineHeight: 8,
            percent: task.progress.clamp(0.0, 1.0),
            backgroundColor: Colors.white12,
            progressColor:
                task.isCompleted ? AppColors.success : AppColors.primary,
            barRadius: const Radius.circular(4),
          ),
          const SizedBox(height: 8),
          // ── Progress count & Rewards ──────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${task.currentValue}/${task.targetValue}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.monetization_on,
                    color: AppColors.coinGold,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '+${task.rewardCoins}',
                    style: const TextStyle(
                      color: AppColors.coinGold,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (task.rewardDiamonds > 0) ...[
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.diamond,
                      color: AppColors.diamondBlue,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${task.rewardDiamonds}',
                      style: const TextStyle(
                        color: AppColors.diamondBlue,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
