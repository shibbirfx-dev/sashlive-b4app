import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Notification Settings Screen --------------------------------------------
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});
  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  // Push notifications
  bool _pushEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _badgeEnabled = true;

  // Live notifications
  bool _liveStarted = true;
  bool _liveGifts = true;
  bool _liveComments = false;
  bool _liveFollowers = true;
  bool _pkChallenges = true;
  bool _coHostRequests = true;

  // Social notifications
  bool _newFollowers = true;
  bool _postLikes = true;
  bool _postComments = true;
  bool _mentions = true;
  bool _storyViews = false;
  bool _friendActivity = false;

  // Message notifications
  bool _directMessages = true;
  bool _groupMessages = true;
  bool _systemMessages = true;
  bool _giftMessages = true;

  // Event notifications
  bool _eventReminders = true;
  bool _tournamentAlerts = true;
  bool _missionComplete = true;
  bool _dailyCheckin = true;
  bool _vipExpiry = true;
  bool _weeklyReport = false;

  // Quiet hours
  bool _quietHours = false;
  TimeOfDay _quietStart = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietEnd = const TimeOfDay(hour: 8, minute: 0);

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
        title: const Text('?? Notifications',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',),),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _pushEnabled = true;
                _soundEnabled = true;
                _vibrationEnabled = true;
                _liveStarted = true;
                _liveGifts = true;
                _newFollowers = true;
                _directMessages = true;
                _systemMessages = true;
                _giftMessages = true;
                _eventReminders = true;
                _missionComplete = true;
                _dailyCheckin = true;
              });
              Get.snackbar('? Reset', 'Notification settings reset to defaults',
                  backgroundColor: AppColors.success.withValues(alpha: 0.9),
                  colorText: Colors.white,
                  duration: const Duration(seconds: 2),);
            },
            child: const Text('Reset',
                style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,),),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Master toggle
          _MasterToggle(
            enabled: _pushEnabled,
            onChanged: (v) => setState(() => _pushEnabled = v),
          ),
          const SizedBox(height: 14),

          if (_pushEnabled) ...[
            // General
            _Section('General', [
              _Toggle(
                  Icons.volume_up_rounded,
                  'Sound',
                  'Play sound for notifications',
                  _soundEnabled,
                  (v) => setState(() => _soundEnabled = v),),
              _Toggle(
                  Icons.vibration_rounded,
                  'Vibration',
                  'Vibrate for notifications',
                  _vibrationEnabled,
                  (v) => setState(() => _vibrationEnabled = v),),
              _Toggle(
                  Icons.notifications_rounded,
                  'Badge Count',
                  'Show unread count on app icon',
                  _badgeEnabled,
                  (v) => setState(() => _badgeEnabled = v),),
            ]),
            const SizedBox(height: 12),

            // Live
            _Section('Live Streaming', [
              _Toggle(
                  Icons.live_tv_rounded,
                  'Stream Started',
                  'When someone you follow goes live',
                  _liveStarted,
                  (v) => setState(() => _liveStarted = v),),
              _Toggle(
                  Icons.card_giftcard_rounded,
                  'Gifts Received',
                  'When you receive a gift during stream',
                  _liveGifts,
                  (v) => setState(() => _liveGifts = v),),
              _Toggle(
                  Icons.chat_bubble_rounded,
                  'Live Comments',
                  'Comments during your stream',
                  _liveComments,
                  (v) => setState(() => _liveComments = v),),
              _Toggle(
                  Icons.person_add_rounded,
                  'New Followers',
                  'When someone follows during stream',
                  _liveFollowers,
                  (v) => setState(() => _liveFollowers = v),),
              _Toggle(
                  Icons.sports_kabaddi_rounded,
                  'PK Challenges',
                  'When you receive a PK challenge',
                  _pkChallenges,
                  (v) => setState(() => _pkChallenges = v),),
              _Toggle(
                  Icons.people_rounded,
                  'Co-Host Requests',
                  'When someone requests to co-host',
                  _coHostRequests,
                  (v) => setState(() => _coHostRequests = v),),
            ]),
            const SizedBox(height: 12),

            // Social
            _Section('Social', [
              _Toggle(
                  Icons.person_add_rounded,
                  'New Followers',
                  'When someone follows you',
                  _newFollowers,
                  (v) => setState(() => _newFollowers = v),),
              _Toggle(
                  Icons.favorite_rounded,
                  'Post Likes',
                  'When someone likes your post',
                  _postLikes,
                  (v) => setState(() => _postLikes = v),),
              _Toggle(
                  Icons.comment_rounded,
                  'Post Comments',
                  'When someone comments on your post',
                  _postComments,
                  (v) => setState(() => _postComments = v),),
              _Toggle(
                  Icons.alternate_email_rounded,
                  'Mentions',
                  'When someone mentions you',
                  _mentions,
                  (v) => setState(() => _mentions = v),),
              _Toggle(
                  Icons.visibility_rounded,
                  'Story Views',
                  'When someone views your story',
                  _storyViews,
                  (v) => setState(() => _storyViews = v),),
              _Toggle(
                  Icons.people_alt_rounded,
                  'Friend Activity',
                  'Activity from people you follow',
                  _friendActivity,
                  (v) => setState(() => _friendActivity = v),),
            ]),
            const SizedBox(height: 12),

            // Messages
            _Section('Messages', [
              _Toggle(
                  Icons.chat_rounded,
                  'Direct Messages',
                  'New direct messages',
                  _directMessages,
                  (v) => setState(() => _directMessages = v),),
              _Toggle(
                  Icons.group_rounded,
                  'Group Messages',
                  'Messages in group chats',
                  _groupMessages,
                  (v) => setState(() => _groupMessages = v),),
              _Toggle(
                  Icons.notifications_active_rounded,
                  'System Messages',
                  'App updates and announcements',
                  _systemMessages,
                  (v) => setState(() => _systemMessages = v),),
              _Toggle(
                  Icons.card_giftcard_rounded,
                  'Gift Messages',
                  'When you receive a gift message',
                  _giftMessages,
                  (v) => setState(() => _giftMessages = v),),
            ]),
            const SizedBox(height: 12),

            // Events & Rewards
            _Section('Events & Rewards', [
              _Toggle(
                  Icons.event_rounded,
                  'Event Reminders',
                  'Upcoming events you joined',
                  _eventReminders,
                  (v) => setState(() => _eventReminders = v),),
              _Toggle(
                  Icons.emoji_events_rounded,
                  'Tournament Alerts',
                  'Tournament updates and results',
                  _tournamentAlerts,
                  (v) => setState(() => _tournamentAlerts = v),),
              _Toggle(
                  Icons.task_alt_rounded,
                  'Mission Complete',
                  'When you complete a mission',
                  _missionComplete,
                  (v) => setState(() => _missionComplete = v),),
              _Toggle(
                  Icons.calendar_today_rounded,
                  'Daily Check-in',
                  'Daily check-in reminder',
                  _dailyCheckin,
                  (v) => setState(() => _dailyCheckin = v),),
              _Toggle(
                  Icons.workspace_premium_rounded,
                  'VIP Expiry',
                  'When your VIP is about to expire',
                  _vipExpiry,
                  (v) => setState(() => _vipExpiry = v),),
              _Toggle(
                  Icons.bar_chart_rounded,
                  'Weekly Report',
                  'Weekly streaming performance report',
                  _weeklyReport,
                  (v) => setState(() => _weeklyReport = v),),
            ]),
            const SizedBox(height: 12),

            // Quiet hours
            _Section('Quiet Hours', [
              _Toggle(
                  Icons.do_not_disturb_on_rounded,
                  'Enable Quiet Hours',
                  'Silence notifications during set hours',
                  _quietHours,
                  (v) => setState(() => _quietHours = v),),
              if (_quietHours) ...[
                _TimeTile('Start Time', _quietStart, () async {
                  final t = await showTimePicker(
                      context: context,
                      initialTime: _quietStart,
                      builder: (ctx, child) => Theme(
                          data: ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(
                                  primary: AppColors.primary,),),
                          child: child!,),);
                  if (t != null) setState(() => _quietStart = t);
                }),
                _TimeTile('End Time', _quietEnd, () async {
                  final t = await showTimePicker(
                      context: context,
                      initialTime: _quietEnd,
                      builder: (ctx, child) => Theme(
                          data: ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(
                                  primary: AppColors.primary,),),
                          child: child!,),);
                  if (t != null) setState(() => _quietEnd = t);
                }),
              ],
            ]),
          ],
        ],
      ),
    );
  }
}

class _MasterToggle extends StatelessWidget {
  final bool enabled;
  final Function(bool) onChanged;
  const _MasterToggle({required this.enabled, required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.primary.withValues(alpha: 0.08)
              : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: enabled
                  ? AppColors.primary.withValues(alpha: 0.3)
                  : AppColors.border,
              width: enabled ? 1.5 : 1,),
        ),
        child: Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: enabled ? AppColors.primaryGradient : null,
              color: enabled ? null : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.notifications_rounded,
                color: enabled ? Colors.white : AppColors.grey, size: 22,),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Push Notifications',
                    style: TextStyle(
                        color: enabled ? AppColors.primary : AppColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,),),
                Text(
                    enabled
                        ? 'Notifications are enabled'
                        : 'All notifications are disabled',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 11,),),
              ],),),
          Switch(
              value: enabled,
              onChanged: onChanged,
              activeThumbColor: AppColors.primary,),
        ],),
      );
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section(this.title, this.children);

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title.toUpperCase(),
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,),),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),),
          child: Column(
              children: children
                  .asMap()
                  .entries
                  .map((e) => Column(children: [
                        e.value,
                        if (e.key < children.length - 1)
                          const Divider(
                              color: AppColors.border,
                              height: 1,
                              indent: 14,
                              endIndent: 14,),
                      ],),)
                  .toList(),),
        ),
      ],);
}

class _Toggle extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final Function(bool) onChanged;
  const _Toggle(
      this.icon, this.title, this.subtitle, this.value, this.onChanged,);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(children: [
          Icon(icon, color: AppColors.grey, size: 18),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,),),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 10,),),
              ],),),
          Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppColors.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,),
        ],),
      );
}

class _TimeTile extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;
  const _TimeTile(this.label, this.time, this.onTap);

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            const Icon(Icons.access_time_rounded,
                color: AppColors.grey, size: 18,),
            const SizedBox(width: 10),
            Expanded(
                child: Text(label,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,),),),
            Text(
                '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,),),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.grey, size: 16,),
          ],),
        ),
      );
}

