import 'dart:math';
import 'package:share_plus/share_plus.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';

// --- Helpers ------------------------------------------------------------------
String _fmt(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return n.toString();
}

const _vipColors = [
  Colors.transparent,
  Color(0xFFCD7F32),
  Color(0xFFC0C0C0),
  Color(0xFFFFD700),
  Color(0xFFE5E4E2),
  Color(0xFF00BFFF),
  Color(0xFFFF4D8D),
];
Color _vipColor(int l) =>
    l < _vipColors.length ? _vipColors[l] : AppColors.primary;

// --- Profile Screen -----------------------------------------------------------
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Obx(() {
      final user = auth.currentUser.value;
      if (user == null) return const SizedBox();
      return Scaffold(
        backgroundColor: AppColors.backgroundLight,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: SafeArea(
            child: NestedScrollView(
              headerSliverBuilder: (_, __) => [
                // ── Sticky "Me" top bar ──────────────────────────────────
                SliverAppBar(
                  pinned: true,
                  floating: false,
                  backgroundColor: AppColors.backgroundLight,
                  elevation: 0,
                  automaticallyImplyLeading: false,
                  titleSpacing: 0,
                  title: const Padding(
                    padding: EdgeInsets.only(left: 16),
                    child: Text(
                      'Me',
                      style: TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  actions: [
                    // QR / Scan
                    IconButton(
                      icon: const Icon(Icons.crop_free_rounded,
                          color: Color(0xFF333333), size: 22),
                      onPressed: () => _showQrSheet(context, user),
                    ),
                    // Settings
                    IconButton(
                      icon: const Icon(Icons.settings_outlined,
                          color: Color(0xFF333333), size: 22),
                      onPressed: () => Get.toNamed(AppRoutes.settings),
                    ),
                  ],
                ),
                // ── Scrollable profile content ───────────────────────────
                SliverToBoxAdapter(
                  child: _ProfileBody(
                    user: user,
                    onShowSocialLinks: () => _showSocialLinksSheet(context),
                  ),
                ),
              ],
              body: Column(
                children: [
                  // ── Tab bar ──────────────────────────────────────────
                  Container(
                    color: Colors.white,
                    child: TabBar(
                      controller: _tabCtrl,
                      indicatorColor: AppColors.primary,
                      indicatorWeight: 2.5,
                      indicatorSize: TabBarIndicatorSize.label,
                      labelColor: AppColors.primary,
                      unselectedLabelColor: const Color(0xFF888888),
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        fontFamily: 'Poppins',
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 12,
                      ),
                      tabs: const [
                        Tab(
                            icon: Icon(Icons.grid_view_rounded, size: 20),
                            text: 'Posts'),
                        Tab(
                            icon: Icon(Icons.play_circle_outline_rounded,
                                size: 20),
                            text: 'Reels'),
                        Tab(
                            icon: Icon(Icons.favorite_border_rounded, size: 20),
                            text: 'Liked'),
                        Tab(
                            icon: Icon(Icons.bookmark_border_rounded, size: 20),
                            text: 'Saved'),
                      ],
                    ),
                  ),
                  // ── Tab content ──────────────────────────────────────
                  Expanded(
                    child: TabBarView(
                      controller: _tabCtrl,
                      children: [
                        _PostsTab(user: user),
                        _ReelsTab(user: user),
                        _LikedTab(user: user),
                        _SavedTab(user: user),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  void _showQrSheet(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _QrSheet(user: user),
    );
  }

  void _showSocialLinksSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _SocialLinksSheet(),
    );
  }
}

// --- Profile Body (light theme, matches Poppo Live reference) ----------------
class _ProfileBody extends StatelessWidget {
  final UserModel user;
  final VoidCallback onShowSocialLinks;
  const _ProfileBody({required this.user, required this.onShowSocialLinks});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _AvatarNameRow(user: user),
        _LevelIdRow(user: user),
        _CompletionBanner(user: user),
        _StatsRow(user: user),
        _CoinsPointsRow(user: user),
        _VipSection(user: user),
        _FeatureGrid(user: user),
        const _AnnouncementBanner(),
        _MenuList(user: user, onShowSocialLinks: onShowSocialLinks),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// NEW LIGHT-THEME WIDGETS (matching Poppo Live reference)
// ═══════════════════════════════════════════════════════════════════════════

// ─── Avatar + name row ────────────────────────────────────────────────────────
class _AvatarNameRow extends StatelessWidget {
  final UserModel user;
  const _AvatarNameRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          // Avatar with ring
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.editProfile),
            child: Stack(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: user.vipLevel > 0
                          ? _vipColor(user.vipLevel)
                          : const Color(0xFFE0E0E0),
                      width: 2.5,
                    ),
                  ),
                  child: ClipOval(
                    child: user.avatar.isNotEmpty
                        ? Image.network(user.avatar,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _AvatarFallback(user: user))
                        : _AvatarFallback(user: user),
                  ),
                ),
                // Online dot
                if (user.isOnline)
                  Positioned(
                    bottom: 3,
                    right: 3,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.online,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Name + VIP badge
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.displayName,
                        style: const TextStyle(
                          color: Color(0xFF1A1A1A),
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Poppins',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    // VIP badge
                    if (user.vipLevel > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.coinGold.withValues(alpha: 0.1),
                              _vipColor(user.vipLevel),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'VIP ${user.vipLevel}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          // Arrow button (navigate to edit profile)
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.editProfile),
            child: Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: Color(0xFFF0F0F0),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF888888),
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Avatar fallback ─────────────────────────────────────────────────────────
class _AvatarFallback extends StatelessWidget {
  final UserModel user;
  const _AvatarFallback({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary.withValues(alpha: 0.15),
      child: Center(
        child: Text(
          user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : '?',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

// ─── Level / ID row ──────────────────────────────────────────────────────────
class _LevelIdRow extends StatelessWidget {
  final UserModel user;
  const _LevelIdRow({required this.user});

  @override
  Widget build(BuildContext context) {
    final shortId = user.uid.length > 8
        ? user.uid.substring(user.uid.length - 8)
        : user.uid;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      child: Row(
        children: [
          // Level badge (green)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: Colors.white, size: 11),
                const SizedBox(width: 3),
                Text(
                  '${user.level}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // Diamond / coins badge (orange)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFF8C42),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.diamond_rounded,
                    color: Colors.white, size: 11),
                const SizedBox(width: 3),
                Text(
                  '+${user.diamonds > 0 ? user.diamonds : 5}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // ID
          const Icon(Icons.tag, color: Color(0xFF888888), size: 13),
          Text(
            shortId,
            style: const TextStyle(
              color: Color(0xFF888888),
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 4),
          // Copy icon
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: user.uid));
              Get.snackbar(
                'Copied',
                'User ID copied',
                backgroundColor: Colors.black87,
                colorText: Colors.white,
                duration: const Duration(seconds: 2),
              );
            },
            child: const Icon(Icons.copy_rounded,
                color: Color(0xFF888888), size: 14),
          ),
        ],
      ),
    );
  }
}

// ─── Profile completion banner ───────────────────────────────────────────────
class _CompletionBanner extends StatelessWidget {
  final UserModel user;
  const _CompletionBanner({required this.user});

  int get _pct {
    int s = 0;
    if (user.avatar.isNotEmpty) s += 20;
    if (user.bio.isNotEmpty) s += 20;
    if (user.photos.isNotEmpty) s += 15;
    if (user.interests.isNotEmpty) s += 15;
    if (user.city.isNotEmpty) s += 15;
    if (user.isVerified) s += 15;
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final pct = _pct;
    if (pct >= 100) return const SizedBox();
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Get.toNamed(AppRoutes.editProfile);
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F0),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFFCCCC)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded,
                color: Color(0xFFFF4444), size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(
                    color: Color(0xFFFF4444),
                    fontSize: 13,
                    height: 1.4,
                  ),
                  children: [
                    TextSpan(
                      text: 'Your profile is $pct% complete. ',
                    ),
                    const TextSpan(
                      text: 'Complete it to make finding friends easier!',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Stats row: Friends | Following | Followers | Visitors ───────────────────
class _StatsRow extends StatelessWidget {
  final UserModel user;
  const _StatsRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          _StatsCell(
            value: _fmt(user.followers > 0 && user.following > 0
                ? (user.followers + user.following) ~/ 3
                : 0), // friends ≈ mutual connections
            label: 'Friends',
            onTap: () =>
                Get.toNamed(AppRoutes.followers, arguments: {'tab': 2}),
          ),
          _StatsDivider(),
          _StatsCell(
            value: _fmt(user.following),
            label: 'Following',
            onTap: () =>
                Get.toNamed(AppRoutes.followers, arguments: {'tab': 1}),
          ),
          _StatsDivider(),
          _StatsCell(
            value: _fmt(user.followers),
            label: 'Followers',
            onTap: () =>
                Get.toNamed(AppRoutes.followers, arguments: {'tab': 0}),
          ),
          _StatsDivider(),
          _StatsCell(
            value: _fmt(user.totalGiftsReceived),
            label: 'Visitors',
            onTap: () => Get.toNamed(AppRoutes.profileVisitors),
          ),
        ],
      ),
    );
  }
}

class _StatsCell extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback onTap;
  const _StatsCell(
      {required this.value, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF1A1A1A),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF888888),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: const Color(0xFFE0E0E0),
    );
  }
}

// ─── Coins + Points cards ─────────────────────────────────────────────────────
class _CoinsPointsRow extends StatelessWidget {
  final UserModel user;
  const _CoinsPointsRow({required this.user});

  @override
  Widget build(BuildContext context) {
    // Show "First Recharge" badge when user has few coins (never recharged)
    final showFirstRecharge = user.coins < 1000;

    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(12, showFirstRecharge ? 18 : 10, 12, 10),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            children: [
              // Coins card (yellow gradient)
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Get.toNamed(AppRoutes.recharge);
                  },
                  child: Container(
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFF9E6), Color(0xFFFFF3CC)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Coins',
                          style: TextStyle(
                            color: Color(0xFF888888),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _fmt(user.coins),
                          style: const TextStyle(
                            color: Color(0xFF1A1A1A),
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Points card (pink gradient)
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Get.toNamed(AppRoutes.wallet);
                  },
                  child: Container(
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFF0F5), Color(0xFFFFE0EE)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Points',
                          style: TextStyle(
                            color: Color(0xFF888888),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _fmt(user.totalGiftsReceived * 10),
                          style: const TextStyle(
                            color: Color(0xFF1A1A1A),
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          // "First Recharge" badge — centered on top, only for new users
          if (showFirstRecharge)
            Positioned(
              top: -12,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF8C42), Color(0xFFFFD700)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF8C42).withValues(alpha: 0.35),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🎁', style: TextStyle(fontSize: 11)),
                      SizedBox(width: 4),
                      Text(
                        'First Recharge',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── VIP section ─────────────────────────────────────────────────────────────
class _VipSection extends StatelessWidget {
  final UserModel user;
  const _VipSection({required this.user});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Get.toNamed(AppRoutes.vip);
      },
      child: Container(
        color: Colors.white,
        margin: const EdgeInsets.only(top: 10),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Crown icon
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.workspace_premium_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'VIP',
                          style: TextStyle(
                            color: Color(0xFF1A1A1A),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Get VIP & Enjoy Privileges',
                          style: TextStyle(
                            color: Color(0xFF888888),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'View',
                    style: TextStyle(color: Color(0xFF888888), fontSize: 13),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Color(0xFF888888), size: 18),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
          ],
        ),
      ),
    );
  }
}

// ─── Announcement banner ─────────────────────────────────────────────────────
class _AnnouncementBanner extends StatefulWidget {
  const _AnnouncementBanner();

  @override
  State<_AnnouncementBanner> createState() => _AnnouncementBannerState();
}

class _AnnouncementBannerState extends State<_AnnouncementBanner> {
  final PageController _ctrl = PageController();
  int _page = 0;

  static const _slides = [
    'IMPORTANT NOTICE TO ALL USERS\nThe platform strictly prohibits any form of gift exchange for cash rebate',
    'Keep your account safe. Never share your password with anyone.',
    'Report suspicious activity to our 24h support team.',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      height: 80,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A237E), Color(0xFF283593)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // Decorative dots pattern
          Positioned(
            left: 8,
            top: 8,
            child: Column(
              children: List.generate(
                3,
                (i) => Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          // Megaphone icon
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: Icon(
                Icons.campaign_rounded,
                color: Colors.white.withValues(alpha: 0.25),
                size: 40,
              ),
            ),
          ),
          // Text content
          PageView.builder(
            controller: _ctrl,
            onPageChanged: (i) => setState(() => _page = i),
            itemCount: _slides.length,
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 50, 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _slides[i],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          // Dots indicator
          Positioned(
            bottom: 6,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: _page == i ? 14 : 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: _page == i
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// END NEW LIGHT-THEME WIDGETS
// ═══════════════════════════════════════════════════════════════════════════

// ─── Feature Grid (light theme, 2×4 matching reference) ──────────────────────
class _FeatureGrid extends StatelessWidget {
  final UserModel user;
  const _FeatureGrid({required this.user});

  @override
  Widget build(BuildContext context) {
    final items = [
      const _GridItem(
          emoji: '🎁',
          label: 'Reward',
          color: Color(0xFFFF4D8D),
          route: AppRoutes.dailyRewards),
      const _GridItem(
          emoji: '🏆',
          label: 'Rank',
          color: Color(0xFFFF8C42),
          route: AppRoutes.ranking),
      const _GridItem(
          emoji: '🎮',
          label: 'Fun Island',
          color: Color(0xFF4CAF50),
          route: AppRoutes.gamesLobby),
      const _GridItem(
          emoji: '🛍️',
          label: 'Store',
          color: Color(0xFF00BCD4),
          route: AppRoutes.shop),
      const _GridItem(
          emoji: '💌',
          label: 'Invite',
          color: Color(0xFFE91E63),
          route: AppRoutes.invite,
          badge: 'Earn: \$25.6/pk'),
      const _GridItem(
          emoji: '💎',
          label: 'Honor Level',
          color: Color(0xFF9C27B0),
          route: AppRoutes.hostLevel),
      const _GridItem(
          emoji: '❤️',
          label: 'Fan Club',
          color: Color(0xFFFF4D8D),
          route: AppRoutes.fansClub),
      const _GridItem(
          emoji: '🏅',
          label: 'Medal Wall',
          color: Color(0xFFFF8C42),
          route: AppRoutes.achievements),
    ];

    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 16,
        crossAxisSpacing: 8,
        childAspectRatio: 0.9,
        children: items.map((item) => _GridCell(item: item)).toList(),
      ),
    );
  }
}

class _GridItem {
  final String emoji;
  final String label;
  final Color color;
  final String route;
  final String? badge;
  const _GridItem({
    required this.emoji,
    required this.label,
    required this.color,
    required this.route,
    this.badge,
  });
}

class _GridCell extends StatelessWidget {
  final _GridItem item;
  const _GridCell({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Get.toNamed(item.route);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(item.emoji, style: const TextStyle(fontSize: 26)),
                ),
              ),
              if (item.badge != null)
                Positioned(
                  top: -6,
                  left: -4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4D8D),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 7,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.label,
            style: const TextStyle(
              color: Color(0xFF333333),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// --- Menu List (light theme, flat rows matching reference) -------------------
class _MenuList extends StatelessWidget {
  final UserModel user;
  final VoidCallback onShowSocialLinks;
  const _MenuList({required this.user, required this.onShowSocialLinks});

  @override
  Widget build(BuildContext context) {
    // Group 1: Streamer Center + Guardian
    // Group 2: Video Creator Center
    // Group 3: Help, Watch History, My Agency, Level, Backpack, Auth, Follow Us
    return Column(
      children: [
        const SizedBox(height: 10),
        // Group 1
        _MenuGroup(items: [
          _MenuRow(
            icon: Icons.live_tv_outlined,
            label: 'Streamer Center',
            onTap: () => Get.toNamed(AppRoutes.hostEarnings),
          ),
          _MenuRow(
            icon: Icons.shield_outlined,
            label: 'Guardian',
            onTap: () => Get.toNamed(AppRoutes.guardian),
          ),
        ]),
        const SizedBox(height: 10),
        // Group 2
        _MenuGroup(items: [
          _MenuRow(
            icon: Icons.videocam_outlined,
            label: 'Video Creator Center',
            onTap: () => Get.toNamed(AppRoutes.creatorFund),
          ),
        ]),
        const SizedBox(height: 10),
        // Group 3
        _MenuGroup(items: [
          _MenuRow(
            icon: Icons.sentiment_satisfied_alt_outlined,
            label: 'Help',
            trailing: const Text(
              '24h',
              style: TextStyle(color: Color(0xFF888888), fontSize: 13),
            ),
            onTap: () => Get.toNamed(AppRoutes.helpSupport),
          ),
          _MenuRow(
            icon: Icons.history_outlined,
            label: 'Watch History',
            onTap: () => Get.toNamed(AppRoutes.liveReplay),
          ),
          _MenuRow(
            icon: Icons.person_outline_rounded,
            label: 'My Agency',
            onTap: () => Get.toNamed(AppRoutes.agency),
          ),
          _MenuRow(
            icon: Icons.military_tech_outlined,
            label: 'Level',
            onTap: () => Get.toNamed(AppRoutes.levelRewards),
          ),
          _MenuRow(
            icon: Icons.backpack_outlined,
            label: 'Backpack',
            onTap: () => Get.toNamed(AppRoutes.backpack),
          ),
          _MenuRow(
            icon: Icons.verified_outlined,
            label: 'Auth',
            onTap: () => Get.toNamed(AppRoutes.verification),
          ),
          _MenuRow(
            icon: Icons.favorite_border_rounded,
            label: 'Follow Us',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // YouTube
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF0000),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow_rounded,
                      color: Colors.white, size: 14),
                ),
                const SizedBox(width: 4),
                // Facebook
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1877F2),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'f',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // TikTok
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFF010101),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.music_note_rounded,
                      color: Colors.white, size: 13),
                ),
                const SizedBox(width: 6),
              ],
            ),
            onTap: onShowSocialLinks,
          ),
        ]),
        const SizedBox(height: 10),
      ],
    );
  }
}

// ─── Menu group (white card) ──────────────────────────────────────────────────
class _MenuGroup extends StatelessWidget {
  final List<_MenuRow> items;
  const _MenuGroup({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: items.asMap().entries.map((e) {
          final i = e.key;
          final item = e.value;
          return Column(
            children: [
              if (i > 0)
                const Divider(
                  height: 1,
                  color: Color(0xFFF0F0F0),
                  indent: 52,
                ),
              item,
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ─── Single menu row ─────────────────────────────────────────────────────────
class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Icon(icon, color: const Color(0xFF555555), size: 22),
      title: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF1A1A1A),
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
      ),
      trailing: trailing ??
          const Icon(Icons.chevron_right_rounded,
              color: Color(0xFFBBBBBB), size: 20),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
    );
  }
}

// --- Social Links Sheet -------------------------------------------------------
class _SocialLinksSheet extends StatelessWidget {
  const _SocialLinksSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE0E0E0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Follow Us',
            style: TextStyle(
              color: Color(0xFF1A1A1A),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Stay connected on social media',
            style: TextStyle(color: Color(0xFF888888), fontSize: 13),
          ),
          const SizedBox(height: 24),
          _SocialLinkTile(
            icon: Icons.play_arrow_rounded,
            label: 'YouTube',
            handle: '@SashLive',
            color: const Color(0xFFFF0000),
            onTap: () {
              Get.back();
              Get.snackbar(
                'YouTube',
                'Opening YouTube @SashLive',
                backgroundColor: const Color(0xFFFF0000),
                colorText: Colors.white,
              );
            },
          ),
          const SizedBox(height: 12),
          _SocialLinkTile(
            icon: Icons.facebook_rounded,
            label: 'Facebook',
            handle: '@SashLive',
            color: const Color(0xFF1877F2),
            onTap: () {
              Get.back();
              Get.snackbar(
                'Facebook',
                'Opening Facebook @SashLive',
                backgroundColor: const Color(0xFF1877F2),
                colorText: Colors.white,
              );
            },
          ),
          const SizedBox(height: 12),
          _SocialLinkTile(
            icon: Icons.music_note_rounded,
            label: 'TikTok',
            handle: '@SashLive',
            color: const Color(0xFF010101),
            onTap: () {
              Get.back();
              Get.snackbar(
                'TikTok',
                'Opening TikTok @SashLive',
                backgroundColor: const Color(0xFF010101),
                colorText: Colors.white,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SocialLinkTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String handle;
  final Color color;
  final VoidCallback onTap;

  const _SocialLinkTile({
    required this.icon,
    required this.label,
    required this.handle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF1A1A1A),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    handle,
                    style: const TextStyle(
                      color: Color(0xFF888888),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: Color(0xFFBBBBBB), size: 20),
          ],
        ),
      ),
    );
  }
}

// --- QR Sheet -----------------------------------------------------------------
class _QrSheet extends StatelessWidget {
  final UserModel user;
  const _QrSheet({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'My QR Code',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Share to let others follow you',
            style: TextStyle(color: AppColors.grey, fontSize: 13),
          ),
          const SizedBox(height: 24),
          // QR placeholder
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Simulated QR grid
                CustomPaint(painter: _QrPainter(), size: const Size(180, 180)),
                // Center logo
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            user.displayName,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '@${user.username}',
            style: const TextStyle(color: AppColors.grey, fontSize: 13),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Get.back();
                    Share.share('Check out my profile on SashLive: https://sashlive.app/u/${user.username}');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.share_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Share Profile',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Clipboard.setData(
                    ClipboardData(
                      text: 'https://sashlive.app/u/${user.username}',
                    ),
                  );
                  Get.back();
                  Get.snackbar(
                    'Copied!',
                    'Profile link copied',
                    backgroundColor: AppColors.success,
                    colorText: Colors.white,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.link_rounded,
                    color: AppColors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final rng = Random(42);
    final cellSize = size.width / 20;
    for (int row = 0; row < 20; row++) {
      for (int col = 0; col < 20; col++) {
        // Corner squares
        final isCorner = (row < 5 && col < 5) ||
            (row < 5 && col > 14) ||
            (row > 14 && col < 5);
        if (isCorner || rng.nextBool()) {
          canvas.drawRect(
            Rect.fromLTWH(
              col * cellSize + 10,
              row * cellSize + 10,
              cellSize - 1,
              cellSize - 1,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// --- Tab Views ----------------------------------------------------------------
class _PostsTab extends StatelessWidget {
  final UserModel user;
  const _PostsTab({required this.user});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ctrl = Get.find<ProfileController>();
      final displayPosts = ctrl.userPosts;

      if (displayPosts.isEmpty && !ctrl.isLoading.value) {
        return _EmptyTabState(
          icon: Icons.grid_view_rounded,
          title: 'No Posts Yet',
          subtitle: 'Share your moments with the world',
          actionLabel: 'Create Post',
          onAction: () => Get.toNamed(AppRoutes.createPost),
        );
      } else if (displayPosts.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: displayPosts.length,
      itemBuilder: (_, i) {
        final post = displayPosts[i];
        return GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.postDetail, arguments: post),
          child: Stack(
            fit: StackFit.expand,
            children: [
              post.mediaUrls.isNotEmpty
                  ? Image.network(
                      post.mediaUrls.first,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFEEEEEE),
                        child: const Icon(Icons.image_rounded,
                            color: Color(0xFFAAAAAA)),
                      ),
                    )
                  : Container(
                      color: const Color(0xFFEEEEEE),
                      child: const Icon(Icons.image_rounded,
                          color: Color(0xFFAAAAAA)),
                    ),
              // Like count overlay
              Positioned(
                bottom: 4,
                left: 4,
                child: Row(
                  children: [
                    const Icon(Icons.favorite_rounded,
                        color: Colors.white, size: 12),
                    const SizedBox(width: 3),
                    Text(
                      _fmt(post.likes),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                      ),
                    ),
                  ],
                ),
              ),
              // Video indicator
              if (post.type.name == 'video' || post.type.name == 'reel')
                const Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(Icons.play_circle_filled_rounded,
                      color: Colors.white, size: 18),
                ),
            ],
          ),
        );
      },
    );
    });
  }
}

class _ReelsTab extends StatelessWidget {
  final UserModel user;
  const _ReelsTab({required this.user});

  @override
  Widget build(BuildContext context) {
    // Mock 6 reels — in production these come from the user's reel posts
    const reelCount = 6;
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        childAspectRatio: 0.6,
      ),
      itemCount: reelCount,
      itemBuilder: (_, i) {
        return GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.reels),
          child: Container(
            color: const Color(0xFFEEEEEE),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  'https://picsum.photos/seed/reel$i${user.uid.hashCode}/200/350',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(color: const Color(0xFFDDDDDD)),
                ),
                // Play icon
                const Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(Icons.play_circle_filled_rounded,
                      color: Colors.white, size: 20),
                ),
                // View count
                Positioned(
                  bottom: 4,
                  left: 4,
                  child: Row(
                    children: [
                      const Icon(Icons.visibility_rounded,
                          color: Colors.white, size: 12),
                      const SizedBox(width: 3),
                      Text(
                        _fmt(1200 + i * 340),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LikedTab extends StatelessWidget {
  final UserModel user;
  const _LikedTab({required this.user});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ctrl = Get.find<ProfileController>();
      final liked = ctrl.userPosts.where((p) => p.likedBy.contains(user.uid)).take(4).toList();
      if (liked.isEmpty) {
        return const _EmptyTabState(
          icon: Icons.favorite_border_rounded,
          title: 'No Liked Posts',
          subtitle: 'Posts you like will appear here',
        );
      }
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: liked.length,
      itemBuilder: (_, i) {
        final post = liked[i];
        return GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.postDetail, arguments: post),
          child: post.mediaUrls.isNotEmpty
              ? Image.network(
                  post.mediaUrls.first,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFEEEEEE),
                    child: const Icon(Icons.image_rounded,
                        color: Color(0xFFAAAAAA)),
                  ),
                )
              : Container(
                  color: const Color(0xFFEEEEEE),
                  child:
                      const Icon(Icons.image_rounded, color: Color(0xFFAAAAAA)),
                ),
        );
      },
    );
    });
  }
}

class _SavedTab extends StatelessWidget {
  final UserModel user;
  const _SavedTab({required this.user});

  @override
  Widget build(BuildContext context) {
    return const _EmptyTabState(
      icon: Icons.bookmark_border_rounded,
      title: 'No Saved Posts',
      subtitle: 'Bookmark posts to find them easily later',
    );
  }
}

class _EmptyTabState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  const _EmptyTabState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Icon(icon, color: const Color(0xFFAAAAAA), size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF1A1A1A),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFF888888),
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              GestureDetector(
                onTap: onAction,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    actionLabel!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
