import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Live Room Menu - More options during live stream
class LiveRoomMenu extends StatelessWidget {
  final bool isHost;
  final VoidCallback onShareRoom;
  final VoidCallback onReportRoom;
  final VoidCallback onBlockUser;
  final VoidCallback onInviteGuests;
  final VoidCallback onRoomSettings;
  final VoidCallback onViewerList;
  final VoidCallback onModerators;

  const LiveRoomMenu({
    super.key,
    required this.isHost,
    required this.onShareRoom,
    required this.onReportRoom,
    required this.onBlockUser,
    required this.onInviteGuests,
    required this.onRoomSettings,
    required this.onViewerList,
    required this.onModerators,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              'Room Options',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Divider(color: Colors.white12),

          // Menu items
          if (isHost) ...[
            _MenuItem(
              icon: Icons.settings,
              title: 'Room Settings',
              onTap: onRoomSettings,
            ),
            _MenuItem(
              icon: Icons.people,
              title: 'Viewer List',
              subtitle: 'See who\'s watching',
              onTap: onViewerList,
            ),
            _MenuItem(
              icon: Icons.person_add,
              title: 'Invite Guests',
              subtitle: 'Invite co-hosts',
              onTap: onInviteGuests,
            ),
            _MenuItem(
              icon: Icons.shield,
              title: 'Moderators',
              subtitle: 'Manage moderators',
              onTap: onModerators,
            ),
            const Divider(color: Colors.white12),
          ],

          _MenuItem(
            icon: Icons.share,
            title: 'Share Room',
            onTap: onShareRoom,
          ),

          if (!isHost) ...[
            _MenuItem(
              icon: Icons.block,
              title: 'Block User',
              color: Colors.orange,
              onTap: onBlockUser,
            ),
            _MenuItem(
              icon: Icons.report,
              title: 'Report Room',
              color: Colors.red,
              onTap: onReportRoom,
            ),
          ],

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: color ?? Colors.white,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            )
          : null,
      trailing: const Icon(
        Icons.arrow_forward_ios,
        color: Colors.white54,
        size: 16,
      ),
      onTap: () {
        Get.back();
        onTap();
      },
    );
  }
}

