import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- About Screen -------------------------------------------------------------
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _version = '3.0.0';
  static const _buildNumber = '1';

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
        title: const Text(
          'About SashLive',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
        children: [
          // App logo & version
          Center(
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'SL',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ShaderMask(
                  shaderCallback: (b) =>
                      AppColors.primaryGradient.createShader(b),
                  child: const Text(
                    'SashLive',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Version $_version (Build $_buildNumber)',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Live Streaming & Social Platform',
                  style: TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Stats
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const _AppStat('10M+', 'Users'),
                _Divider(),
                const _AppStat('50+', 'Countries'),
                _Divider(),
                const _AppStat('4.8\u2605', 'Rating'),
                _Divider(),
                const _AppStat('2021', 'Founded'),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Links
          _Section('Legal', [
            _LinkTile(Icons.description_outlined, 'Terms of Service', () {}),
            _LinkTile(
              Icons.privacy_tip_outlined,
              'Privacy Policy',
              () => Get.toNamed(AppRoutes.dataPrivacy),
            ),
            _LinkTile(Icons.gavel_rounded, 'Cookie Policy', () {}),
            _LinkTile(Icons.copyright_rounded, 'Licenses', () {}),
          ]),
          const SizedBox(height: 12),
          _Section('Support', [
            _LinkTile(
              Icons.help_outline_rounded,
              'Help Center',
              () => Get.toNamed(AppRoutes.helpSupport),
            ),
            _LinkTile(
              Icons.bug_report_outlined,
              'Report a Bug',
              () => Get.toNamed(AppRoutes.helpSupport),
            ),
            _LinkTile(Icons.star_outline_rounded, 'Rate the App', () {
              Get.snackbar(
                '\u2B50 Thank You!',
                'Opening app store to rate SashLive...',
                backgroundColor: AppColors.coinGold,
                colorText: Colors.black,
              );
            }),
            _LinkTile(Icons.share_rounded, 'Share SashLive', () {
              Get.snackbar(
                'Sharing...',
                'Opening share sheet...',
                backgroundColor: AppColors.info,
                colorText: Colors.white,
              );
            }),
          ]),
          const SizedBox(height: 12),
          _Section('Social', [
            _LinkTile(Icons.language_rounded, 'Website', () {}),
            _LinkTile(Icons.camera_alt_rounded, 'Instagram', () {}),
            _LinkTile(Icons.play_circle_rounded, 'YouTube', () {}),
            _LinkTile(Icons.chat_rounded, 'Discord Community', () {}),
          ]),
          const SizedBox(height: 20),

          // Copy version on long press
          GestureDetector(
            onLongPress: () {
              Clipboard.setData(
                const ClipboardData(text: 'SashLive v$_version'),
              );
              Get.snackbar(
                'Copied',
                'Version info copied',
                backgroundColor: AppColors.surface,
                colorText: Colors.white,
                duration: const Duration(seconds: 1),
              );
            },
            child: const Center(
              child: Text(
                'SashLive v$_version \u00B7 Made with \u2764\uFE0F',
                style: TextStyle(color: AppColors.grey, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              '\u00A9 2025 SashLive Inc. All rights reserved.',
              style: TextStyle(color: AppColors.grey, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppStat extends StatelessWidget {
  final String value, label;
  const _AppStat(this.value, this.label);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              fontFamily: 'Poppins',
            ),
          ),
          Text(
            label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 10),
          ),
        ],
      );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 30, color: Colors.white12);
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section(this.title, this.children);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: children
                  .asMap()
                  .entries
                  .map(
                    (e) => Column(
                      children: [
                        e.value,
                        if (e.key < children.length - 1)
                          const Divider(
                            color: AppColors.border,
                            height: 1,
                            indent: 14,
                            endIndent: 14,
                          ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      );
}

class _LinkTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _LinkTile(this.icon, this.title, this.onTap);

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: AppColors.grey, size: 20),
        title: Text(
          title,
          style: const TextStyle(color: AppColors.white, fontSize: 14),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.grey,
          size: 16,
        ),
        onTap: onTap,
      );
}
