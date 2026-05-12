import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Connected Apps Screen ----------------------------------------------------
class ConnectedAppsScreen extends StatefulWidget {
  const ConnectedAppsScreen({super.key});
  @override
  State<ConnectedAppsScreen> createState() => _ConnectedAppsScreenState();
}

class _ConnectedAppsScreenState extends State<ConnectedAppsScreen> {
  final _connectedApps = <_ConnectedApp>[
    _ConnectedApp(
        'google',
        'Google',
        'google.com',
        Icons.g_mobiledata_rounded,
        const Color(0xFF4285F4),
        true,
        DateTime.now().subtract(const Duration(days: 30)),
        ['Profile', 'Email'],),
    _ConnectedApp(
        'facebook',
        'Facebook',
        'facebook.com',
        Icons.facebook_rounded,
        const Color(0xFF1877F2),
        true,
        DateTime.now().subtract(const Duration(days: 15)),
        ['Profile', 'Friends'],),
  ];

  static final _availableApps = [
    const _ConnectedApp(
        'twitter',
        'Twitter / X',
        'twitter.com',
        Icons.alternate_email_rounded,
        Color(0xFF1DA1F2),
        false,
        null,
        ['Profile', 'Tweets'],),
    const _ConnectedApp(
        'instagram',
        'Instagram',
        'instagram.com',
        Icons.camera_alt_rounded,
        Color(0xFFE1306C),
        false,
        null,
        ['Profile', 'Posts'],),
    const _ConnectedApp('tiktok', 'TikTok', 'tiktok.com', Icons.music_video_rounded,
        Color(0xFF000000), false, null, ['Profile', 'Videos'],),
    const _ConnectedApp(
        'youtube',
        'YouTube',
        'youtube.com',
        Icons.play_circle_rounded,
        Color(0xFFFF0000),
        false,
        null,
        ['Profile', 'Videos'],),
    const _ConnectedApp('discord', 'Discord', 'discord.com', Icons.discord_rounded,
        Color(0xFF5865F2), false, null, ['Profile', 'Servers'],),
    const _ConnectedApp('spotify', 'Spotify', 'spotify.com', Icons.music_note_rounded,
        Color(0xFF1DB954), false, null, ['Profile', 'Music'],),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text('?? Connected Apps',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',),),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
            ),
            child: const Row(children: [
              Icon(Icons.info_rounded, color: AppColors.info, size: 18),
              SizedBox(width: 8),
              Expanded(
                  child: Text(
                      'Connected apps can access your SashLive profile information. You can revoke access at any time.',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          height: 1.4,),),),
            ],),
          ),
          const SizedBox(height: 16),
          if (_connectedApps.isNotEmpty) ...[
            const _SectionLabel('Connected'),
            const SizedBox(height: 8),
            ..._connectedApps.map((app) => _AppCard(
                  app: app,
                  isConnected: true,
                  onAction: () => _showDisconnectDialog(context, app),
                ),),
            const SizedBox(height: 16),
          ],
          const _SectionLabel('Available to Connect'),
          const SizedBox(height: 8),
          ..._availableApps.map((app) => _AppCard(
                app: app,
                isConnected: false,
                onAction: () => _connect(app),
              ),),
        ],
      ),
    );
  }

  void _connect(_ConnectedApp app) {
    HapticFeedback.mediumImpact();
    setState(() {
      _connectedApps.add(_ConnectedApp(
        app.id,
        app.name,
        app.domain,
        app.icon,
        app.color,
        true,
        DateTime.now(),
        app.permissions,
      ),);
    });
    Get.snackbar(
        '? Connected!', '${app.name} has been connected to your account',
        backgroundColor: AppColors.success.withValues(alpha: 0.9),
        colorText: Colors.white,);
  }

  void _showDisconnectDialog(BuildContext context, _ConnectedApp app) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Disconnect ${app.name}',
            style: const TextStyle(color: AppColors.white),),
        content: Text('Remove ${app.name}\'s access to your SashLive account?',
            style: const TextStyle(color: AppColors.textSecondary),),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              setState(() => _connectedApps.removeWhere((a) => a.id == app.id));
              Get.snackbar('Disconnected', '${app.name} has been disconnected',
                  backgroundColor: AppColors.warning, colorText: Colors.white,);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  final _ConnectedApp app;
  final bool isConnected;
  final VoidCallback onAction;
  const _AppCard(
      {required this.app, required this.isConnected, required this.onAction,});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isConnected ? app.color.withValues(alpha: 0.06) : AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isConnected
                ? app.color.withValues(alpha: 0.3)
                : AppColors.border,),
      ),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: app.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),),
          child: Icon(app.icon, color: app.color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(app.name,
              style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,),),
          Text(app.domain,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 11,),),
          if (isConnected && app.connectedAt != null)
            Text('Connected ${_timeAgo(app.connectedAt!)}',
                style: const TextStyle(color: AppColors.grey, fontSize: 10),),
          Wrap(
              spacing: 4,
              children: app.permissions
                  .map((p) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1,),
                        decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(4),),
                        child: Text(p,
                            style: const TextStyle(
                                color: AppColors.grey, fontSize: 9,),),
                      ),)
                  .toList(),),
        ],),),
        GestureDetector(
          onTap: onAction,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              gradient: isConnected ? null : AppColors.primaryGradient,
              color:
                  isConnected ? AppColors.error.withValues(alpha: 0.12) : null,
              borderRadius: BorderRadius.circular(12),
              border: isConnected
                  ? Border.all(color: AppColors.error.withValues(alpha: 0.3))
                  : null,
            ),
            child: Text(isConnected ? 'Revoke' : 'Connect',
                style: TextStyle(
                    color: isConnected ? AppColors.error : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,),),
          ),
        ),
      ],),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    return 'just now';
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,),);
}

class _ConnectedApp {
  final String id, name, domain;
  final IconData icon;
  final Color color;
  final bool isConnected;
  final DateTime? connectedAt;
  final List<String> permissions;
  const _ConnectedApp(this.id, this.name, this.domain, this.icon, this.color,
      this.isConnected, this.connectedAt, this.permissions,);
}

