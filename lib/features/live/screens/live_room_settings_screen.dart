import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/features/live/controllers/live_controller.dart';

// --- Live Room Settings Screen ------------------------------------------------
class LiveRoomSettingsScreen extends StatefulWidget {
  const LiveRoomSettingsScreen({super.key});
  @override
  State<LiveRoomSettingsScreen> createState() => _LiveRoomSettingsScreenState();
}

class _LiveRoomSettingsScreenState extends State<LiveRoomSettingsScreen> {
  // Room settings
  bool _allowComments = true;
  bool _allowGifts = true;
  bool _allowSharing = true;
  bool _allowScreenshots = false;
  bool _followersOnly = false;
  bool _subscribersOnly = false;
  bool _slowMode = false;
  int _slowModeDelay = 5;
  bool _wordFilter = true;
  bool _autoMod = true;
  String _roomTheme = 'default';
  bool _showViewerCount = true;
  bool _showGiftEffects = true;
  bool _showEntryAnimations = true;
  bool _pkEnabled = true;
  bool _coHostEnabled = true;
  int _maxViewers = 0; // 0 = unlimited

  static const _themes = [
    {'id': 'default', 'label': 'Default', 'emoji': '?'},
    {'id': 'galaxy', 'label': 'Galaxy', 'emoji': '??'},
    {'id': 'sunset', 'label': 'Sunset', 'emoji': '??'},
    {'id': 'ocean', 'label': 'Ocean', 'emoji': '??'},
    {'id': 'forest', 'label': 'Forest', 'emoji': '??'},
    {'id': 'neon', 'label': 'Neon', 'emoji': '??'},
  ];

  static const _maxViewerOptions = [0, 100, 500, 1000, 5000, 10000];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          tooltip: 'Back',
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          '⚙️ Room Settings',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Interactions
          const _SectionLabel('Viewer Interactions'),
          const SizedBox(height: 8),
          _SettingCard(
            children: [
              _Toggle(
                Icons.chat_bubble_rounded,
                'Allow Comments',
                'Viewers can comment in chat',
                _allowComments,
                (v) => setState(() => _allowComments = v),
              ),
              _Toggle(
                Icons.card_giftcard_rounded,
                'Allow Gifts',
                'Viewers can send gifts',
                _allowGifts,
                (v) => setState(() => _allowGifts = v),
              ),
              _Toggle(
                Icons.share_rounded,
                'Allow Sharing',
                'Viewers can share your stream',
                _allowSharing,
                (v) => setState(() => _allowSharing = v),
              ),
              _Toggle(
                Icons.screenshot_monitor_rounded,
                'Allow Screenshots',
                'Viewers can take screenshots',
                _allowScreenshots,
                (v) => setState(() => _allowScreenshots = v),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Access control
          const _SectionLabel('Access Control'),
          const SizedBox(height: 8),
          _SettingCard(
            children: [
              _Toggle(
                Icons.people_rounded,
                'Followers Only',
                'Only your followers can join',
                _followersOnly,
                (v) => setState(() => _followersOnly = v),
              ),
              _Toggle(
                Icons.subscriptions_rounded,
                'Subscribers Only',
                'Only subscribers can join',
                _subscribersOnly,
                (v) => setState(() => _subscribersOnly = v),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Max Viewers',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Limit the number of concurrent viewers (0 = unlimited)',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 11),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _maxViewerOptions.map((n) {
                    final sel = _maxViewers == n;
                    return GestureDetector(
                      onTap: () => setState(() => _maxViewers = n),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: sel ? AppColors.primaryGradient : null,
                          color: sel ? null : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: sel ? Colors.transparent : AppColors.border,
                          ),
                        ),
                        child: Text(
                          n == 0 ? 'Unlimited' : _fmt(n),
                          style: TextStyle(
                            color: sel ? Colors.white : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Moderation
          const _SectionLabel('Moderation'),
          const SizedBox(height: 8),
          _SettingCard(
            children: [
              _Toggle(
                Icons.slow_motion_video_rounded,
                'Slow Mode',
                'Limit how often viewers can comment',
                _slowMode,
                (v) => setState(() => _slowMode = v),
              ),
              if (_slowMode)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Delay between messages:',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '${_slowModeDelay}s',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: AppColors.primary,
                          inactiveTrackColor: AppColors.border,
                          thumbColor: AppColors.primary,
                          trackHeight: 3,
                        ),
                        child: Slider(
                          value: _slowModeDelay.toDouble(),
                          min: 3,
                          max: 60,
                          divisions: 19,
                          onChanged: (v) =>
                              setState(() => _slowModeDelay = v.toInt()),
                        ),
                      ),
                    ],
                  ),
                ),
              _Toggle(
                Icons.filter_alt_rounded,
                'Word Filter',
                'Auto-filter inappropriate words',
                _wordFilter,
                (v) => setState(() => _wordFilter = v),
              ),
              _Toggle(
                Icons.smart_toy_rounded,
                'Auto Moderation',
                'AI-powered content moderation',
                _autoMod,
                (v) => setState(() => _autoMod = v),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Display
          const _SectionLabel('Display Settings'),
          const SizedBox(height: 8),
          _SettingCard(
            children: [
              _Toggle(
                Icons.visibility_rounded,
                'Show Viewer Count',
                'Display live viewer count',
                _showViewerCount,
                (v) => setState(() => _showViewerCount = v),
              ),
              _Toggle(
                Icons.auto_awesome_rounded,
                'Gift Effects',
                'Show gift animations on screen',
                _showGiftEffects,
                (v) => setState(() => _showGiftEffects = v),
              ),
              _Toggle(
                Icons.animation_rounded,
                'Entry Animations',
                'Show viewer entry animations',
                _showEntryAnimations,
                (v) => setState(() => _showEntryAnimations = v),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Room theme
          const _SectionLabel('Room Theme'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _themes.map((t) {
                final sel = _roomTheme == t['id'];
                return GestureDetector(
                  onTap: () => setState(() => _roomTheme = t['id']!),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: sel ? AppColors.primary : AppColors.border,
                        width: sel ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          t['emoji']!,
                          style: const TextStyle(fontSize: 24),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t['label']!,
                          style: TextStyle(
                            color: sel ? AppColors.primary : AppColors.grey,
                            fontSize: 9,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // Features
          const _SectionLabel('Stream Features'),
          const SizedBox(height: 8),
          _SettingCard(
            children: [
              _Toggle(
                Icons.sports_kabaddi_rounded,
                'PK Battles',
                'Allow PK battle challenges',
                _pkEnabled,
                (v) => setState(() => _pkEnabled = v),
              ),
              _Toggle(
                Icons.people_alt_rounded,
                'Co-Host',
                'Allow co-host invitations',
                _coHostEnabled,
                (v) => setState(() => _coHostEnabled = v),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _save() {
    HapticFeedback.mediumImpact();

    // Apply settings to the live controller if a stream is active
    if (Get.isRegistered<LiveController>()) {
      final ctrl = Get.find<LiveController>();
      if (ctrl.isLive.value && ctrl.isHost.value) {
        ctrl.updateRoomSettings(
          allowComments: _allowComments,
          allowGifts: _allowGifts,
          allowSharing: _allowSharing,
          followersOnly: _followersOnly,
          slowMode: _slowMode,
          slowModeDelay: _slowModeDelay,
          wordFilter: _wordFilter,
          autoMod: _autoMod,
          showViewerCount: _showViewerCount,
          showGiftEffects: _showGiftEffects,
          showEntryAnimations: _showEntryAnimations,
          pkEnabled: _pkEnabled,
          coHostEnabled: _coHostEnabled,
          maxViewers: _maxViewers,
          roomTheme: _roomTheme,
        );
      }
    }

    Get.back();
    Get.snackbar(
      '✅ Settings Saved',
      'Room settings have been updated',
      backgroundColor: AppColors.success.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K';
    return n.toString();
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,
        ),
      );
}

class _SettingCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingCard({required this.children});
  @override
  Widget build(BuildContext context) => Container(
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
      );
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
            Icon(icon, color: AppColors.grey, size: 18),
            const SizedBox(width: 10),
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
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppColors.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      );
}
