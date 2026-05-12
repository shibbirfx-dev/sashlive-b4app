import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../chat/screens/chat_list_screen.dart';
import '../../live/screens/live_list_screen.dart';
import '../../live/screens/party_list_screen.dart';
import '../../notifications/controllers/notification_controller.dart';
import '../../profile/screens/profile_screen.dart';
import '../../square/screens/square_screen.dart';
import '../../wallet/controllers/wallet_controller.dart';
import '../controllers/main_controller.dart';

// ─── Main Shell ───────────────────────────────────────────────────────────────
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<MainController>();
    return Obx(
      () => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: AppColors.background,
          extendBody: true,
          body: Stack(
            children: [
              IndexedStack(
                index: ctrl.currentIndex.value,
                children: const [
                  LiveListScreen(), // 0  Home / Live
                  PartyListScreen(), // 1  Party
                  SquareScreen(), // 2  Square / Moments
                  ChatListScreen(), // 3  Messages
                  ProfileScreen(), // 4  Me
                ],
              ),
              // ── Floating LIVE button — visible only on Home tab ──────────
              if (ctrl.currentIndex.value == 0)
                Positioned(
                  right: 14,
                  bottom: MediaQuery.of(context).padding.bottom + 68,
                  child: const _FloatingLiveButton(),
                ),
              // ── Floating PARTY button — visible only on Party tab ─────────
              if (ctrl.currentIndex.value == 1)
                Positioned(
                  right: 14,
                  bottom: MediaQuery.of(context).padding.bottom + 68,
                  child: const _FloatingPartyButton(),
                ),
            ],
          ),
          bottomNavigationBar: _BottomNavBar(ctrl: ctrl),
        ),
      ),
    );
  }
}

// ─── Floating LIVE Button ─────────────────────────────────────────────────────
// Pink pill with camera icon + "LIVE" text — shown only on the Home tab.
// Tapping opens the Go Live mode sheet (same as long-pressing the nav tab).
class _FloatingLiveButton extends StatelessWidget {
  const _FloatingLiveButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.mediumImpact();
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (_) => const _GoLiveModeSheet(),
          );
        },
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF4D8D), Color(0xFFFF7043)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF4D8D).withValues(alpha: 0.45),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.videocam_rounded, color: Colors.white, size: 20),
              SizedBox(width: 6),
              Text(
                'LIVE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Floating PARTY Button ────────────────────────────────────────────────────
// Orange/gold pill with camera icon + "PARTY" text — shown only on Party tab.
// Tapping navigates to the Party Room screen.
class _FloatingPartyButton extends StatelessWidget {
  const _FloatingPartyButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.mediumImpact();
          Get.toNamed(AppRoutes.partyRoom);
        },
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFB300), Color(0xFFFF6F00)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFB300).withValues(alpha: 0.45),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.videocam_rounded, color: Colors.white, size: 20),
              SizedBox(width: 6),
              Text(
                'PARTY',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Bottom Navigation Bar ────────────────────────────────────────────────────
// 5 tabs: Home/Live | Party | Square/Moments | Messages | Me
class _BottomNavBar extends StatelessWidget {
  final MainController ctrl;
  const _BottomNavBar({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navBar,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.65),
            blurRadius: 20,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              // 0 ── Home / Live
              Expanded(child: _LiveHomeItem(ctrl: ctrl)),
              // 1 ── Party
              Expanded(
                child: _NavItem(
                  index: 1,
                  ctrl: ctrl,
                  label: 'Party',
                  activeWidget: const _GemIcon(active: true),
                  inactiveWidget: const _GemIcon(active: false),
                ),
              ),
              // 2 ── Square / Moments
              Expanded(
                child: _NavItem(
                  index: 2,
                  ctrl: ctrl,
                  label: 'Square',
                  activeWidget: const _CompassIcon(active: true),
                  inactiveWidget: const _CompassIcon(active: false),
                ),
              ),
              // 3 ── Messages
              Expanded(
                child: _NavItemBadge(
                  index: 3,
                  ctrl: ctrl,
                  label: 'Messages',
                  activeWidget: const _ChatDotsIcon(active: true),
                  inactiveWidget: const _ChatDotsIcon(active: false),
                ),
              ),
              // 4 ── Me
              Expanded(
                child: _NavItem(
                  index: 4,
                  ctrl: ctrl,
                  label: 'Me',
                  activeWidget: const _MeIcon(active: true),
                  inactiveWidget: const _MeIcon(active: false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Home/Live nav item ───────────────────────────────────────────────────────
// Active  → blue gradient rounded pill with TV icon + "LIVE" text
// Inactive → grey TV icon + "LIVE" label below
class _LiveHomeItem extends StatelessWidget {
  final MainController ctrl;
  const _LiveHomeItem({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final active = ctrl.currentIndex.value == 0;
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            await HapticFeedback.selectionClick();
            ctrl.changeTab(0);
          },
          onLongPress: () {
            HapticFeedback.mediumImpact();
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (_) => const _GoLiveModeSheet(),
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                padding: EdgeInsets.symmetric(
                  horizontal: active ? 10 : 0,
                  vertical: active ? 6 : 0,
                ),
                decoration: BoxDecoration(
                  gradient: active
                      ? const LinearGradient(
                          colors: [Color(0xFF4A90E2), Color(0xFF7B5FFF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  borderRadius: BorderRadius.circular(active ? 12 : 0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _TvIcon(active: active),
                    if (active) ...[
                      const SizedBox(width: 5),
                      const Text(
                        'LIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!active) ...[
                const SizedBox(height: 3),
                const Text(
                  'LIVE',
                  style: TextStyle(
                    color: AppColors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}

// ─── Generic nav item ─────────────────────────────────────────────────────────
class _NavItem extends StatelessWidget {
  final int index;
  final MainController ctrl;
  final String label;
  final Widget activeWidget;
  final Widget inactiveWidget;

  const _NavItem({
    required this.index,
    required this.ctrl,
    required this.label,
    required this.activeWidget,
    required this.inactiveWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final active = ctrl.currentIndex.value == index;
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            await HapticFeedback.selectionClick();
            ctrl.changeTab(index);
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: KeyedSubtree(
                  key: ValueKey(active),
                  child: active ? activeWidget : inactiveWidget,
                ),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                style: TextStyle(
                  fontSize: 10,
                  fontFamily: 'Poppins',
                  color: active ? AppColors.primary : AppColors.grey,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      );
    });
  }
}

// ─── Nav item with unread badge ───────────────────────────────────────────────
class _NavItemBadge extends StatelessWidget {
  final int index;
  final MainController ctrl;
  final String label;
  final Widget activeWidget;
  final Widget inactiveWidget;

  const _NavItemBadge({
    required this.index,
    required this.ctrl,
    required this.label,
    required this.activeWidget,
    required this.inactiveWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final active = ctrl.currentIndex.value == index;
      int unread = 0;
      try {
        unread = Get.find<NotificationController>().unreadMessages.value;
      } catch (_) {}

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            await HapticFeedback.selectionClick();
            ctrl.changeTab(index);
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (c, a) =>
                        ScaleTransition(scale: a, child: c),
                    child: KeyedSubtree(
                      key: ValueKey(active),
                      child: active ? activeWidget : inactiveWidget,
                    ),
                  ),
                  if (unread > 0)
                    Positioned(
                      top: -4,
                      right: -8,
                      child: Container(
                        constraints:
                            const BoxConstraints(minWidth: 15, minHeight: 15),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 3, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.navBar, width: 1.5),
                        ),
                        child: Text(
                          unread > 99 ? '99+' : '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Poppins',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                style: TextStyle(
                  fontSize: 10,
                  fontFamily: 'Poppins',
                  color: active ? AppColors.primary : AppColors.grey,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      );
    });
  }
}

// ─── Custom icon painters ─────────────────────────────────────────────────────

/// TV with antenna — Home/Live tab
class _TvIcon extends StatelessWidget {
  final bool active;
  const _TvIcon({required this.active});
  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.white : AppColors.grey;
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(painter: _TvPainter(color: color)),
    );
  }
}

class _TvPainter extends CustomPainter {
  final Color color;
  const _TvPainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    final h = size.height;
    // Screen body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.32, w * 0.88, h * 0.62),
        const Radius.circular(3),
      ),
      p,
    );
    // Left antenna
    canvas.drawLine(Offset(w * 0.32, h * 0.32), Offset(w * 0.18, h * 0.04), p);
    // Right antenna
    canvas.drawLine(Offset(w * 0.68, h * 0.32), Offset(w * 0.82, h * 0.04), p);
  }

  @override
  bool shouldRepaint(_TvPainter o) => o.color != color;
}

/// Gem / diamond outline — Party tab
class _GemIcon extends StatelessWidget {
  final bool active;
  const _GemIcon({required this.active});
  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.grey;
    return SizedBox(
      width: 24,
      height: 24,
      child: CustomPaint(painter: _GemPainter(color: color)),
    );
  }
}

class _GemPainter extends CustomPainter {
  final Color color;
  const _GemPainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;
    final w = size.width;
    final h = size.height;
    // Outer gem shape
    final outer = Path()
      ..moveTo(w * 0.28, h * 0.12)
      ..lineTo(w * 0.72, h * 0.12)
      ..lineTo(w * 0.96, h * 0.42)
      ..lineTo(w * 0.50, h * 0.92)
      ..lineTo(w * 0.04, h * 0.42)
      ..close();
    canvas.drawPath(outer, p);
    // Top facet lines
    canvas.drawLine(Offset(w * 0.28, h * 0.12), Offset(w * 0.50, h * 0.42), p);
    canvas.drawLine(Offset(w * 0.72, h * 0.12), Offset(w * 0.50, h * 0.42), p);
    // Girdle line
    canvas.drawLine(Offset(w * 0.04, h * 0.42), Offset(w * 0.96, h * 0.42), p);
  }

  @override
  bool shouldRepaint(_GemPainter o) => o.color != color;
}

/// Compass circle — Square/Moments tab
class _CompassIcon extends StatelessWidget {
  final bool active;
  const _CompassIcon({required this.active});
  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.grey;
    return SizedBox(
      width: 24,
      height: 24,
      child: CustomPaint(painter: _CompassPainter(color: color)),
    );
  }
}

class _CompassPainter extends CustomPainter {
  final Color color;
  const _CompassPainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;
    canvas.drawCircle(c, r, stroke);
    // North needle (solid)
    final north = Path()
      ..moveTo(c.dx, c.dy - r * 0.58)
      ..lineTo(c.dx + r * 0.22, c.dy + r * 0.08)
      ..lineTo(c.dx - r * 0.22, c.dy + r * 0.08)
      ..close();
    canvas.drawPath(north, fill);
    // South needle (faded)
    final southFill = Paint()
      ..color = color.withValues(alpha: 0.30)
      ..style = PaintingStyle.fill;
    final south = Path()
      ..moveTo(c.dx, c.dy + r * 0.58)
      ..lineTo(c.dx + r * 0.22, c.dy - r * 0.08)
      ..lineTo(c.dx - r * 0.22, c.dy - r * 0.08)
      ..close();
    canvas.drawPath(south, southFill);
  }

  @override
  bool shouldRepaint(_CompassPainter o) => o.color != color;
}

/// Chat bubble with two dots — Messages tab
class _ChatDotsIcon extends StatelessWidget {
  final bool active;
  const _ChatDotsIcon({required this.active});
  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.grey;
    return SizedBox(
      width: 24,
      height: 24,
      child: CustomPaint(painter: _ChatDotsPainter(color: color)),
    );
  }
}

class _ChatDotsPainter extends CustomPainter {
  final Color color;
  const _ChatDotsPainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;
    // Bubble body
    final bubble = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.06, w * 0.92, h * 0.70),
        const Radius.circular(5),
      ));
    canvas.drawPath(bubble, stroke);
    // Tail
    final tail = Path()
      ..moveTo(w * 0.20, h * 0.76)
      ..lineTo(w * 0.10, h * 0.94)
      ..lineTo(w * 0.36, h * 0.76);
    canvas.drawPath(tail, stroke);
    // Two dots
    canvas.drawCircle(Offset(w * 0.38, h * 0.41), w * 0.07, fill);
    canvas.drawCircle(Offset(w * 0.62, h * 0.41), w * 0.07, fill);
  }

  @override
  bool shouldRepaint(_ChatDotsPainter o) => o.color != color;
}

/// Chat bubble with person silhouette — Me tab
class _MeIcon extends StatelessWidget {
  final bool active;
  const _MeIcon({required this.active});
  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.grey;
    return SizedBox(
      width: 24,
      height: 24,
      child: CustomPaint(painter: _MePainter(color: color)),
    );
  }
}

class _MePainter extends CustomPainter {
  final Color color;
  const _MePainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;
    // Bubble body
    final bubble = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.06, w * 0.92, h * 0.70),
        const Radius.circular(5),
      ));
    canvas.drawPath(bubble, stroke);
    // Tail (right side — distinguishes from Messages)
    final tail = Path()
      ..moveTo(w * 0.64, h * 0.76)
      ..lineTo(w * 0.90, h * 0.94)
      ..lineTo(w * 0.78, h * 0.76);
    canvas.drawPath(tail, stroke);
    // Head circle
    canvas.drawCircle(Offset(w * 0.50, h * 0.30), w * 0.12, fill);
    // Shoulders arc
    final shoulders = Path()
      ..moveTo(w * 0.22, h * 0.66)
      ..quadraticBezierTo(w * 0.22, h * 0.50, w * 0.50, h * 0.50)
      ..quadraticBezierTo(w * 0.78, h * 0.50, w * 0.78, h * 0.66);
    canvas.drawPath(shoulders, stroke);
  }

  @override
  bool shouldRepaint(_MePainter o) => o.color != color;
}

// ─── Go Live Mode Sheet ───────────────────────────────────────────────────────
class _GoLiveModeSheet extends StatelessWidget {
  const _GoLiveModeSheet();

  static const _modes = [
    {
      'route': AppRoutes.goLive,
      'icon': Icons.videocam_rounded,
      'label': 'Video Live',
      'desc': 'Go live solo with your camera',
      'colors': [Color(0xFFFF0844), Color(0xFFFFB199)],
      'badge': null,
    },
    {
      'route': AppRoutes.audioRoom,
      'icon': Icons.mic_rounded,
      'label': 'Audio Room',
      'desc': 'Voice-only room with configurable seats',
      'colors': [Color(0xFF9C27B0), Color(0xFFE91E63)],
      'badge': null,
    },
    {
      'route': AppRoutes.partyRoom,
      'icon': Icons.people_rounded,
      'label': 'Party Room',
      'desc': 'Multi-guest audio/video room',
      'colors': [Color(0xFF6A11CB), Color(0xFF2575FC)],
      'badge': null,
    },
    {
      'route': AppRoutes.videoRoom,
      'icon': Icons.video_camera_front_rounded,
      'label': 'Video Room',
      'desc': 'Multi-host video grid room',
      'colors': [Color(0xFF11998E), Color(0xFF38EF7D)],
      'badge': null,
    },
    {
      'route': AppRoutes.pkBattle,
      'icon': Icons.sports_kabaddi_rounded,
      'label': 'PK Battle',
      'desc': '1v1 challenge with another host',
      'colors': [Color(0xFF6A11CB), Color(0xFF2575FC)],
      'badge': 'HOT',
    },
    {
      'route': AppRoutes.multiGuest,
      'icon': Icons.groups_rounded,
      'label': 'Multi-Guest',
      'desc': 'Up to 9 guests in one stream',
      'colors': [Color(0xFF9C27B0), Color(0xFFE91E63)],
      'badge': null,
    },
    {
      'route': AppRoutes.liveShopping,
      'icon': Icons.shopping_bag_rounded,
      'label': 'Live Shopping',
      'desc': 'Sell products during your stream',
      'colors': [Color(0xFF11998E), Color(0xFF38EF7D)],
      'badge': 'NEW',
    },
    {
      'route': AppRoutes.paidLive,
      'icon': Icons.monetization_on_rounded,
      'label': 'Paid Live',
      'desc': 'Charge a ticket price for entry',
      'colors': [Color(0xFFFFD700), Color(0xFFFFA500)],
      'badge': null,
    },
    {
      'route': AppRoutes.charityLive,
      'icon': Icons.favorite_rounded,
      'label': 'Charity Live',
      'desc': 'Stream for a good cause',
      'colors': [Color(0xFFFF4D8D), Color(0xFFFF8C42)],
      'badge': null,
    },
    {
      'route': AppRoutes.scheduledLive,
      'icon': Icons.calendar_month_rounded,
      'label': 'Schedule Live',
      'desc': 'Plan your stream in advance',
      'colors': [Color(0xFF2575FC), Color(0xFF6A11CB)],
      'badge': null,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.primaryGradient.createShader(b),
                          child: const Text(
                            'Start Live',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                        const Text(
                          'Choose your broadcast mode',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                  _CoinBalancePill(),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            // Mode list
            Expanded(
              child: ListView.builder(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: _modes.length,
                itemBuilder: (_, i) => _ModeTile(mode: _modes[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Coin Balance Pill ────────────────────────────────────────────────────────
class _CoinBalancePill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      int coins = 0;
      try {
        coins = Get.find<WalletController>().coins.value;
      } catch (_) {}
      return GestureDetector(
        onTap: () {
          Get.back();
          Get.toNamed(AppRoutes.recharge);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.coinGold.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.coinGold.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: AppColors.coinGold,
                size: 15,
              ),
              const SizedBox(width: 5),
              Text(
                _fmt(coins),
                style: const TextStyle(
                  color: AppColors.coinGold,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.add_circle_outline_rounded,
                color: AppColors.coinGold,
                size: 14,
              ),
            ],
          ),
        ),
      );
    });
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ─── Mode Tile ────────────────────────────────────────────────────────────────
class _ModeTile extends StatelessWidget {
  final Map<String, dynamic> mode;
  const _ModeTile({required this.mode});

  @override
  Widget build(BuildContext context) {
    final colors = mode['colors'] as List<Color>;
    final badge = mode['badge'] as String?;

    return GestureDetector(
      onTap: () {
        Get.back();
        Get.toNamed(mode['route'] as String);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                mode['icon'] as IconData,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        mode['label'] as String,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badge == 'HOT'
                                ? AppColors.error
                                : AppColors.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    mode['desc'] as String,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),
            // Start button — uses Material InkWell for ripple feedback
            Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Get.back();
                  Get.toNamed(mode['route'] as String);
                },
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: colors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Text(
                      'Start',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
