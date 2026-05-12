import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

/// Entry banner that slides in from the left when a user joins the live room.
/// Shows VIP badge and entry animation for premium users.
class EntryBanner extends StatefulWidget {
  final String userName;
  final String userAvatar;
  final int vipLevel;
  final VoidCallback? onDismiss;

  const EntryBanner({
    super.key,
    required this.userName,
    required this.userAvatar,
    this.vipLevel = 0,
    this.onDismiss,
  });

  @override
  State<EntryBanner> createState() => _EntryBannerState();
}

class _EntryBannerState extends State<EntryBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slide;
  late Animation<double> _fade;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _slide = Tween<Offset>(
      begin: const Offset(-1.5, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));

    _ctrl.forward();

    // Auto-dismiss after 3 seconds
    _dismissTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        _ctrl.reverse().then((_) => widget.onDismiss?.call());
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _dismissTimer?.cancel();
    super.dispose();
  }

  Color get _vipColor {
    switch (widget.vipLevel) {
      case 5:
        return AppColors.diamondBlue;
      case 4:
        return AppColors.vipGold;
      case 3:
        return AppColors.primary;
      case 2:
        return AppColors.rankSilver;
      case 1:
        return AppColors.rankBronze;
      default:
        return AppColors.grey;
    }
  }

  String get _vipLabel {
    switch (widget.vipLevel) {
      case 5:
        return '💎 Diamond VIP';
      case 4:
        return '🔮 Platinum VIP';
      case 3:
        return '⭐ Gold VIP';
      case 2:
        return '🥈 Silver VIP';
      case 1:
        return '🥉 Bronze VIP';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slide,
      child: FadeTransition(
        opacity: _fade,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withValues(alpha: 0.85),
                Colors.black.withValues(alpha: 0.6),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: widget.vipLevel > 0
                ? Border.all(
                    color: _vipColor.withValues(alpha: 0.6),
                    width: 1.5,
                  )
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // VIP frame effect
              if (widget.vipLevel >= 3)
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [_vipColor, _vipColor.withValues(alpha: 0.5)],
                    ),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: UserAvatar(url: widget.userAvatar, size: 32),
                )
              else
                UserAvatar(url: widget.userAvatar, size: 32),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.userName,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      if (widget.vipLevel > 0) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: _vipColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _vipColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            _vipLabel,
                            style: TextStyle(
                              color: _vipColor,
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const Text(
                    'entered the room',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Manager widget that shows entry banners in a queue
class EntryBannerQueue extends StatefulWidget {
  const EntryBannerQueue({super.key});

  @override
  State<EntryBannerQueue> createState() => _EntryBannerQueueState();
}

class _EntryBannerQueueState extends State<EntryBannerQueue> {
  final List<Map<String, dynamic>> _queue = [];
  Timer? _spawnTimer;

  @override
  void initState() {
    super.initState();
    // Simulate users joining
    _spawnTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (mounted) {
        _addEntry();
      }
    });
    // First entry after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) _addEntry();
    });
  }

  void _addEntry() {
    final entries = [
      {
        'name': 'Luna Star',
        'avatar': 'https://i.pravatar.cc/150?img=5',
        'vip': 5,
      },
      {
        'name': 'Alex Gamer',
        'avatar': 'https://i.pravatar.cc/150?img=8',
        'vip': 2,
      },
      {
        'name': 'Sofia',
        'avatar': 'https://i.pravatar.cc/150?img=9',
        'vip': 4,
      },
      {
        'name': 'Kai',
        'avatar': 'https://i.pravatar.cc/150?img=12',
        'vip': 3,
      },
      {
        'name': 'User123',
        'avatar': 'https://i.pravatar.cc/150?img=15',
        'vip': 0,
      },
    ];
    final entry = entries[DateTime.now().second % entries.length];
    setState(() => _queue.add({...entry, 'id': DateTime.now().toString()}));
    // Keep max 2 banners
    if (_queue.length > 2) _queue.removeAt(0);
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _queue
          .map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: EntryBanner(
                key: ValueKey(e['id']),
                userName: e['name'] as String,
                userAvatar: e['avatar'] as String,
                vipLevel: e['vip'] as int,
                onDismiss: () {
                  if (mounted) setState(() => _queue.remove(e));
                },
              ),
            ),
          )
          .toList(),
    );
  }
}
