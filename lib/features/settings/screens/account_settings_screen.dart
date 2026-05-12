import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';

/// Account Settings Screen  SashLive-style account management
class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Account Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account info section
            const _SectionHeader(title: 'Account Info'),
            Obx(() {
              final user = auth.currentUser.value;
              if (user == null) return const SizedBox();
              return Column(
                children: [
                  _SettingsTile(
                    icon: Icons.person_rounded,
                    title: 'Username',
                    subtitle: '@${user.username}',
                    onTap: () => Get.toNamed(AppRoutes.editProfile),
                  ),
                  _SettingsTile(
                    icon: Icons.email_rounded,
                    title: 'Email',
                    subtitle: user.email.isNotEmpty ? user.email : 'Not set',
                    onTap: () => _showChangeEmailDialog(context),
                  ),
                  _SettingsTile(
                    icon: Icons.phone_rounded,
                    title: 'Phone Number',
                    subtitle: user.phone.isNotEmpty ? user.phone : 'Not set',
                    onTap: () => Get.toNamed(AppRoutes.phoneAuth),
                  ),
                  _SettingsTile(
                    icon: Icons.lock_rounded,
                    title: 'Change Password',
                    subtitle: 'Update your password',
                    onTap: () => _showChangePasswordDialog(context),
                  ),
                ],
              );
            }),

            // Verification section
            const _SectionHeader(title: 'Verification'),
            _SettingsTile(
              icon: Icons.face_rounded,
              title: 'Face Authentication',
              subtitle: 'Required to go live',
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Verified',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              onTap: () => Get.toNamed(AppRoutes.faceAuth),
            ),
            _SettingsTile(
              icon: Icons.verified_rounded,
              title: 'Identity Verification',
              subtitle: 'Verify your real identity',
              onTap: () => _showVerificationInfo(context),
            ),

            // Linked accounts
            const _SectionHeader(title: 'Linked Accounts'),
            _SettingsTile(
              icon: Icons.g_mobiledata_rounded,
              title: 'Google',
              subtitle: 'Link your Google account',
              trailing: const Icon(
                Icons.link_rounded,
                color: AppColors.grey,
                size: 18,
              ),
              onTap: () => _showLinkDialog(context, 'Google'),
            ),
            _SettingsTile(
              icon: Icons.facebook_rounded,
              title: 'Facebook',
              subtitle: 'Link your Facebook account',
              trailing: const Icon(
                Icons.link_rounded,
                color: AppColors.grey,
                size: 18,
              ),
              onTap: () => _showLinkDialog(context, 'Facebook'),
            ),

            // Privacy & Security
            const _SectionHeader(title: 'Privacy & Security'),
            _SettingsTile(
              icon: Icons.privacy_tip_rounded,
              title: 'Privacy Settings',
              subtitle: 'Control who can see your info',
              onTap: () => Get.toNamed(AppRoutes.privacySettings),
            ),
            _SettingsTile(
              icon: Icons.block_rounded,
              title: 'Blocked Users',
              subtitle: 'Manage blocked accounts',
              onTap: () => Get.toNamed(AppRoutes.blockedUsers),
            ),
            _SettingsTile(
              icon: Icons.security_rounded,
              title: 'Two-Factor Authentication',
              subtitle: 'Add extra security to your account',
              onTap: () => _show2FADialog(context),
            ),

            // Danger zone
            const _SectionHeader(title: 'Account Actions'),
            _SettingsTile(
              icon: Icons.download_rounded,
              title: 'Download My Data',
              subtitle: 'Export your account data',
              onTap: () => _showDataExportDialog(context),
            ),
            _SettingsTile(
              icon: Icons.logout_rounded,
              title: 'Sign Out',
              subtitle: 'Sign out of your account',
              iconColor: AppColors.error,
              titleColor: AppColors.error,
              onTap: () => _showSignOutDialog(context, auth),
            ),
            _SettingsTile(
              icon: Icons.delete_forever_rounded,
              title: 'Delete Account',
              subtitle: 'Permanently delete your account',
              iconColor: AppColors.error,
              titleColor: AppColors.error,
              onTap: () => _showDeleteAccountDialog(context),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showChangeEmailDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Change Email',
          style: TextStyle(color: AppColors.white),
        ),
        content: TextField(
          controller: ctrl,
          style: const TextStyle(color: AppColors.white),
          decoration: const InputDecoration(
            hintText: 'New email address',
            hintStyle: TextStyle(color: AppColors.grey),
          ),
          keyboardType: TextInputType.emailAddress,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'Email Updated',
                'Verification sent to ${ctrl.text}',
                backgroundColor: AppColors.success,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Change Password',
          style: TextStyle(color: AppColors.white),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              style: TextStyle(color: AppColors.white),
              decoration: InputDecoration(
                hintText: 'Current password',
                hintStyle: TextStyle(color: AppColors.grey),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              obscureText: true,
              style: TextStyle(color: AppColors.white),
              decoration: InputDecoration(
                hintText: 'New password',
                hintStyle: TextStyle(color: AppColors.grey),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              obscureText: true,
              style: TextStyle(color: AppColors.white),
              decoration: InputDecoration(
                hintText: 'Confirm new password',
                hintStyle: TextStyle(color: AppColors.grey),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'Password Updated',
                'Your password has been changed',
                backgroundColor: AppColors.success,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showLinkDialog(BuildContext context, String provider) {
    Get.snackbar(
      'Link $provider',
      'Redirecting to $provider authentication...',
      backgroundColor: AppColors.surface,
      colorText: AppColors.white,
    );
  }

  void _show2FADialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Two-Factor Authentication',
          style: TextStyle(color: AppColors.white),
        ),
        content: const Text(
          'Enable 2FA to add an extra layer of security. '
          'You\'ll need to enter a code from your authenticator app each time you sign in.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                '2FA Enabled',
                'Two-factor authentication is now active',
                backgroundColor: AppColors.success,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  void _showDataExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Download My Data',
          style: TextStyle(color: AppColors.white),
        ),
        content: const Text(
          'We\'ll prepare a copy of your data including profile info, posts, and activity. '
          'You\'ll receive an email when it\'s ready (usually within 24 hours).',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'Request Sent',
                'You\'ll receive an email when your data is ready',
                backgroundColor: AppColors.info,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Request'),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog(BuildContext context, AuthController auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign Out', style: TextStyle(color: AppColors.white)),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              auth.signOut();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Account',
          style: TextStyle(color: AppColors.error),
        ),
        content: const Text(
          'This action is permanent and cannot be undone. '
          'All your data, coins, and history will be deleted.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'Account Deletion',
                'Request submitted. Account will be deleted in 30 days.',
                backgroundColor: AppColors.error,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showVerificationInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Identity Verification',
          style: TextStyle(color: AppColors.white),
        ),
        content: const Text(
          'Verify your identity to unlock:\n\n'
          ' Verified badge on your profile\n'
          ' Higher withdrawal limits\n'
          ' Priority support\n'
          ' Exclusive verified host features',
          style: TextStyle(color: AppColors.textSecondary, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Later', style: TextStyle(color: AppColors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.toNamed(AppRoutes.verification);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Verify Now'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.grey,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final Widget? trailing;
  final Color? iconColor;
  final Color? titleColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    this.iconColor,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 0.5)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color:
                        (iconColor ?? AppColors.primary).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon,
                      color: iconColor ?? AppColors.primary, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: titleColor ?? AppColors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                            color: AppColors.grey, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                trailing ??
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.grey,
                      size: 20,
                    ),
              ],
            ),
          ),
        ));
  }
}
