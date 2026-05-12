import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import '../controllers/live_controller.dart';

// --- Live Admin Panel ---------------------------------------------------------
// Shown when host taps the (...) settings icon inside the live room.
// Provides: Admin/Moderator management, Block/Mute list, Reward/Task bar.

class LiveAdminPanel extends StatefulWidget {
  const LiveAdminPanel({super.key});

  @override
  State<LiveAdminPanel> createState() => _LiveAdminPanelState();
}

class _LiveAdminPanelState extends State<LiveAdminPanel>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Room Management',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          // Tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tab,
              indicator: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              labelColor: AppColors.white,
              unselectedLabelColor: AppColors.grey,
              labelStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: 'Admins'),
                Tab(text: 'Block List'),
                Tab(text: 'Tasks'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: const [
                _AdminsTab(),
                _BlockListTab(),
                _TasksTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Admins Tab ---------------------------------------------------------------
class _AdminsTab extends StatelessWidget {
  const _AdminsTab();

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<LiveController>();
    ctrl.addMockViewers();

    return Obx(
      () => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Current admins
          const _SectionLabel('Current Admins & Moderators'),
          if (ctrl.admins.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'No admins yet. Add from viewers below.',
                style: TextStyle(color: AppColors.grey, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          ...ctrl.admins.map(
            (a) => _AdminTile(
              name: a['name'] as String,
              avatar: (a['avatar'] as String?) ?? '',
              role: a['role'] as String,
              onRemove: () => ctrl.removeAdmin(a['uid'] as String),
            ),
          ),
          const SizedBox(height: 16),
          const _SectionLabel('Add from Viewers'),
          ...ctrl.viewerList.map(
            (v) => _ViewerTile(
              name: v['name'] as String,
              avatar: v['avatar'] as String,
              onMakeAdmin: () => ctrl.addAdmin(
                  v['uid'] as String, v['name'] as String, 'Admin'),
              onMakeMod: () => ctrl.addAdmin(
                  v['uid'] as String, v['name'] as String, 'Moderator'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  final String name, avatar, role;
  final VoidCallback onRemove;
  const _AdminTile({
    required this.name,
    required this.avatar,
    required this.role,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'Admin';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAdmin
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.info.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          UserAvatar(url: avatar, size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 3),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isAdmin
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : AppColors.info.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    role,
                    style: TextStyle(
                      color: isAdmin ? AppColors.primary : AppColors.info,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onRemove,
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Remove', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _ViewerTile extends StatelessWidget {
  final String name, avatar;
  final VoidCallback onMakeAdmin, onMakeMod;
  const _ViewerTile({
    required this.name,
    required this.avatar,
    required this.onMakeAdmin,
    required this.onMakeMod,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          UserAvatar(url: avatar, size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          GestureDetector(
            onTap: onMakeMod,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppColors.info.withValues(alpha: 0.4)),
              ),
              child: const Text(
                'Mod',
                style: TextStyle(
                  color: AppColors.info,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onMakeAdmin,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Admin',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Block List Tab -----------------------------------------------------------
class _BlockListTab extends StatelessWidget {
  const _BlockListTab();

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<LiveController>();

    return Obx(
      () => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Quick block input
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: TextField(
                    style: TextStyle(color: AppColors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Enter username to block...',
                      hintStyle: TextStyle(color: AppColors.hintText),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Get.toNamed(AppRoutes.reportUser),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Block',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel('Blocked Users (${ctrl.blockedUsers.length})'),
          if (ctrl.blockedUsers.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No blocked users yet.',
                style: TextStyle(color: AppColors.grey, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          ...ctrl.blockedUsers.map(
            (u) => _BlockedUserTile(
              user: u,
              onUnblock: () => ctrl.unblockUser(u['uid'] as String),
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel('Muted Users (${ctrl.mutedUsers.length})'),
          if (ctrl.mutedUsers.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No muted users yet.',
                style: TextStyle(color: AppColors.grey, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          ...ctrl.mutedUsers.map(
            (u) => _MutedUserTile(
              user: u,
              onUnmute: () => ctrl.unmuteUser(u['uid'] as String),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockedUserTile extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onUnblock;
  const _BlockedUserTile({required this.user, required this.onUnblock});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          UserAvatar(url: user['avatar'] as String, size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['name'] as String,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 3, right: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        user['reason'] as String,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      user['blockedAt'] as String,
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onUnblock,
            style: TextButton.styleFrom(foregroundColor: AppColors.success),
            child: const Text('Unblock', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _MutedUserTile extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onUnmute;
  const _MutedUserTile({required this.user, required this.onUnmute});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          UserAvatar(url: user['avatar'] as String, size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['name'] as String,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Muted ${user['mutedAt']}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 10),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onUnmute,
            style: TextButton.styleFrom(foregroundColor: AppColors.warning),
            child: const Text('Unmute', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

// --- Tasks Tab ----------------------------------------------------------------
class _TasksTab extends StatelessWidget {
  const _TasksTab();

  static final _tasks = [
    {
      'title': 'Receive 100 Gifts',
      'icon': Icons.card_giftcard_rounded,
      'current': 67,
      'target': 100,
      'reward': '500 coins',
      'color': AppColors.giftPink,
    },
    {
      'title': 'Get 500 Likes',
      'icon': Icons.favorite_rounded,
      'current': 312,
      'target': 500,
      'reward': '300 coins',
      'color': AppColors.error,
    },
    {
      'title': 'Stream for 60 min',
      'icon': Icons.timer_rounded,
      'current': 42,
      'target': 60,
      'reward': '200 coins',
      'color': AppColors.info,
    },
    {
      'title': 'Reach 1000 Viewers',
      'icon': Icons.remove_red_eye_rounded,
      'current': 780,
      'target': 1000,
      'reward': '1000 coins',
      'color': AppColors.secondary,
    },
    {
      'title': 'PK Battle Win',
      'icon': Icons.sports_kabaddi_rounded,
      'current': 0,
      'target': 1,
      'reward': '2000 coins',
      'color': AppColors.pkPurple,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Live earnings summary
        _LiveEarningsSummary(),
        const SizedBox(height: 16),
        const _SectionLabel('Live Tasks'),
        ..._tasks.map((t) => _TaskProgressTile(task: t)),
      ],
    );
  }
}

class _LiveEarningsSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<LiveController>();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Live Earnings',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Obx(() {
            final gifts = ctrl.currentLive.value?.totalGifts ?? 0;
            final earnings = (gifts * 0.7).toStringAsFixed(0);
            return Text(
              '$earnings pts',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            );
          }),
          const SizedBox(height: 4),
          const Text(
            '70% of gifts received',
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Obx(
                () => _EarningsStat(
                  label: 'Gifts',
                  value: '${ctrl.currentLive.value?.totalGifts ?? 0}',
                  icon: Icons.card_giftcard_rounded,
                ),
              ),
              Obx(
                () => _EarningsStat(
                  label: 'Viewers',
                  value: '${ctrl.viewerCount.value}',
                  icon: Icons.remove_red_eye_rounded,
                ),
              ),
              Obx(
                () => _EarningsStat(
                  label: 'Likes',
                  value: '${ctrl.likeCount.value}',
                  icon: Icons.favorite_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EarningsStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _EarningsStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 10),
        ),
      ],
    );
  }
}

class _TaskProgressTile extends StatelessWidget {
  final Map<String, dynamic> task;
  const _TaskProgressTile({required this.task});

  @override
  Widget build(BuildContext context) {
    final current = task['current'] as int;
    final target = task['target'] as int;
    final progress = current / target;
    final isDone = current >= target;
    final color = task['color'] as Color;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDone
              ? AppColors.success.withValues(alpha: 0.5)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDone
                  ? AppColors.success.withValues(alpha: 0.15)
                  : color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isDone ? Icons.check_circle_rounded : task['icon'] as IconData,
              color: isDone ? AppColors.success : color,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      task['title'] as String,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.coinGold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        task['reward'] as String,
                        style: const TextStyle(
                          color: AppColors.coinGold,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: AppColors.border,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDone ? AppColors.success : color,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$current/$target',
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Helpers ------------------------------------------------------------------
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
