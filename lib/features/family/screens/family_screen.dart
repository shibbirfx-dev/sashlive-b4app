import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/family_model.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import '../controllers/family_controller.dart';
import 'family_tasks_screen.dart';
import 'family_war_screen.dart';
import 'family_chat_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

String _fmtSC(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return n.toString();
}

Color _rankColor(int rank) {
  if (rank == 1) return AppColors.rankGold;
  if (rank == 2) return AppColors.rankSilver;
  if (rank == 3) return AppColors.rankBronze;
  return AppColors.grey;
}

const _kFamilyGradient = LinearGradient(
  colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// ─────────────────────────────────────────────────────────────────────────────
// Root Screen
// ─────────────────────────────────────────────────────────────────────────────

class FamilyScreen extends StatelessWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FamilyController>();
    return Obx(() {
      if (controller.currentFamily.value == null) {
        return _NoFamilyView(controller: controller);
      }
      return _FamilyDashboard(controller: controller);
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// No Family View
// ─────────────────────────────────────────────────────────────────────────────

class _NoFamilyView extends StatelessWidget {
  final FamilyController controller;
  const _NoFamilyView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Family',
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w800,
            fontFamily: 'Poppins',
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              decoration: BoxDecoration(
                gradient: _kFamilyGradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6A11CB).withValues(alpha: 0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text('👨‍👩‍👧‍👦', style: TextStyle(fontSize: 72))
                      .animate()
                      .scale(duration: 400.ms, curve: Curves.elasticOut),
                  const SizedBox(height: 16),
                  const Text(
                    'Join a Family',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Compete together, earn rewards,\nand climb the global rankings!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.4,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.2, duration: 400.ms),
            const SizedBox(height: 32),
            // Action buttons
            GradientButton(
              text: '✨  Create Family',
              onPressed: () => _showCreateFamilyDialog(context, controller),
              gradient: _kFamilyGradient,
              height: 54,
            ).animate().fadeIn(delay: 100.ms, duration: 300.ms),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton(
                onPressed: () => _showJoinFamilySheet(context, controller),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(27),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_rounded,
                        color: AppColors.white, size: 20),
                    SizedBox(width: 10),
                    Text(
                      'Find a Family',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 150.ms, duration: 300.ms),
            const SizedBox(height: 36),
            // Top families section
            const Row(
              children: [
                Text('🏆', style: TextStyle(fontSize: 20)),
                SizedBox(width: 10),
                Text(
                  'Trending Families',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 16),
            ...MockData.families.asMap().entries.map((entry) {
              final idx = entry.key;
              final f = entry.value;
              final rank = idx + 1;
              return _FamilyListCard(
                family: f,
                rank: rank,
                onJoin: () => controller.joinFamily(f.id),
              )
                  .animate()
                  .fadeIn(delay: Duration(milliseconds: 250 + idx * 60))
                  .slideX(begin: 0.1);
            }),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Family List Card
// ─────────────────────────────────────────────────────────────────────────────

class _FamilyListCard extends StatelessWidget {
  final FamilyModel family;
  final int rank;
  final VoidCallback onJoin;

  const _FamilyListCard({
    required this.family,
    required this.rank,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    final rankC = _rankColor(rank);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Rank badge
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: rankC.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: rankC, width: 1.5),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: rankC,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Logo
          UserAvatar(url: family.logoUrl ?? '', size: 52),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  family.name,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    fontFamily: 'Poppins',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Lv.${family.level}',
                      style: const TextStyle(
                        color: Color(0xFFFFD700),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(Icons.people_rounded,
                        color: AppColors.textSecondary, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '${family.memberCount}/${family.maxMembers}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Join button
          GestureDetector(
            onTap: family.isFull ? null : onJoin,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                gradient: family.isFull ? null : AppColors.primaryGradient,
                color: family.isFull ? AppColors.border : null,
                borderRadius: BorderRadius.circular(20),
                boxShadow: family.isFull
                    ? null
                    : [
                        BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 8)
                      ],
              ),
              child: Text(
                family.isFull ? 'Full' : 'Join',
                style: TextStyle(
                  color:
                      family.isFull ? AppColors.textSecondary : AppColors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Members Tab
// ─────────────────────────────────────────────────────────────────────────────

class _MembersTab extends StatefulWidget {
  final FamilyModel family;
  final FamilyController controller;
  const _MembersTab({required this.family, required this.controller});

  @override
  State<_MembersTab> createState() => _MembersTabState();
}

class _MembersTabState extends State<_MembersTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<UserModel> get _members {
    final all = MockData.users
        .where((u) => widget.family.memberIds.contains(u.uid))
        .toList();
    if (_query.isEmpty) return all;
    return all
        .where((u) =>
            u.displayName.toLowerCase().contains(_query.toLowerCase()) ||
            u.username.toLowerCase().contains(_query.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final members = _members;
    final currentUid = MockData.currentUser.uid;
    final isOwner = widget.family.isOwner(currentUid);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: TextField(
            controller: _searchCtrl,
            style:
                const TextStyle(color: AppColors.white, fontFamily: 'Poppins'),
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search members...',
              hintStyle: const TextStyle(
                  color: AppColors.hintText, fontFamily: 'Poppins'),
              prefixIcon: const Icon(Icons.search_rounded,
                  color: AppColors.hintText, size: 20),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Row(
            children: [
              const Text('👥', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 8),
              Text(
                '${widget.family.memberCount} / ${widget.family.maxMembers} Members',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: members.isEmpty
              ? const Center(
                  child: Text('No members found',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontFamily: 'Poppins')))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  physics: const BouncingScrollPhysics(),
                  itemCount: members.length,
                  itemBuilder: (context, i) {
                    final u = members[i];
                    final isThisOwner = widget.family.isOwner(u.uid);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          UserAvatar(
                              url: u.avatar, size: 52, isOnline: u.isOnline),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        u.displayName,
                                        style: const TextStyle(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                          fontFamily: 'Poppins',
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (u.isVerified) ...[
                                      const SizedBox(width: 4),
                                      const Icon(Icons.verified_rounded,
                                          color: Color(0xFF2575FC), size: 14),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: isThisOwner
                                            ? const Color(0xFFFFD700)
                                                .withValues(alpha: 0.1)
                                            : AppColors.border
                                                .withValues(alpha: 0.5),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        isThisOwner ? '👑 Owner' : 'Member',
                                        style: TextStyle(
                                          color: isThisOwner
                                              ? const Color(0xFFFFD700)
                                              : AppColors.textSecondary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    const Icon(Icons.monetization_on_rounded,
                                        color: Color(0xFFFFD700), size: 13),
                                    const SizedBox(width: 4),
                                    Text(
                                      _fmtSC(u.totalGiftsSent),
                                      style: const TextStyle(
                                        color: Color(0xFFFFD700),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (isOwner && !isThisOwner)
                            IconButton(
                              icon: const Icon(Icons.more_vert_rounded,
                                  color: AppColors.textSecondary),
                              onPressed: () =>
                                  _showMemberActionSheet(context, u),
                            ),
                        ],
                      ),
                    ).animate().fadeIn(
                        delay: Duration(milliseconds: i * 40),
                        duration: 250.ms);
                  },
                ),
        ),
      ],
    );
  }

  void _showMemberActionSheet(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            Text(user.displayName,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Poppins')),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.swap_horiz_rounded,
                  color: Color(0xFFFFD700)),
              title: const Text('Transfer Ownership',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins')),
              onTap: () {
                Get.back();
                widget.controller.transferOwnership(user.uid);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_remove_rounded,
                  color: AppColors.error),
              title: const Text('Kick from Family',
                  style: TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins')),
              onTap: () {
                Get.back();
                widget.controller.kickMember(user.uid);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Family Dashboard
// ─────────────────────────────────────────────────────────────────────────────

class _FamilyDashboard extends StatefulWidget {
  final FamilyController controller;
  const _FamilyDashboard({required this.controller});

  @override
  State<_FamilyDashboard> createState() => _FamilyDashboardState();
}

class _FamilyDashboardState extends State<_FamilyDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final family = widget.controller.currentFamily.value!;

      return Scaffold(
        backgroundColor: AppColors.background,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              backgroundColor: AppColors.background,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.emoji_events_rounded,
                      color: AppColors.white),
                  onPressed: () => Get.toNamed(AppRoutes.familyLeaderboard),
                  tooltip: 'Leaderboard',
                ),
                IconButton(
                  icon: const Icon(Icons.settings_rounded,
                      color: AppColors.white),
                  onPressed: () => _showSettingsMenu(context, family),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: _FamilyHeader(
                  family: family,
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: Container(
                  width: double.infinity,
                  color: AppColors.background,
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: AppColors.primaryGradient,
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: AppColors.white,
                    unselectedLabelColor: AppColors.textSecondary,
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      fontFamily: 'Poppins',
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      fontFamily: 'Poppins',
                    ),
                    tabs: const [
                      Tab(text: 'Home'),
                      Tab(text: 'Members'),
                      Tab(text: 'Tasks'),
                      Tab(text: 'War'),
                      Tab(text: 'Chat'),
                    ],
                  ),
                ),
              ),
            ),
          ],
          body: TabBarView(
            controller: _tabController,
            children: [
              _OverviewTab(family: family),
              _MembersTab(family: family, controller: widget.controller),
              const FamilyTasksScreen(),
              const FamilyWarScreen(),
              const FamilyChatScreen(),
            ],
          ),
        ),
      );
    });
  }

  void _showSettingsMenu(BuildContext context, FamilyModel family) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.share_rounded, color: Colors.white),
              title: const Text('Share Family',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins')),
              onTap: () {
                Get.back();
                Get.snackbar('Copied!', 'Family invite link copied',
                    backgroundColor: AppColors.primary,
                    colorText: Colors.white);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_rounded, color: Colors.white),
              title: const Text('Edit Family Info',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins')),
              onTap: () => Get.back(),
            ),
            ListTile(
              leading:
                  const Icon(Icons.exit_to_app_rounded, color: AppColors.error),
              title: const Text('Leave Family',
                  style: TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins')),
              onTap: () {
                Get.back();
                _showLeaveConfirmation();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showLeaveConfirmation() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Leave Family?',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins')),
        content: const Text(
            'Are you sure you want to leave this family? You will lose your rank progress.',
            style: TextStyle(
                color: AppColors.textSecondary, fontFamily: 'Poppins')),
        actions: [
          TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.textSecondary))),
          TextButton(
              onPressed: () {
                Get.back();
                widget.controller.leaveFamily();
              },
              child: const Text('Leave',
                  style: TextStyle(
                      color: AppColors.error, fontWeight: FontWeight.w800))),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Family Header Component
// ─────────────────────────────────────────────────────────────────────────────

class _FamilyHeader extends StatelessWidget {
  final FamilyModel family;
  const _FamilyHeader({required this.family});

  @override
  Widget build(BuildContext context) {
    final progress = (family.weeklyCoins / 100000).clamp(0.0, 1.0);
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0533), Color(0xFF2D0B5A), Color(0xFF1A0533)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            top: -20,
            child: Icon(Icons.auto_awesome_rounded,
                color: Colors.white.withValues(alpha: 0.05), size: 200),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 20, 20, 20),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.liveGradient,
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 12)
                          ]),
                      child: UserAvatar(url: family.logoUrl ?? '', size: 80),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(family.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'Poppins')),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD700)
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: const Color(0xFFFFD700)
                                          .withValues(alpha: 0.3)),
                                ),
                                child: Text('RANK #${family.rank}',
                                    style: const TextStyle(
                                        color: Color(0xFFFFD700),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        fontFamily: 'Poppins')),
                              ),
                              const SizedBox(width: 10),
                              Text('Lv.${family.level}',
                                  style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'Poppins')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Progress section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Weekly Goal',
                              style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Poppins')),
                          Text('${_fmtSC(family.weeklyCoins)} / 100K',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'Poppins')),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.white10,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFFFFD700)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Overview Tab
// ─────────────────────────────────────────────────────────────────────────────

class _OverviewTab extends StatelessWidget {
  final FamilyModel family;
  const _OverviewTab({required this.family});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        // Stats grid
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: [
            _StatCard(
                title: 'Total Earned',
                value: _fmtSC(family.totalCoins),
                icon: '💎',
                color: const Color(0xFF6A11CB)),
            _StatCard(
                title: 'Weekly Coins',
                value: _fmtSC(family.weeklyCoins),
                icon: '🔥',
                color: const Color(0xFFFF4D8D)),
            _StatCard(
                title: 'Members',
                value: '${family.memberCount}',
                icon: '👥',
                color: const Color(0xFF2575FC)),
            const _StatCard(
                title: 'War Wins',
                value: '24',
                icon: '⚔️',
                color: Color(0xFFFF8C42)),
          ],
        ),
        const SizedBox(height: 24),
        // Family announcement
        const Text('📣 ANNOUNCEMENT',
            style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                fontFamily: 'Poppins')),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome to the Family!',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins')),
              SizedBox(height: 8),
              Text(
                  'Let\'s work together to reach the Top 10 this month! Don\'t forget to complete your daily tasks.',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                      fontFamily: 'Poppins')),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Recent activity
        const Text('🕒 RECENT ACTIVITY',
            style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                fontFamily: 'Poppins')),
        const SizedBox(height: 12),
        ...List.generate(5, (i) => _ActivityTile(index: i)),
        const SizedBox(height: 40),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value, icon;
  final Color color;
  const _StatCard(
      {required this.title,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins')),
            ],
          ),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins')),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final int index;
  const _ActivityTile({required this.index});

  @override
  Widget build(BuildContext context) {
    final activities = [
      'Alex joined the family',
      'Sarah earned 500 coins',
      'Family reached Level 12',
      'James completed a task',
      'War against "Gamerz" won',
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 4, backgroundColor: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
              child: Text(activities[index % activities.length],
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontFamily: 'Poppins'))),
          Text('${index + 1}h ago',
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontFamily: 'Poppins')),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dialogs & Sheets
// ─────────────────────────────────────────────────────────────────────────────

void _showCreateFamilyDialog(
    BuildContext context, FamilyController controller) {
  final nameCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  Get.bottomSheet(
    Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Create a Family',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Build your community and compete together',
            style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontFamily: 'Poppins'),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: nameCtrl,
            style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
            decoration: InputDecoration(
              hintText: 'Family name (3–20 characters)',
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              filled: true,
              fillColor: AppColors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              prefixIcon:
                  const Icon(Icons.group_rounded, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: descCtrl,
            style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Description (optional)',
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              filled: true,
              fillColor: AppColors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.length < 3) {
                  Get.snackbar('Invalid Name',
                      'Family name must be at least 3 characters.',
                      backgroundColor: AppColors.error,
                      colorText: Colors.white);
                  return;
                }
                Get.back();
                Get.snackbar(
                  '🎉 Family Created',
                  '"$name" is ready! Invite friends to join.',
                  backgroundColor: AppColors.primary,
                  colorText: Colors.white,
                );
              },
              child: const Text(
                'Create Family',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Poppins'),
              ),
            ),
          ),
        ],
      ),
    ),
    isScrollControlled: true,
  );
}

void _showJoinFamilySheet(BuildContext context, FamilyController controller) {
  Get.bottomSheet(
    Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Join a Family',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Poppins')),
          const SizedBox(height: 20),
          TextField(
            style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
            decoration: InputDecoration(
              hintText: 'Search family name...',
              hintStyle: const TextStyle(color: AppColors.hintText),
              prefixIcon: const Icon(Icons.search, color: AppColors.hintText),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Feature in development',
              style: TextStyle(
                  color: AppColors.textSecondary, fontFamily: 'Poppins')),
          const SizedBox(height: 40),
        ],
      ),
    ),
  );
}
