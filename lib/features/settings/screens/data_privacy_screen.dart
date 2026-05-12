import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/services/gdpr_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Data & Privacy Screen ----------------------------------------------------
class DataPrivacyScreen extends StatefulWidget {
  const DataPrivacyScreen({super.key});
  @override
  State<DataPrivacyScreen> createState() => _DataPrivacyScreenState();
}

class _DataPrivacyScreenState extends State<DataPrivacyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Privacy toggles
  bool _locationVisible = true;
  bool _onlineVisible = true;
  bool _searchable = true;
  bool _allowMessages = true;
  bool _allowGifts = true;
  bool _showActivity = true;
  bool _analyticsEnabled = true;
  bool _personalisedAds = false;
  bool _crashReports = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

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
          'Data & Privacy',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(text: 'Privacy'),
            Tab(text: 'Data'),
            Tab(text: 'Permissions'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _PrivacyTab(
            locationVisible: _locationVisible,
            onlineVisible: _onlineVisible,
            searchable: _searchable,
            allowMessages: _allowMessages,
            allowGifts: _allowGifts,
            showActivity: _showActivity,
            onLocationChange: (v) => setState(() => _locationVisible = v),
            onOnlineChange: (v) => setState(() => _onlineVisible = v),
            onSearchableChange: (v) => setState(() => _searchable = v),
            onMessagesChange: (v) => setState(() => _allowMessages = v),
            onGiftsChange: (v) => setState(() => _allowGifts = v),
            onActivityChange: (v) => setState(() => _showActivity = v),
          ),
          _DataTab(
            analyticsEnabled: _analyticsEnabled,
            personalisedAds: _personalisedAds,
            crashReports: _crashReports,
            onAnalyticsChange: (v) => setState(() => _analyticsEnabled = v),
            onAdsChange: (v) => setState(() => _personalisedAds = v),
            onCrashChange: (v) => setState(() => _crashReports = v),
          ),
          const _PermissionsTab(),
        ],
      ),
    );
  }
}

class _PrivacyTab extends StatelessWidget {
  final bool locationVisible,
      onlineVisible,
      searchable,
      allowMessages,
      allowGifts,
      showActivity;
  final Function(bool) onLocationChange,
      onOnlineChange,
      onSearchableChange,
      onMessagesChange,
      onGiftsChange,
      onActivityChange;

  const _PrivacyTab({
    required this.locationVisible,
    required this.onlineVisible,
    required this.searchable,
    required this.allowMessages,
    required this.allowGifts,
    required this.showActivity,
    required this.onLocationChange,
    required this.onOnlineChange,
    required this.onSearchableChange,
    required this.onMessagesChange,
    required this.onGiftsChange,
    required this.onActivityChange,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        _Section('Profile Visibility', [
          _Toggle(
            Icons.location_on_rounded,
            'Show Location',
            'Display your city on profile',
            locationVisible,
            onLocationChange,
          ),
          _Toggle(
            Icons.circle_rounded,
            'Show Online Status',
            'Let others see when you\'re online',
            onlineVisible,
            onOnlineChange,
          ),
          _Toggle(
            Icons.search_rounded,
            'Appear in Search',
            'Allow others to find you by username',
            searchable,
            onSearchableChange,
          ),
          _Toggle(
            Icons.history_rounded,
            'Show Activity Status',
            'Display your recent activity',
            showActivity,
            onActivityChange,
          ),
        ]),
        const SizedBox(height: 14),
        _Section('Interactions', [
          _Toggle(
            Icons.chat_bubble_rounded,
            'Allow Messages',
            'Receive messages from anyone',
            allowMessages,
            onMessagesChange,
          ),
          _Toggle(
            Icons.card_giftcard_rounded,
            'Allow Gifts',
            'Receive gifts from anyone',
            allowGifts,
            onGiftsChange,
          ),
        ]),
        const SizedBox(height: 14),
        _Section('Blocked Users', [
          _ActionTile(
            Icons.block_rounded,
            'Manage Blocked Users',
            'View and manage your blocked list',
            () => Get.toNamed(AppRoutes.blockedUsers),
          ),
        ]),
      ],
    );
  }
}

class _DataTab extends StatelessWidget {
  final bool analyticsEnabled, personalisedAds, crashReports;
  final Function(bool) onAnalyticsChange, onAdsChange, onCrashChange;

  const _DataTab({
    required this.analyticsEnabled,
    required this.personalisedAds,
    required this.crashReports,
    required this.onAnalyticsChange,
    required this.onAdsChange,
    required this.onCrashChange,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        _Section('Data Collection', [
          _Toggle(
            Icons.analytics_rounded,
            'Usage Analytics',
            'Help improve the app with anonymous data',
            analyticsEnabled,
            onAnalyticsChange,
          ),
          _Toggle(
            Icons.ads_click_rounded,
            'Personalised Ads',
            'Show ads based on your interests',
            personalisedAds,
            onAdsChange,
          ),
          _Toggle(
            Icons.bug_report_rounded,
            'Crash Reports',
            'Automatically send crash reports',
            crashReports,
            onCrashChange,
          ),
        ]),
        const SizedBox(height: 14),
        _Section('Your Data', [
          _ActionTile(Icons.download_rounded, 'Download My Data',
              'Get a copy of all your data', () async {
            final gdpr = Get.find<GdprService>();
            Get.snackbar(
              '? Exporting...',
              'Preparing your data export',
              backgroundColor: AppColors.info,
              colorText: Colors.white,
            );
            final data = await gdpr.exportUserData();
            if (data != null) {
              Get.snackbar(
                '? Export Ready',
                'Your data export has been prepared (${data.keys.length} categories)',
                backgroundColor: AppColors.success,
                colorText: Colors.white,
              );
            }
          }),
          _ActionTile(
            Icons.delete_forever_rounded,
            'Delete All Data',
            'Permanently delete your account and data',
            () {
              Get.dialog(
                AlertDialog(
                  backgroundColor: AppColors.surface,
                  title: const Text(
                    'Delete All Data',
                    style: TextStyle(color: AppColors.error),
                  ),
                  content: const Text(
                    'This will permanently delete your account and all associated data. This cannot be undone.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        Get.back();
                        final gdpr = Get.find<GdprService>();
                        final success = await gdpr.deleteAccount();
                        if (success) {
                          Get.offAllNamed('/splash');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                      ),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
            },
            isDestructive: true,
          ),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '?? Privacy Policy',
                style: TextStyle(
                  color: AppColors.info,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'We take your privacy seriously. Read our full privacy policy to understand how we collect, use, and protect your data.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'View Privacy Policy ?',
                style: TextStyle(
                  color: AppColors.info,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PermissionsTab extends StatelessWidget {
  const _PermissionsTab();

  @override
  Widget build(BuildContext context) {
    final permissions = [
      const _Permission(
        'Camera',
        Icons.camera_alt_rounded,
        'Required for live streaming and video calls',
        true,
        AppColors.primary,
      ),
      const _Permission(
        'Microphone',
        Icons.mic_rounded,
        'Required for audio in streams and voice chat',
        true,
        AppColors.secondary,
      ),
      const _Permission(
        'Location',
        Icons.location_on_rounded,
        'Used for nearby users feature',
        false,
        AppColors.info,
      ),
      const _Permission(
        'Notifications',
        Icons.notifications_rounded,
        'For stream alerts and messages',
        true,
        AppColors.warning,
      ),
      const _Permission(
        'Storage',
        Icons.storage_rounded,
        'For saving photos and videos',
        true,
        AppColors.success,
      ),
      const _Permission(
        'Contacts',
        Icons.contacts_rounded,
        'To find friends on SashLive',
        false,
        AppColors.grey,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_rounded, color: AppColors.warning, size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Manage app permissions in your device settings. Some features require specific permissions to work.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...permissions.map(
          (p) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color:
                  p.granted ? p.color.withValues(alpha: 0.06) : AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: p.granted
                    ? p.color.withValues(alpha: 0.3)
                    : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: p.granted
                        ? p.color.withValues(alpha: 0.15)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    p.icon,
                    color: p.granted ? p.color : AppColors.grey,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        p.desc,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.granted
                        ? p.color.withValues(alpha: 0.12)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: p.granted
                          ? p.color.withValues(alpha: 0.3)
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    p.granted ? 'Allowed' : 'Denied',
                    style: TextStyle(
                      color: p.granted ? p.color : AppColors.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Permission {
  final String name, desc;
  final IconData icon;
  final bool granted;
  final Color color;
  const _Permission(this.name, this.icon, this.desc, this.granted, this.color);
}

// --- Shared Widgets -----------------------------------------------------------
class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section(this.title, this.children);

  @override
  Widget build(BuildContext context) {
    return Column(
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
            children: children.asMap().entries.map((e) {
              return Column(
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
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final Function(bool) onChanged;
  const _Toggle(
    this.icon,
    this.title,
    this.subtitle,
    this.value,
    this.onChanged,
  );

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: AppColors.grey, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppColors.primary,
            ),
          ],
        ),
      );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool isDestructive;
  const _ActionTile(
    this.icon,
    this.title,
    this.subtitle,
    this.onTap, {
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                color: isDestructive ? AppColors.error : AppColors.grey,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color:
                            isDestructive ? AppColors.error : AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isDestructive ? AppColors.error : AppColors.grey,
                size: 18,
              ),
            ],
          ),
        ),
      );
}
