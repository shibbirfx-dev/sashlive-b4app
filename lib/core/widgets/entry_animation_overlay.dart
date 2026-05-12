import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../theme/app_colors.dart';

/// Entry Animation Overlay for VIP and Nobility users
/// Displays special entrance animations when users join a room
class EntryAnimationOverlay extends StatefulWidget {
  final UserModel user;
  final VoidCallback? onComplete;

  const EntryAnimationOverlay({
    super.key,
    required this.user,
    this.onComplete,
  });

  @override
  State<EntryAnimationOverlay> createState() => _EntryAnimationOverlayState();
}

class _EntryAnimationOverlayState extends State<EntryAnimationOverlay>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.6, curve: Curves.easeOut),
      ),
    );

    _controller.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          _controller.reverse().then((_) {
            widget.onComplete?.call();
          });
        }
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.paused) {
      _controller.stop();
    } else if (state == AppLifecycleState.resumed) {
      if (!_controller.isAnimating) _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: Container(
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.only(top: 100),
            child: SlideTransition(
              position: _slideAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: _buildEntryCard(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEntryCard() {
    final isVip = widget.user.vipLevel > 0;
    final hasNobility = widget.user.nobilityRank != null &&
        widget.user.nobilityRank!.isNotEmpty;

    Color primaryColor = AppColors.primary;
    String title = '${widget.user.displayName} joined';
    IconData icon = Icons.person;
    List<Color> gradientColors = [AppColors.primary, AppColors.secondary];

    if (hasNobility) {
      // Nobility takes precedence
      switch (widget.user.nobilityRank) {
        case 'Emperor':
          primaryColor = const Color(0xFFFF0000);
          icon = Icons.workspace_premium;
          gradientColors = [const Color(0xFFFF0000), const Color(0xFFFF6B6B)];
          title = '?? Emperor ${widget.user.displayName} has arrived!';
          break;
        case 'King':
          primaryColor = const Color(0xFFFFD700);
          icon = Icons.workspace_premium;
          gradientColors = [const Color(0xFFFFD700), const Color(0xFFFFA500)];
          title = '?? King ${widget.user.displayName} has arrived!';
          break;
        case 'Duke':
          primaryColor = const Color(0xFF9370DB);
          icon = Icons.workspace_premium;
          gradientColors = [const Color(0xFF9370DB), const Color(0xFFBA55D3)];
          title = '??? Duke ${widget.user.displayName} has arrived!';
          break;
        case 'Marquis':
          primaryColor = const Color(0xFF4169E1);
          icon = Icons.military_tech;
          gradientColors = [const Color(0xFF4169E1), const Color(0xFF6495ED)];
          title = '??? Marquis ${widget.user.displayName} has arrived!';
          break;
        case 'Earl':
          primaryColor = const Color(0xFF00CED1);
          icon = Icons.military_tech;
          gradientColors = [const Color(0xFF00CED1), const Color(0xFF48D1CC)];
          title = '? Earl ${widget.user.displayName} has arrived!';
          break;
        case 'Viscount':
          primaryColor = const Color(0xFF32CD32);
          icon = Icons.stars;
          gradientColors = [const Color(0xFF32CD32), const Color(0xFF90EE90)];
          title = '? Viscount ${widget.user.displayName} has arrived!';
          break;
        case 'Baron':
          primaryColor = const Color(0xFFC0C0C0);
          icon = Icons.stars;
          gradientColors = [const Color(0xFFC0C0C0), const Color(0xFFD3D3D3)];
          title = '? Baron ${widget.user.displayName} has arrived!';
          break;
      }
    } else if (isVip) {
      // VIP animation
      primaryColor = AppColors.vipGold;
      icon = Icons.workspace_premium;
      gradientColors = [
        AppColors.vipGold,
        AppColors.vipGold.withValues(alpha: 0.6),
      ];
      title = '? VIP ${widget.user.vipLevel} ${widget.user.displayName} joined';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.5),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar with frame
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 8,
                ),
              ],
            ),
            child: CircleAvatar(
              backgroundImage: widget.user.avatar.isNotEmpty
                  ? NetworkImage(widget.user.avatar)
                  : null,
              child: widget.user.avatar.isEmpty
                  ? Icon(icon, color: Colors.white, size: 28)
                  : null,
            ),
          ),
          const SizedBox(width: 16),
          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: Colors.black45,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.user.level > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.star,
                          color: Colors.white.withValues(alpha: 0.9),
                          size: 14,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Level ${widget.user.level}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Decorative rank/VIP icon — excluded from semantics because
          // the title text already conveys the user's rank information.
          ExcludeSemantics(
            child: Icon(
              icon,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  /// Show entry animation overlay
  // ignore: unused_element
  static void show(BuildContext context, UserModel user) {
    // Only show for VIP or Nobility users
    if (user.vipLevel == 0 &&
        (user.nobilityRank == null || user.nobilityRank!.isEmpty)) {
      return;
    }

    final overlay = OverlayEntry(
      builder: (context) => EntryAnimationOverlay(
        user: user,
        onComplete: () {
          // Remove overlay after animation completes
        },
      ),
    );

    Overlay.of(context).insert(overlay);

    // Auto-remove after animation duration
    Future.delayed(const Duration(milliseconds: 3500), () {
      overlay.remove();
    });
  }
}
