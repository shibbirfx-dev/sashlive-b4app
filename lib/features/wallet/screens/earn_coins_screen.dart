import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Earn tasks ---------------------------------------------------------------
const _earnTasks = [
  {
    'id': 'daily_login',
    'title': 'Daily Login',
    'desc': 'Log in every day to earn coins',
    'reward': 50,
    'icon': '\uD83D\uDCC5',
    'color': 0xFFFF4D8D,
    'done': true,
    'route': AppRoutes.dailyCheckin,
  },
  {
    'id': 'daily_spin',
    'title': 'Daily Spin',
    'desc': 'Spin the wheel for free coins',
    'reward': 500,
    'icon': '\uD83C\uDFB0',
    'color': 0xFF6A11CB,
    'done': false,
    'route': AppRoutes.dailySpin,
  },
  {
    'id': 'watch_live',
    'title': 'Watch a Live',
    'desc': 'Watch any live stream for 5 minutes',
    'reward': 30,
    'icon': '\uD83D\uDCFA',
    'color': 0xFF2575FC,
    'done': false,
    'route': AppRoutes.liveList,
  },
  {
    'id': 'send_gift',
    'title': 'Send a Gift',
    'desc': 'Send any gift to a host',
    'reward': 20,
    'icon': '\uD83C\uDF81',
    'color': 0xFFFF8C42,
    'done': false,
    'route': AppRoutes.liveList,
  },
  {
    'id': 'invite_friend',
    'title': 'Invite a Friend',
    'desc': 'Invite friends and earn 100 coins each',
    'reward': 100,
    'icon': '\uD83D\uDC65',
    'color': 0xFF11998E,
    'done': false,
    'route': AppRoutes.invite,
  },
  {
    'id': 'complete_profile',
    'title': 'Complete Profile',
    'desc': 'Fill in all profile details',
    'reward': 200,
    'icon': '\uD83D\uDC64',
    'color': 0xFFE91E63,
    'done': true,
    'route': AppRoutes.editProfile,
  },
  {
    'id': 'play_game',
    'title': 'Play a Game',
    'desc': 'Play any mini-game today',
    'reward': 50,
    'icon': '\uD83C\uDFAE',
    'color': 0xFFFFD700,
    'done': false,
    'route': AppRoutes.gamesLobby,
  },
  {
    'id': 'go_live',
    'title': 'Go Live',
    'desc': 'Start a live stream for 10 minutes',
    'reward': 500,
    'icon': '\uD83D\uDCF9',
    'color': 0xFFFF0844,
    'done': false,
    'route': AppRoutes.goLive,
  },
];

const _bonusTasks = [
  {
    'title': 'First Purchase',
    'desc': 'Buy any coin package',
    'reward': 1000,
    'icon': '\uD83D\uDCB0',
    'color': 0xFFFFD700,
    'done': false,
    'route': AppRoutes.buyCoins,
  },
  {
    'title': 'Reach Level 10',
    'desc': 'Level up your account',
    'reward': 2000,
    'icon': '\uD83C\uDFC6',
    'color': 0xFF6A11CB,
    'done': false,
    'route': AppRoutes.levelRewards,
  },
  {
    'title': 'Join a Family',
    'desc': 'Become a family member',
    'reward': 500,
    'icon': '\uD83D\uDC68\u200D\uD83D\uDC69\u200D\uD83D\uDC67',
    'color': 0xFF11998E,
    'done': false,
    'route': AppRoutes.familyLeaderboard,
  },
];

class EarnCoinsScreen extends StatefulWidget {
  const EarnCoinsScreen({super.key});
  @override
  State<EarnCoinsScreen> createState() => _EarnCoinsScreenState();
}

class _EarnCoinsScreenState extends State<EarnCoinsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final RxInt _totalEarned = 380.obs; // mock: already earned today

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: GestureDetector(
              onTap: () => Get.back(),
              child:
                  const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      const Text('\uD83D\uDCB0',
                          style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 6),
                      const Text(
                        'Earn SashCoins',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Obx(
                        () => Text(
                          'Earned today: ${_totalEarned.value} coins',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Daily progress bar
          SliverToBoxAdapter(
            child: Obx(() {
              final progress = (_totalEarned.value / 1000).clamp(0.0, 1.0);
              return Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Daily Goal',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${_totalEarned.value} / 1,000 \uD83E\uDE99',
                          style: const TextStyle(
                            color: AppColors.coinGold,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.coinGold,
                        ),
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      progress >= 1.0
                          ? '\uD83C\uDF89 Daily goal reached! Bonus: +200 coins'
                          : '${(1000 - _totalEarned.value).clamp(0, 1000)} more coins to reach daily goal',
                      style: TextStyle(
                        color: progress >= 1.0
                            ? AppColors.success
                            : AppColors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),

          // Tabs
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: TabBar(
                controller: _tabCtrl,
                indicatorColor: AppColors.primary,
                indicatorSize: TabBarIndicatorSize.label,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.grey,
                labelStyle:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                tabs: const [
                  Tab(text: 'Daily Tasks'),
                  Tab(text: 'Bonus Tasks'),
                ],
              ),
            ),
          ),

          // Task list
          SliverToBoxAdapter(
            child: SizedBox(
              height: 600,
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _TaskList(tasks: _earnTasks, onClaim: _claimTask),
                  _TaskList(tasks: _bonusTasks, onClaim: _claimTask),
                ],
              ),
            ),
          ),

          // Quick earn section
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                '\uD83D\uDCB0 Quick Earn',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _QuickEarnRow()),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  void _claimTask(Map<String, dynamic> task) {
    if (task['done'] as bool) return;
    final reward = task['reward'] as int;
    _totalEarned.value += reward;
    Get.snackbar(
      '\uD83E\uDE99 Coins Earned!',
      '+$reward coins added to your wallet',
      backgroundColor: AppColors.coinGold.withValues(alpha: 0.9),
      colorText: Colors.black,
      duration: const Duration(seconds: 2),
    );
    // Navigate to task route
    if (task['route'] != null) {
      Future.delayed(const Duration(milliseconds: 500), () {
        Get.toNamed(task['route'] as String);
      });
    }
  }
}

class _TaskList extends StatelessWidget {
  final List<Map<String, dynamic>> tasks;
  final Function(Map<String, dynamic>) onClaim;

  const _TaskList({required this.tasks, required this.onClaim});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (_, i) {
        final task = tasks[i];
        final done = task['done'] as bool;
        final color = Color(task['color'] as int);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: done
                ? AppColors.success.withValues(alpha: 0.08)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: done
                  ? AppColors.success.withValues(alpha: 0.4)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withValues(alpha: 0.3)),
                ),
                child: Center(
                  child: Text(
                    task['icon'] as String,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task['title'] as String,
                      style: TextStyle(
                        color: done ? AppColors.success : AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task['desc'] as String,
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.monetization_on,
                          color: AppColors.coinGold,
                          size: 12,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '+${task['reward']} SC',
                          style: const TextStyle(
                            color: AppColors.coinGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: done ? null : () => onClaim(task),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: done ? null : AppColors.primaryGradient,
                    color:
                        done ? AppColors.success.withValues(alpha: 0.2) : null,
                    borderRadius: BorderRadius.circular(10),
                    border: done
                        ? Border.all(
                            color: AppColors.success.withValues(alpha: 0.4),
                          )
                        : null,
                  ),
                  child: Text(
                    done ? '✅ Done' : 'Go',
                    style: TextStyle(
                      color: done ? AppColors.success : Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        )
            .animate()
            .fadeIn(duration: 300.ms, delay: Duration(milliseconds: i * 50))
            .slideX(begin: 0.1, end: 0);
      },
    );
  }
}

class _QuickEarnRow extends StatelessWidget {
  final _items = const [
    {
      'label': 'Daily Spin',
      'icon': '\uD83C\uDFB0',
      'reward': '50-5K',
      'route': AppRoutes.dailySpin,
      'color': 0xFF6A11CB,
    },
    {
      'label': 'Check-in',
      'icon': '\uD83D\uDCC5',
      'reward': '10-500',
      'route': AppRoutes.dailyCheckin,
      'color': 0xFFFF4D8D,
    },
    {
      'label': 'Play Games',
      'icon': '\uD83C\uDFAE',
      'reward': 'Varies',
      'route': AppRoutes.gamesLobby,
      'color': 0xFFFFD700,
    },
    {
      'label': 'Invite',
      'icon': '\uD83D\uDC65',
      'reward': '100/ref',
      'route': AppRoutes.invite,
      'color': 0xFF11998E,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _items.length,
        itemBuilder: (_, i) {
          final item = _items[i];
          final color = Color(item['color'] as int);
          return GestureDetector(
            onTap: () => Get.toNamed(item['route'] as String),
            child: Container(
              width: 90,
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.8),
                    color.withValues(alpha: 0.4),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item['icon'] as String,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['label'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    item['reward'] as String,
                    style: const TextStyle(color: Colors.white70, fontSize: 9),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
