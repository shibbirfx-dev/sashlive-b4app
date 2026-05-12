import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../theme/app_colors.dart';

/// Enhanced Notification Center
class EnhancedNotificationCenter extends StatelessWidget {
  const EnhancedNotificationCenter({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () {
              Get.snackbar('Success', 'All notifications marked as read');
            },
            tooltip: 'Mark all as read',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Get.toNamed('/push-settings'),
            tooltip: 'Notification settings',
          ),
        ],
      ),
      body: ListView(
        children: [
          _buildNotificationItem(
            icon: Icons.favorite,
            iconColor: Colors.red,
            title: 'New Follower',
            message: 'John Doe started following you',
            time: DateTime.now().subtract(const Duration(minutes: 5)),
            isUnread: true,
            onTap: () => Get.toNamed('/user-profile', arguments: 'john_doe'),
          ),
          _buildNotificationItem(
            icon: Icons.card_giftcard,
            iconColor: Colors.pink,
            title: 'Gift Received',
            message: 'Sarah sent you a Diamond ??',
            time: DateTime.now().subtract(const Duration(minutes: 15)),
            isUnread: true,
            onTap: () {},
          ),
          _buildNotificationItem(
            icon: Icons.videocam,
            iconColor: Colors.red,
            title: 'Live Started',
            message: 'Emma is now live!',
            time: DateTime.now().subtract(const Duration(hours: 1)),
            isUnread: true,
            onTap: () => Get.toNamed('/watch-live'),
          ),
          _buildNotificationItem(
            icon: Icons.comment,
            iconColor: Colors.blue,
            title: 'New Comment',
            message: 'Mike commented on your post: "Amazing!"',
            time: DateTime.now().subtract(const Duration(hours: 2)),
            isUnread: false,
            onTap: () => Get.toNamed('/post-detail'),
          ),
          _buildNotificationItem(
            icon: Icons.emoji_events,
            iconColor: Colors.amber,
            title: 'Achievement Unlocked',
            message: 'You earned "Social Butterfly" badge!',
            time: DateTime.now().subtract(const Duration(hours: 3)),
            isUnread: false,
            onTap: () {},
          ),
          _buildNotificationItem(
            icon: Icons.account_balance_wallet,
            iconColor: Colors.green,
            title: 'Withdrawal Processed',
            message: 'Your withdrawal of \$50 has been processed',
            time: DateTime.now().subtract(const Duration(days: 1)),
            isUnread: false,
            onTap: () => Get.toNamed('/transactions'),
          ),
          _buildNotificationItem(
            icon: Icons.star,
            iconColor: Colors.purple,
            title: 'Level Up!',
            message: 'Congratulations! You reached Level 25',
            time: DateTime.now().subtract(const Duration(days: 2)),
            isUnread: false,
            onTap: () {},
          ),
          _buildNotificationItem(
            icon: Icons.event,
            iconColor: Colors.orange,
            title: 'Event Reminder',
            message: 'Music Festival starts in 1 hour',
            time: DateTime.now().subtract(const Duration(days: 2)),
            isUnread: false,
            onTap: () => Get.toNamed('/event-detail'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required DateTime time,
    required bool isUnread,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isUnread
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUnread
              ? AppColors.primary.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isUnread)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              message,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              timeago.format(time),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          tooltip: 'More options',
          icon: const Icon(Icons.more_vert, color: Colors.white54),
          onPressed: () {
            _showNotificationOptions();
          },
        ),
      ),
    );
  }

  void _showNotificationOptions() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A2E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white30,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.done, color: Colors.white),
              title: const Text(
                'Mark as read',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Get.back();
                Get.snackbar('Success', 'Marked as read');
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                Get.back();
                Get.snackbar('Deleted', 'Notification deleted');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// In-App Notification Banner
class InAppNotificationBanner extends StatefulWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const InAppNotificationBanner({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    this.color = Colors.blue,
    this.onTap,
  });

  @override
  State<InAppNotificationBanner> createState() =>
      _InAppNotificationBannerState();
}

class _InAppNotificationBannerState extends State<InAppNotificationBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ),);

    _controller.forward();

    // Auto dismiss after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        _controller.reverse().then((_) {
          if (mounted) {
            // Remove from overlay
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: GestureDetector(
        onTap: () {
          _controller.reverse();
          widget.onTap?.call();
        },
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.5),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(widget.icon, color: Colors.white, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Helper function to show in-app notification
void showInAppNotification({
  required String title,
  required String message,
  required IconData icon,
  Color color = Colors.blue,
  VoidCallback? onTap,
}) {
  final overlay = Overlay.of(Get.context!);
  final overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      top: MediaQuery.of(context).padding.top,
      left: 0,
      right: 0,
      child: InAppNotificationBanner(
        title: title,
        message: message,
        icon: icon,
        color: color,
        onTap: onTap,
      ),
    ),
  );

  overlay.insert(overlayEntry);

  Future.delayed(const Duration(seconds: 4), () {
    overlayEntry.remove();
  });
}
