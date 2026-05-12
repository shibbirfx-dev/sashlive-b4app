import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/constants/app_strings.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import 'package:sashlive/core/models/mission_model.dart';
import '../controllers/missions_controller.dart';

/// Missions Screen - Daily, weekly, and special missions for earning
class MissionsScreen extends GetView<MissionsController> {
  const MissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(
            'Missions',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(25),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: TabBar(
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: AppColors.primaryGradient,
                  ),
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.normal,
                    fontSize: 13,
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white54,
                  tabs: const [
                    Tab(text: 'Daily'),
                    Tab(text: 'Weekly'),
                    Tab(text: 'Bonus'),
                    Tab(text: 'Special'),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildMissionList(controller.dailyMissions, 'daily'),
            _buildMissionList(controller.weeklyMissions, 'weekly'),
            _buildMissionList(controller.bonusMissions, 'bonus'),
            _buildMissionList(controller.specialMissions, 'special'),
          ],
        ),
      ),
    );
  }

  Widget _buildMissionList(RxList<MissionModel> missions, String type) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => controller.loadMissions(),
      child: Obx(
        () {
          // Show loading only while controller is actively loading
          if (controller.isLoading.value && missions.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (missions.isEmpty) {
            final emptyData = _emptyStateData(type);
            return _buildEmptyState(
              emptyData.$1,
              emptyData.$2,
              emptyData.$3,
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              if (type == 'daily')
                _buildProgressCard(
                  'Daily Progress',
                  controller.dailyProgress.value,
                  missions.length,
                  'Resets in ${controller.dailyResetTime.value}',
                )
              else if (type == 'weekly')
                _buildProgressCard(
                  'Weekly Progress',
                  controller.weeklyProgress.value,
                  missions.length,
                  'Resets in ${controller.weeklyResetTime.value}',
                )
              else if (type == 'bonus')
                _buildHeaderBanner(
                  'Bonus Missions',
                  'Complete for extra rewards!',
                  Icons.emoji_events,
                  AppColors.vipGold,
                )
              else if (type == 'special')
                _buildHeaderBanner(
                  'Special Events',
                  'Limited time missions with huge rewards',
                  Icons.star,
                  Colors.purple,
                ),
              const SizedBox(height: 20),
              ...missions.map((mission) => _buildMissionCard(mission)),
            ],
          );
        },
      ),
    );
  }

  /// Returns (title, subtitle, icon) for each empty tab.
  (String, String, IconData) _emptyStateData(String type) {
    switch (type) {
      case 'daily':
        return (
          'No Daily Missions',
          'Pull down to refresh your daily missions.',
          Icons.today_rounded,
        );
      case 'weekly':
        return (
          'No Weekly Missions',
          'Pull down to refresh your weekly missions.',
          Icons.date_range_rounded,
        );
      case 'bonus':
        return (
          'No Bonus Missions',
          'Bonus missions unlock as you level up.',
          Icons.emoji_events_rounded,
        );
      default:
        return (
          'No Special Missions',
          'Check back later for limited time events!',
          Icons.star_outline_rounded,
        );
    }
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBanner(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.2),
            color.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(
    String title,
    int completed,
    int total,
    String resetInfo,
  ) {
    final progress = (total > 0 ? completed / total : 0.0).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$completed/$total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final barWidth = constraints.maxWidth * progress.clamp(0.0, 1.0);
              return Stack(
                children: [
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    height: 12,
                    width: barWidth,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                completed >= total && total > 0
                    ? Icons.check_circle_rounded
                    : Icons.timer_outlined,
                color: Colors.white70,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                completed >= total && total > 0
                    ? 'All missions completed! 🎉'
                    : resetInfo,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMissionCard(MissionModel mission) {
    final progressPercent =
        mission.target > 0 ? mission.progress / mission.target : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: mission.isCompleted
              ? AppColors.primary.withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: 0.05),
          width: mission.isCompleted ? 1.5 : 1,
        ),
        boxShadow: [
          if (mission.isCompleted && !mission.isClaimed)
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 10,
              spreadRadius: 2,
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: mission.isCompleted
                      ? AppColors.primaryGradient
                      : LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.1),
                            Colors.white.withValues(alpha: 0.05),
                          ],
                        ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  _getMissionIcon(mission.category),
                  color: mission.isCompleted ? Colors.white : Colors.white38,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mission.description,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress section — only show when not yet completed
          if (!mission.isCompleted && !mission.isClaimed)
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${mission.progress}/${mission.target}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progressPercent,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.05),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          // Reward and action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.vipGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: AppColors.vipGold,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '+${mission.reward}',
                      style: const TextStyle(
                        color: AppColors.vipGold,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (mission.bonusReward != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        '(+${mission.bonusReward})',
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (mission.isCompleted && !mission.isClaimed)
                GradientButton(
                  text: 'Claim',
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    controller.claimMission(mission.id);
                  },
                  width: 90,
                  height: 36,
                )
              else if (mission.isClaimed)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: Colors.green.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'Claimed',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              else
                InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _showMissionDetails(mission);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Details',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(Icons.chevron_right_rounded,
                            color: AppColors.primary, size: 16),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getMissionIcon(String? category) {
    switch (category) {
      case 'live':
        return Icons.videocam_rounded;
      case 'gift':
        return Icons.card_giftcard_rounded;
      case 'follow':
        return Icons.person_add_rounded;
      case 'share':
        return Icons.share_rounded;
      case 'comment':
        return Icons.comment_rounded;
      case 'watch':
        return Icons.visibility_rounded;
      case 'post':
        return Icons.photo_library_rounded;
      case 'invite':
        return Icons.group_add_rounded;
      case 'recharge':
        return Icons.monetization_on_rounded;
      default:
        return Icons.flag_rounded;
    }
  }

  void _showMissionDetails(MissionModel mission) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(_getMissionIcon(mission.category), color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                mission.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mission.description,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7), height: 1.5),
            ),
            const SizedBox(height: 20),
            const Text(
              'Requirements:',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              mission.instructions ??
                  'Complete the mission by fulfilling the target count in the ${mission.category} category.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.vipGold.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(15),
                border:
                    Border.all(color: AppColors.vipGold.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events_rounded,
                      color: AppColors.vipGold),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Reward',
                        style: TextStyle(color: Colors.white54, fontSize: 10),
                      ),
                      Text(
                        '${mission.reward + (mission.bonusReward ?? 0)} ${AppStrings.sashCoins}',
                        style: const TextStyle(
                          color: AppColors.vipGold,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Got it',
              style: TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
