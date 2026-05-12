import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/services/app_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user =
        Get.find<AuthController>().currentUser.value ?? MockData.currentUser;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // Profile header
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Get.toNamed(AppRoutes.editProfile),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundImage: user.avatar.isNotEmpty
                            ? NetworkImage(user.avatar)
                            : null,
                        backgroundColor: AppColors.primary,
                        child: user.avatar.isEmpty
                            ? const Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                                size: 28,
                              )
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.displayName,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '@${user.username}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.goldGradient,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Lv.${user.level}',
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (user.vipLevel > 0) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.primaryGradient,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'VIP ${user.vipLevel}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.grey,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          _Section(
            title: 'Account',
            items: [
              _SettingItem(
                icon: Icons.person_outline_rounded,
                title: 'Edit Profile',
                onTap: () => Get.toNamed(AppRoutes.editProfile),
              ),
              _SettingItem(
                icon: Icons.manage_accounts_rounded,
                title: 'Account Settings',
                onTap: () => Get.toNamed(AppRoutes.accountSettings),
              ),
              _SettingItem(
                icon: Icons.lock_outline_rounded,
                title: 'Privacy Settings',
                onTap: () => Get.toNamed(AppRoutes.privacySettings),
              ),
              _SettingItem(
                icon: Icons.notifications_rounded,
                title: 'Notification Settings',
                onTap: () => Get.toNamed(AppRoutes.notificationSettings),
              ),
              _SettingItem(
                icon: Icons.security_rounded,
                title: 'Account Security',
                onTap: () => Get.toNamed(AppRoutes.accountSettings),
              ),
              _SettingItem(
                icon: Icons.verified_user_rounded,
                title: 'Two-Factor Auth',
                onTap: () => Get.toNamed(AppRoutes.twoFactorAuth),
              ),
              _SettingItem(
                icon: Icons.devices_rounded,
                title: 'Login Activity',
                onTap: () => Get.toNamed(AppRoutes.loginActivity),
              ),
            ],
          ),

          _Section(
            title: 'Live Streaming',
            items: [
              _SettingItem(
                icon: Icons.videocam_rounded,
                title: 'Stream Quality',
                trailing: const Text(
                  'HD',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                onTap: () => Get.toNamed(AppRoutes.liveQuality),
              ),
              _SettingItem(
                icon: Icons.face_retouching_natural,
                title: 'Beauty Defaults',
                onTap: () => Get.toNamed(AppRoutes.goLive),
              ),
              _SettingItem(
                icon: Icons.mic_rounded,
                title: 'Audio Settings',
                onTap: () => Get.toNamed(AppRoutes.liveQuality),
              ),
              _SettingItem(
                icon: Icons.block_rounded,
                title: 'Blocked Users',
                onTap: () => Get.toNamed(AppRoutes.blockedUsers),
              ),
            ],
          ),

          _Section(
            title: 'Appearance',
            items: [
              _SettingItem(
                icon: Icons.palette_rounded,
                title: 'Theme & Display',
                onTap: () => Get.toNamed(AppRoutes.themeSettings),
              ),
              _SettingItem(
                icon: Icons.language_rounded,
                title: 'Language',
                trailing: const Text(
                  'English',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                onTap: () => Get.toNamed(AppRoutes.languageSettings),
              ),
            ],
          ),

          _Section(
            title: 'Monetization',
            items: [
              _SettingItem(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Wallet',
                onTap: () => Get.toNamed(AppRoutes.wallet),
              ),
              _SettingItem(
                icon: Icons.trending_up_rounded,
                title: 'Host Earnings',
                onTap: () => Get.toNamed(AppRoutes.hostEarnings),
              ),
              _SettingItem(
                icon: Icons.business_center_outlined,
                title: 'Agency',
                onTap: () => Get.toNamed(AppRoutes.agency),
              ),
              _SettingItem(
                icon: Icons.people_outline_rounded,
                title: 'Invite & Earn',
                onTap: () => Get.toNamed(AppRoutes.referralDashboard),
              ),
              _SettingItem(
                icon: Icons.workspace_premium,
                title: 'VIP Membership',
                onTap: () => Get.toNamed(AppRoutes.vipComparison),
              ),
              _SettingItem(
                icon: Icons.account_balance_rounded,
                title: 'Bank Accounts',
                onTap: () => Get.toNamed(AppRoutes.bankAccounts),
              ),
            ],
          ),

          _Section(
            title: 'Content',
            items: [
              _SettingItem(
                icon: Icons.download_rounded,
                title: 'Data Saver',
                trailing: const _Toggle(value: false),
                onTap: () {
                  Get.snackbar('Data Saver', 'Data saver mode activated.',
                      backgroundColor: AppColors.surface,
                      colorText: Colors.white);
                },
              ),
              _SettingItem(
                icon: Icons.filter_alt_rounded,
                title: 'Content Filter',
                onTap: () => Get.toNamed(AppRoutes.contentFilter),
              ),
              _SettingItem(
                icon: Icons.auto_delete_rounded,
                title: 'Clear Cache',
                onTap: () => _clearCache(),
              ),
              _SettingItem(
                icon: Icons.storage_rounded,
                title: 'Storage',
                trailing: const Text(
                  '245 MB',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                onTap: () {
                  Get.snackbar('Storage', 'Analyzing storage usage...',
                      backgroundColor: AppColors.surface,
                      colorText: Colors.white);
                },
              ),
            ],
          ),

          _Section(
            title: 'Support',
            items: [
              _SettingItem(
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
                onTap: () => Get.toNamed(AppRoutes.helpSupport),
              ),
              _SettingItem(
                icon: Icons.bug_report_outlined,
                title: 'Report a Bug',
                onTap: () => Get.toNamed(AppRoutes.helpSupport),
              ),
              _SettingItem(
                icon: Icons.feedback_outlined,
                title: 'Feedback Center',
                onTap: () => Get.toNamed(AppRoutes.feedbackCenter),
              ),
              _SettingItem(
                icon: Icons.link_rounded,
                title: 'Connected Apps',
                onTap: () => Get.toNamed(AppRoutes.connectedApps),
              ),
              _SettingItem(
                icon: Icons.star_outline_rounded,
                title: 'Rate the App',
                onTap: () => Get.snackbar(
                  '⭐ Thank You!',
                  'Opening app store...',
                  backgroundColor: AppColors.coinGold,
                  colorText: Colors.black,
                ),
              ),
              _SettingItem(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                onTap: () => Get.toNamed(AppRoutes.dataPrivacy),
              ),
              _SettingItem(
                icon: Icons.description_outlined,
                title: 'Terms of Service',
                onTap: () {
                  Get.snackbar('Terms', 'Opening Terms of Service...',
                      backgroundColor: AppColors.surface,
                      colorText: Colors.white);
                },
              ),
              _SettingItem(
                icon: Icons.info_outline_rounded,
                title: 'About SashLive',
                trailing: Obx(() {
                  final v = Get.isRegistered<AppService>()
                      ? Get.find<AppService>().appVersion.value
                      : '3.0.0';
                  return Text(
                    'v$v',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  );
                }),
                onTap: () => Get.toNamed(AppRoutes.aboutApp),
              ),
              _SettingItem(
                icon: Icons.gavel_rounded,
                title: 'Community Guidelines',
                onTap: () => Get.toNamed(AppRoutes.contentGuidelines),
              ),
            ],
          ),

          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () => _showLogoutDialog(),
              icon: const Icon(Icons.logout_rounded, color: AppColors.error),
              label: const Text(
                'Sign Out',
                style: TextStyle(color: AppColors.error),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () => _showDeleteAccountDialog(),
              icon: const Icon(
                Icons.delete_forever_rounded,
                color: AppColors.error,
              ),
              label: const Text(
                'Delete Account',
                style: TextStyle(color: AppColors.error),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.error.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Obx(() {
            final v = Get.isRegistered<AppService>()
                ? Get.find<AppService>().appVersion.value
                : '3.0.0';
            return Center(
              child: Text(
                'SashLive v$v  Made with \u2764\ufe0f',
                style: const TextStyle(color: AppColors.grey, fontSize: 12),
              ),
            );
          }),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _clearCache() {
    Get.snackbar(
      'Cache Cleared',
      'App cache has been cleared',
      backgroundColor: AppColors.success,
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Sign Out', style: TextStyle(color: AppColors.white)),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.find<AuthController>().signOut();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Delete Account',
          style: TextStyle(color: AppColors.error),
        ),
        content: const Text(
          'This action is permanent and cannot be undone. All your data will be deleted.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                  'Request Sent', 'Account deletion request submitted');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> items;
  const _Section({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Widget? trailing;

  const _SettingItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.grey, size: 22),
      title: Text(
        title,
        style: const TextStyle(color: AppColors.white, fontSize: 15),
      ),
      trailing: trailing ??
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: AppColors.grey,
            size: 14,
          ),
      onTap: onTap,
    );
  }
}

class _Toggle extends StatefulWidget {
  final bool value;
  const _Toggle({required this.value});
  @override
  State<_Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<_Toggle> {
  late bool _val;
  @override
  void initState() {
    super.initState();
    _val = widget.value;
  }

  @override
  Widget build(BuildContext context) => Switch(
        value: _val,
        onChanged: (v) => setState(() => _val = v),
        activeThumbColor: AppColors.primary,
      );
}
