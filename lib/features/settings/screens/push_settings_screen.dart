import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/services/notification_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';

class PushSettingsScreen extends StatefulWidget {
  const PushSettingsScreen({super.key});

  @override
  State<PushSettingsScreen> createState() => _PushSettingsScreenState();
}

class _PushSettingsScreenState extends State<PushSettingsScreen> {
  bool _allNotifs = true;
  bool _newFollower = true;
  bool _newLike = true;
  bool _newComment = true;
  bool _newMessage = true;
  bool _giftReceived = true;
  bool _liveStarted = true;
  bool _eventReminder = true;
  bool _taskCompleted = true;
  bool _levelUp = true;
  bool _withdrawal = true;
  bool _systemUpdates = false;
  bool _quietHours = false;
  TimeOfDay _quietStart = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietEnd = const TimeOfDay(hour: 8, minute: 0);

  /// Subscribes or unsubscribes from a notification topic based on [enabled].
  Future<void> _syncTopic(String topic, bool enabled) async {
    if (enabled) {
      await Get.find<NotificationService>().subscribeToTopic(topic);
    } else {
      await Get.find<NotificationService>().unsubscribeFromTopic(topic);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Notification Settings')),
      body: ListView(
        children: [
          // Master toggle
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: _allNotifs ? AppColors.primaryGradient : null,
              color: _allNotifs ? null : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: _allNotifs ? Colors.transparent : AppColors.border,),
            ),
            child: Row(
              children: [
                Icon(Icons.notifications_rounded,
                    color: _allNotifs ? Colors.white : AppColors.grey,
                    size: 28,),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('All Notifications',
                          style: TextStyle(
                              color:
                                  _allNotifs ? Colors.white : AppColors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,),),
                      Text(
                          _allNotifs
                              ? 'Notifications are enabled'
                              : 'All notifications disabled',
                          style: TextStyle(
                              color: _allNotifs
                                  ? AppColors.primary.withValues(alpha: 0.1)
                                  : AppColors.textSecondary,
                              fontSize: 12,),),
                    ],
                  ),
                ),
                Switch(
                    value: _allNotifs,
                    onChanged: (v) => setState(() => _allNotifs = v),
                    activeThumbColor: Colors.white,),
              ],
            ),
          ),

          if (_allNotifs) ...[
            const _SectionHeader('Social'),
            _NotifTile(
                icon: Icons.person_add_rounded,
                title: 'New Follower',
                subtitle: 'When someone follows you',
                value: _newFollower,
                color: AppColors.primary,
                onChanged: (v) {
                  setState(() => _newFollower = v);
                  _syncTopic('follow_notifications', v);
                },),
            _NotifTile(
                icon: Icons.favorite_rounded,
                title: 'Post Liked',
                subtitle: 'When someone likes your post',
                value: _newLike,
                color: AppColors.error,
                onChanged: (v) => setState(() => _newLike = v),),
            _NotifTile(
                icon: Icons.chat_bubble_rounded,
                title: 'New Comment',
                subtitle: 'When someone comments on your post',
                value: _newComment,
                color: AppColors.info,
                onChanged: (v) => setState(() => _newComment = v),),
            _NotifTile(
                icon: Icons.message_rounded,
                title: 'New Message',
                subtitle: 'When you receive a direct message',
                value: _newMessage,
                color: AppColors.success,
                onChanged: (v) {
                  setState(() => _newMessage = v);
                  _syncTopic('chat_notifications', v);
                },),
            const _SectionHeader('Live & Gifts'),
            _NotifTile(
                icon: Icons.card_giftcard_rounded,
                title: 'Gift Received',
                subtitle: 'When someone sends you a gift',
                value: _giftReceived,
                color: AppColors.giftPink,
                onChanged: (v) {
                  setState(() => _giftReceived = v);
                  _syncTopic('gift_notifications', v);
                },),
            _NotifTile(
                icon: Icons.live_tv_rounded,
                title: 'Live Started',
                subtitle: 'When someone you follow goes live',
                value: _liveStarted,
                color: AppColors.liveRed,
                onChanged: (v) {
                  setState(() => _liveStarted = v);
                  _syncTopic('live_notifications', v);
                },),
            _NotifTile(
                icon: Icons.event_rounded,
                title: 'Event Reminder',
                subtitle: 'Reminders for upcoming events',
                value: _eventReminder,
                color: AppColors.secondary,
                onChanged: (v) => setState(() => _eventReminder = v),),
            const _SectionHeader('Achievements'),
            _NotifTile(
                icon: Icons.flag_rounded,
                title: 'Task Completed',
                subtitle: 'When you complete a mission',
                value: _taskCompleted,
                color: AppColors.coinGold,
                onChanged: (v) => setState(() => _taskCompleted = v),),
            _NotifTile(
                icon: Icons.star_rounded,
                title: 'Level Up',
                subtitle: 'When you reach a new level',
                value: _levelUp,
                color: AppColors.rankGold,
                onChanged: (v) => setState(() => _levelUp = v),),
            _NotifTile(
                icon: Icons.account_balance_rounded,
                title: 'Withdrawal Processed',
                subtitle: 'When your withdrawal is complete',
                value: _withdrawal,
                color: AppColors.success,
                onChanged: (v) => setState(() => _withdrawal = v),),
            const _SectionHeader('System'),
            _NotifTile(
                icon: Icons.system_update_rounded,
                title: 'System Updates',
                subtitle: 'App updates and announcements',
                value: _systemUpdates,
                color: AppColors.grey,
                onChanged: (v) {
                  setState(() => _systemUpdates = v);
                  _syncTopic('system_notifications', v);
                },),
            const _SectionHeader('Quiet Hours'),
            SwitchListTile(
              secondary:
                  const Icon(Icons.bedtime_rounded, color: AppColors.grey),
              title: const Text('Quiet Hours',
                  style: TextStyle(color: AppColors.white),),
              subtitle: Text(
                  _quietHours
                      ? '${_quietStart.format(context)} – ${_quietEnd.format(context)}'
                      : 'Mute notifications at night',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12,),),
              value: _quietHours,
              onChanged: (v) => setState(() => _quietHours = v),
              activeThumbColor: AppColors.primary,
            ),
            if (_quietHours) ...[
              ListTile(
                leading: const Icon(Icons.nights_stay_rounded,
                    color: AppColors.grey,),
                title: const Text('Start Time',
                    style: TextStyle(color: AppColors.white),),
                trailing: Text(_quietStart.format(context),
                    style: const TextStyle(color: AppColors.primary),),
                onTap: () async {
                  final t = await showTimePicker(
                      context: context, initialTime: _quietStart,);
                  if (t != null) setState(() => _quietStart = t);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.wb_sunny_rounded, color: AppColors.grey),
                title: const Text('End Time',
                    style: TextStyle(color: AppColors.white),),
                trailing: Text(_quietEnd.format(context),
                    style: const TextStyle(color: AppColors.primary),),
                onTap: () async {
                  final t = await showTimePicker(
                      context: context, initialTime: _quietEnd,);
                  if (t != null) setState(() => _quietEnd = t);
                },
              ),
            ],
          ],

          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton(
              onPressed: () {
                Get.snackbar('Saved', 'Notification settings updated',
                    backgroundColor: AppColors.success,);
                Get.back();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),),
              ),
              child: const Text('Save Changes',
                  style: TextStyle(fontWeight: FontWeight.w700),),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(title.toUpperCase(),
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,),),
      );
}

class _NotifTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;
  const _NotifTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.value,
      required this.color,
      required this.onChanged,});

  @override
  Widget build(BuildContext context) => SwitchListTile(
        secondary: Icon(icon, color: color, size: 22),
        title: Text(title,
            style: const TextStyle(color: AppColors.white, fontSize: 14),),
        subtitle: Text(subtitle,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 12),),
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
      );
}

