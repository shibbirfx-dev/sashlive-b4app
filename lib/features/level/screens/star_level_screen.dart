import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Star Level Screen --------------------------------------------------------
// Viewer/fan level system (separate from host level)
class StarLevelScreen extends StatefulWidget {
  const StarLevelScreen({super.key});
  @override
  State<StarLevelScreen> createState() => _StarLevelScreenState();
}

class _StarLevelScreenState extends State<StarLevelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  static const _levels = [
    _LevelInfo(
        level: 1,
        name: 'Newcomer',
        minExp: 0,
        maxExp: 500,
        color: Color(0xFF9E9E9E),
        icon: '🌱',),
    _LevelInfo(
        level: 2,
        name: 'Explorer',
        minExp: 500,
        maxExp: 1500,
        color: Color(0xFF4CAF50),
        icon: '🧭',),
    _LevelInfo(
        level: 3,
        name: 'Fan',
        minExp: 1500,
        maxExp: 3500,
        color: Color(0xFF2196F3),
        icon: '👏',),
    _LevelInfo(
        level: 4,
        name: 'Super Fan',
        minExp: 3500,
        maxExp: 7000,
        color: Color(0xFF9C27B0),
        icon: '🔥',),
    _LevelInfo(
        level: 5,
        name: 'VIP Fan',
        minExp: 7000,
        maxExp: 15000,
        color: Color(0xFFFF8C42),
        icon: '⭐',),
    _LevelInfo(
        level: 6,
        name: 'Elite Fan',
        minExp: 15000,
        maxExp: 30000,
        color: Color(0xFFFF4D8D),
        icon: '💎',),
    _LevelInfo(
        level: 7,
        name: 'Legend Fan',
        minExp: 30000,
        maxExp: 60000,
        color: Color(0xFFFFD700),
        icon: '👑',),
    _LevelInfo(
        level: 8,
        name: 'Star Fan',
        minExp: 60000,
        maxExp: 120000,
        color: Color(0xFF00BFFF),
        icon: '✨',),
    _LevelInfo(
        level: 9,
        name: 'Galaxy Fan',
        minExp: 120000,
        maxExp: 250000,
        color: Color(0xFFFF0844),
        icon: '🌌',),
    _LevelInfo(
        level: 10,
        name: 'Universe Fan',
        minExp: 250000,
        maxExp: 999999,
        color: Color(0xFFFFD700),
        icon: '🚀',),
  ];

  static const _expSources = [
    {
      'action': 'Watch a live stream (per minute)',
      'exp': 2,
      'icon': Icons.videocam_rounded,
    },
    {'action': 'Send a gift', 'exp': 10, 'icon': Icons.card_giftcard_rounded},
    {'action': 'Like a stream', 'exp': 1, 'icon': Icons.favorite_rounded},
    {
      'action': 'Comment in stream',
      'exp': 3,
      'icon': Icons.chat_bubble_rounded,
    },
    {'action': 'Follow a host', 'exp': 5, 'icon': Icons.person_add_rounded},
    {
      'action': 'Daily check-in',
      'exp': 20,
      'icon': Icons.calendar_today_rounded,
    },
    {'action': 'Share a stream', 'exp': 8, 'icon': Icons.share_rounded},
    {
      'action': 'Complete daily mission',
      'exp': 50,
      'icon': Icons.task_alt_rounded,
    },
  ];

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
    final user = MockData.currentUser;
    final currentLevel = _levels.lastWhere(
      (l) => user.exp >= l.minExp,
      orElse: () => _levels.first,
    );
    final nextLevel = currentLevel.level < _levels.length
        ? _levels[currentLevel.level]
        : null;
    final progress = nextLevel != null
        ? (user.exp - currentLevel.minExp) /
            (nextLevel.minExp - currentLevel.minExp)
        : 1.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.background,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.white,),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _StarLevelHeader(
                user: user,
                currentLevel: currentLevel,
                nextLevel: nextLevel,
                progress: progress,
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              tabs: const [
                Tab(text: 'Level Rewards'),
                Tab(text: 'How to Level Up'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _LevelRewardsTab(levels: _levels, currentLevel: currentLevel),
            const _HowToLevelUpTab(sources: _expSources),
          ],
        ),
      ),
    );
  }
}

class _LevelInfo {
  final int level;
  final String name;
  final int minExp;
  final int maxExp;
  final Color color;
  final String icon;
  const _LevelInfo({
    required this.level,
    required this.name,
    required this.minExp,
    required this.maxExp,
    required this.color,
    required this.icon,
  });
}

// --- Header -------------------------------------------------------------------
class _StarLevelHeader extends StatelessWidget {
  final dynamic user;
  final _LevelInfo currentLevel;
  final _LevelInfo? nextLevel;
  final double progress;
  const _StarLevelHeader({
    required this.user,
    required this.currentLevel,
    required this.nextLevel,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            currentLevel.color.withValues(alpha: 0.8),
            AppColors.background,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 56, 20, 16,),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Level icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  currentLevel.color,
                  currentLevel.color.withValues(alpha: 0.5),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                    color: currentLevel.color.withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 2,),
              ],
            ),
            child: Center(
              child:
                  Text(currentLevel.icon, style: const TextStyle(fontSize: 36)),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Lv.${currentLevel.level} ${currentLevel.name}',
            style: const TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins',),
          ),
          const SizedBox(height: 4),
          Text(
            '${_fmt(user.exp as int)} EXP',
            style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.8), fontSize: 14,),
          ),
          const SizedBox(height: 14),
          // Progress bar
          if (nextLevel != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Lv.${currentLevel.level}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12,),),
                Text(
                  '${_fmt((user.exp as int) - currentLevel.minExp)} / ${_fmt(nextLevel!.minExp - currentLevel.minExp)} EXP',
                  style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,),
                ),
                Text('Lv.${nextLevel!.level}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12,),),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(currentLevel.color),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('MAX LEVEL REACHED! ??',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,),),
            ),
          ],
        ],
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Level Rewards Tab --------------------------------------------------------
class _LevelRewardsTab extends StatelessWidget {
  final List<_LevelInfo> levels;
  final _LevelInfo currentLevel;
  const _LevelRewardsTab({required this.levels, required this.currentLevel});

  static const _rewards = {
    1: ['Basic chat bubble', '50 coins'],
    2: ['Green name color', '100 coins', 'Explorer badge'],
    3: ['Blue name color', '200 coins', 'Fan badge', 'Custom emoji'],
    4: ['Purple name color', '500 coins', 'Super Fan badge', 'Priority seat'],
    5: ['Orange name color', '1,000 coins', 'VIP Fan badge', 'Entry animation'],
    6: ['Pink name color', '2,000 coins', 'Elite badge', 'Special frame'],
    7: [
      'Gold name color',
      '5,000 coins',
      'Legend badge',
      'Exclusive sticker pack',
    ],
    8: ['Rainbow name', '10,000 coins', 'Star Fan badge', 'Animated frame'],
    9: [
      'Animated name',
      '20,000 coins',
      'Galaxy badge',
      'Exclusive entry effect',
    ],
    10: [
      'Universe name effect',
      '50,000 coins',
      'Universe badge',
      'All exclusive perks',
    ],
  };

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: levels.length,
      itemBuilder: (_, i) {
        final level = levels[i];
        final isUnlocked = level.level <= currentLevel.level;
        final isCurrent = level.level == currentLevel.level;
        final rewards = _rewards[level.level] ?? [];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
                isCurrent ? level.color.withValues(alpha: 0.1) : AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCurrent
                  ? level.color.withValues(alpha: 0.5)
                  : isUnlocked
                      ? level.color.withValues(alpha: 0.2)
                      : AppColors.border,
              width: isCurrent ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              // Level badge
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isUnlocked
                      ? LinearGradient(
                          colors: [
                            level.color,
                            level.color.withValues(alpha: 0.6),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: isUnlocked ? null : AppColors.surface,
                ),
                child: Center(
                  child: Text(
                    isUnlocked ? level.icon : '??',
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Lv.${level.level} ${level.name}',
                          style: TextStyle(
                            color: isUnlocked
                                ? AppColors.white
                                : AppColors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2,),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('CURRENT',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,),),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: rewards
                          .map((r) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3,),
                                decoration: BoxDecoration(
                                  color: isUnlocked
                                      ? level.color.withValues(alpha: 0.12)
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(r,
                                    style: TextStyle(
                                        color: isUnlocked
                                            ? level.color
                                            : AppColors.grey,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,),),
                              ),)
                          .toList(),
                    ),
                  ],
                ),
              ),
              if (isUnlocked)
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 20,)
              else
                const Icon(Icons.lock_rounded, color: AppColors.grey, size: 20),
            ],
          ),
        );
      },
    );
  }
}

// --- How to Level Up Tab ------------------------------------------------------
class _HowToLevelUpTab extends StatelessWidget {
  final List<Map<String, dynamic>> sources;
  const _HowToLevelUpTab({required this.sources});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('?? How EXP Works',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,),),
              SizedBox(height: 8),
              Text(
                'Earn EXP by being active on SashLive. Watch streams, send gifts, interact with hosts, and complete daily missions to level up faster!',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 13, height: 1.5,),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('EXP Sources',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,),),
        const SizedBox(height: 12),
        ...sources.map((s) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(s['icon'] as IconData,
                        color: AppColors.primary, size: 20,),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s['action'] as String,
                      style:
                          const TextStyle(color: AppColors.white, fontSize: 13),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '+${s['exp']} EXP',
                      style: const TextStyle(
                          color: AppColors.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,),
                    ),
                  ),
                ],
              ),
            ),),
      ],
    );
  }
}

