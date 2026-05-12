import 'package:flutter/material.dart';

/// Animated Badge Widget - For VIP, Level, Nobility badges
class AnimatedBadge extends StatefulWidget {
  final String text;
  final Color color;
  final IconData? icon;
  final bool isPulsing;
  final bool hasGlow;
  final double size;

  const AnimatedBadge({
    super.key,
    required this.text,
    required this.color,
    this.icon,
    this.isPulsing = false,
    this.hasGlow = false,
    this.size = 24,
  });

  @override
  State<AnimatedBadge> createState() => _AnimatedBadgeState();
}

class _AnimatedBadgeState extends State<AnimatedBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.isPulsing) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget badge = Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.size * 0.4,
        vertical: widget.size * 0.2,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [widget.color, widget.color.withValues(alpha: 0.7)],
        ),
        borderRadius: BorderRadius.circular(widget.size * 0.4),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: widget.hasGlow
            ? [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.5),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.icon != null) ...[
            Icon(
              widget.icon,
              color: Colors.white,
              size: widget.size * 0.7,
            ),
            SizedBox(width: widget.size * 0.2),
          ],
          Text(
            widget.text,
            style: TextStyle(
              color: Colors.white,
              fontSize: widget.size * 0.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );

    if (widget.isPulsing) {
      return ScaleTransition(
        scale: _scaleAnimation,
        child: badge,
      );
    }

    return badge;
  }
}

/// VIP Badge
class VIPBadge extends StatelessWidget {
  final int level;
  final bool isPulsing;

  const VIPBadge({
    super.key,
    required this.level,
    this.isPulsing = false,
  });

  Color _getVIPColor() {
    if (level >= 5) return const Color(0xFFFFD700); // Diamond - Gold
    if (level >= 4) return const Color(0xFFE5E4E2); // Platinum - Silver
    if (level >= 3) return const Color(0xFFCD7F32); // Gold - Bronze
    if (level >= 2) return const Color(0xFFC0C0C0); // Silver
    return const Color(0xFFCD7F32); // Bronze
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBadge(
      text: 'VIP$level',
      color: _getVIPColor(),
      icon: Icons.diamond,
      isPulsing: isPulsing,
      hasGlow: level >= 4,
    );
  }
}

/// Level Badge
class LevelBadge extends StatelessWidget {
  final int level;

  const LevelBadge({
    super.key,
    required this.level,
  });

  Color _getLevelColor() {
    if (level >= 80) return Colors.purple;
    if (level >= 60) return Colors.red;
    if (level >= 40) return Colors.orange;
    if (level >= 20) return Colors.blue;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBadge(
      text: 'Lv.$level',
      color: _getLevelColor(),
      icon: Icons.star,
      size: 20,
    );
  }
}

/// Nobility Badge
class NobilityBadge extends StatelessWidget {
  final String title;
  final int tier;

  const NobilityBadge({
    super.key,
    required this.title,
    required this.tier,
  });

  Color _getNobilityColor() {
    switch (tier) {
      case 7:
        return const Color(0xFF9C27B0); // Emperor - Purple
      case 6:
        return const Color(0xFFFFD700); // King - Gold
      case 5:
        return const Color(0xFF2196F3); // Duke - Blue
      case 4:
        return const Color(0xFF4CAF50); // Marquis - Green
      case 3:
        return const Color(0xFFFF9800); // Earl - Orange
      case 2:
        return const Color(0xFFC0C0C0); // Viscount - Silver
      default:
        return const Color(0xFFCD7F32); // Baron - Bronze
    }
  }

  IconData _getNobilityIcon() {
    if (tier >= 6) return Icons.workspace_premium;
    if (tier >= 4) return Icons.military_tech;
    return Icons.shield;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBadge(
      text: title,
      color: _getNobilityColor(),
      icon: _getNobilityIcon(),
      isPulsing: tier >= 6,
      hasGlow: tier >= 5,
      size: 26,
    );
  }
}

/// Host Badge
class HostBadge extends StatelessWidget {
  const HostBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return const AnimatedBadge(
      text: 'HOST',
      color: Colors.red,
      icon: Icons.videocam,
      isPulsing: true,
      hasGlow: true,
      size: 22,
    );
  }
}

/// Guardian Badge
class GuardianBadge extends StatelessWidget {
  final String tier; // Diamond, Gold, Silver

  const GuardianBadge({
    super.key,
    required this.tier,
  });

  Color _getGuardianColor() {
    switch (tier.toLowerCase()) {
      case 'diamond':
        return const Color(0xFFB9F2FF);
      case 'gold':
        return const Color(0xFFFFD700);
      default:
        return const Color(0xFFC0C0C0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBadge(
      text: tier,
      color: _getGuardianColor(),
      icon: Icons.shield,
      hasGlow: tier.toLowerCase() == 'diamond',
      size: 22,
    );
  }
}

/// New User Badge
class NewUserBadge extends StatelessWidget {
  const NewUserBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return const AnimatedBadge(
      text: 'NEW',
      color: Colors.green,
      icon: Icons.fiber_new,
      isPulsing: true,
      size: 20,
    );
  }
}

/// Online Badge
class OnlineBadge extends StatelessWidget {
  const OnlineBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: Colors.green,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.5),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}

