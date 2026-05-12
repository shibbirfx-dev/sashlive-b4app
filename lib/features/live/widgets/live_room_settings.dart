import 'package:flutter/material.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Live room settings panel
class LiveRoomSettings extends StatelessWidget {
  final bool isHost;
  final Function(String) onSettingChange;

  const LiveRoomSettings({
    super.key,
    required this.isHost,
    required this.onSettingChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Room Settings',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isHost) ...[
            _buildSettingTile(
              icon: Icons.lock,
              title: 'Make Room Private',
              subtitle: 'Require password to join',
              onTap: () => onSettingChange('private'),
            ),
            _buildSettingTile(
              icon: Icons.block,
              title: 'Block List',
              subtitle: 'Manage blocked users',
              onTap: () => onSettingChange('blocklist'),
            ),
            _buildSettingTile(
              icon: Icons.admin_panel_settings,
              title: 'Moderators',
              subtitle: 'Manage room moderators',
              onTap: () => onSettingChange('moderators'),
            ),
            _buildSettingTile(
              icon: Icons.music_note,
              title: 'Background Music',
              subtitle: 'Play music in room',
              onTap: () => onSettingChange('music'),
            ),
            _buildSettingTile(
              icon: Icons.palette,
              title: 'Room Theme',
              subtitle: 'Change room appearance',
              onTap: () => onSettingChange('theme'),
            ),
          ],
          _buildSettingTile(
            icon: Icons.volume_up,
            title: 'Audio Settings',
            subtitle: 'Adjust volume and quality',
            onTap: () => onSettingChange('audio'),
          ),
          _buildSettingTile(
            icon: Icons.videocam,
            title: 'Video Quality',
            subtitle: 'Change video resolution',
            onTap: () => onSettingChange('video'),
          ),
          _buildSettingTile(
            icon: Icons.report,
            title: 'Report Room',
            subtitle: 'Report inappropriate content',
            onTap: () => onSettingChange('report'),
            textColor: Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? AppColors.primary),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white54),
      onTap: onTap,
    );
  }
}


