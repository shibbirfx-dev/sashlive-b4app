import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

// --- Family Tasks Screen ------------------------------------------------------
class FamilyTasksScreen extends StatefulWidget {
  const FamilyTasksScreen({super.key});
  @override
  State<FamilyTasksScreen> createState() => _FamilyTasksScreenState();
}

class _FamilyTasksScreenState extends State<FamilyTasksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  static final _tasks = [
    const _FamilyTask(
        'ft1',
        'Family Stream Marathon',
        'All members stream for 30+ minutes today',
        Icons.videocam_rounded,
        AppColors.primary,
        5000,
        3,
        5,
        false,
        'daily',),
    const _FamilyTask(
        'ft2',
        'Gift Bonanza',
        'Send 100 gifts as a family this week',
        Icons.card_giftcard_rounded,
        Color(0xFFFF4D8D),
        10000,
        67,
        100,
        false,
        'weekly',),
    const _FamilyTask(
        'ft3',
        'New Member Recruit',
        'Invite 2 new members to the family',
        Icons.person_add_rounded,
        AppColors.success,
        3000,
        1,
        2,
        false,
        'weekly',),
    const _FamilyTask(
        'ft4',
        'PK Battle Champions',
        'Win 5 PK battles as a family',
        Icons.sports_kabaddi_rounded,
        Color(0xFF6A11CB),
        8000,
        5,
        5,
        true,
        'weekly',),
    const _FamilyTask(
        'ft5',
        'Top Family Ranking',
        'Reach top 10 in family rankings',
        Icons.emoji_events_rounded,
        AppColors.rankGold,
        20000,
        1,
        1,
        true,
        'monthly',),
    const _FamilyTask(
        'ft6',
        'Daily Check-in',
        'All members check in today',
        Icons.calendar_today_rounded,
        Color(0xFF2575FC),
        1000,
        3,
        5,
        false,
        'daily',),
    const _FamilyTask(
        'ft7',
        'Follower Growth',
        'Gain 500 new followers as a family',
        Icons.trending_up_rounded,
        Color(0xFFFF8C42),
        15000,
        234,
        500,
        false,
        'monthly',),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final family = MockData.families.first;
    final completedCount = _tasks.where((t) => t.isCompleted).length;
    final totalReward =
        _tasks.where((t) => t.isCompleted).fold(0, (s, t) => s + t.reward);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text('Family Tasks',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins',),),
      ),
      body: Column(children: [
        // Header
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: const Color(0xFF6A11CB).withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))
            ],
          ),
          child: Row(children: [
            UserAvatar(url: family.logoUrl ?? '', size: 56),
            const SizedBox(width: 16),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(family.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Poppins')),
                  Text('$completedCount of ${_tasks.length} tasks completed',
                      style: const TextStyle(color: Colors.white70, fontSize: 12, fontFamily: 'Poppins')),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: completedCount / _tasks.length,
                      minHeight: 8,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ],),),
            const SizedBox(width: 16),
            Column(children: [
              const Icon(Icons.monetization_on_rounded, color: Color(0xFFFFD700), size: 20),
              const SizedBox(height: 4),
              Text(_fmt(totalReward),
                  style: const TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',),),
              const Text('earned',
                  style: TextStyle(color: Colors.white70, fontSize: 10, fontFamily: 'Poppins')),
            ],),
          ],),
        ),
        // Tabs
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: TabBar(
            controller: _tabCtrl,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: AppColors.primaryGradient,
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.grey,
            labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, fontFamily: 'Poppins'),
            tabs: const [
              Tab(text: 'Daily'),
              Tab(text: 'Weekly'),
              Tab(text: 'Monthly'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              _TaskList(
                  tasks: _tasks.where((t) => t.period == 'daily').toList(),
                  onComplete: _completeTask,),
              _TaskList(
                  tasks: _tasks.where((t) => t.period == 'weekly').toList(),
                  onComplete: _completeTask,),
              _TaskList(
                  tasks: _tasks.where((t) => t.period == 'monthly').toList(),
                  onComplete: _completeTask,),
            ],
          ),
        ),
      ],),
    );
  }

  void _completeTask(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx >= 0 &&
        !_tasks[idx].isCompleted &&
        _tasks[idx].progress >= _tasks[idx].target) {
      setState(() => _tasks[idx] = _FamilyTask(
            _tasks[idx].id,
            _tasks[idx].title,
            _tasks[idx].description,
            _tasks[idx].icon,
            _tasks[idx].color,
            _tasks[idx].reward,
            _tasks[idx].progress,
            _tasks[idx].target,
            true,
            _tasks[idx].period,
          ),);
      HapticFeedback.mediumImpact();
      Get.snackbar('✨ Task Completed!',
          'Your family earned ${_fmt(_tasks[idx].reward)} coins!',
          backgroundColor: AppColors.success,
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
          duration: const Duration(seconds: 3),);
    }
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _TaskList extends StatelessWidget {
  final List<_FamilyTask> tasks;
  final Function(String) onComplete;
  const _TaskList({required this.tasks, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const Center(
          child: Text('No tasks for this period',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontFamily: 'Poppins'),),);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: tasks.length,
      itemBuilder: (_, i) {
        final task = tasks[i];
        final progress = (task.progress / task.target).clamp(0.0, 1.0);
        final isClaimable = !task.isCompleted && task.progress >= task.target;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: task.isCompleted ? task.color.withValues(alpha: 0.05) : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: task.isCompleted ? task.color.withValues(alpha: 0.3) : AppColors.border,
                width: task.isCompleted ? 1.5 : 1,),
          ),
          child: Column(children: [
            Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                    color: task.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),),
                child: Icon(task.icon, color: task.color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(task.title,
                        style: TextStyle(
                            color: task.isCompleted ? task.color : AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Poppins')),
                    Text(task.description,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontFamily: 'Poppins')),
                  ],),),
              const SizedBox(width: 10),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Row(children: [
                  const Icon(Icons.monetization_on_rounded, color: Color(0xFFFFD700), size: 14),
                  const SizedBox(width: 3),
                  Text(_fmt(task.reward),
                      style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Poppins')),
                ],),
                const SizedBox(height: 6),
                if (task.isCompleted)
                  const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 22,)
                else if (isClaimable)
                  GestureDetector(
                    onTap: () => onComplete(task.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 6)]),
                      child: const Text('Claim',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
                    ),
                  ),
              ],),
            ],),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${task.progress} / ${task.target}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
              Text('${(progress * 100).toInt()}%',
                  style: TextStyle(color: task.color, fontSize: 11, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
            ],),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(task.isCompleted ? AppColors.success : task.color),
              ),
            ),
          ],),
        );
      },
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _FamilyTask {
  final String id, title, description, period;
  final IconData icon;
  final Color color;
  final int reward, progress, target;
  final bool isCompleted;
  const _FamilyTask(
      this.id,
      this.title,
      this.description,
      this.icon,
      this.color,
      this.reward,
      this.progress,
      this.target,
      this.isCompleted,
      this.period,);
}


