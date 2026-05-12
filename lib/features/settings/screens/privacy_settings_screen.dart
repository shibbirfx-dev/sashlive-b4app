import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _showOnlineStatus = true;
  bool _showLastSeen = true;
  bool _showLocation = true;
  bool _allowMessages = true;
  bool _allowGifts = true;
  bool _showInSearch = true;
  bool _showInNearby = true;
  String _profileVisibility = 'everyone';
  String _storyVisibility = 'everyone';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Privacy Settings')),
      body: ListView(
        children: [
          const _SectionHeader('Profile'),
          _DropdownTile(
            icon: Icons.person_outline_rounded,
            title: 'Profile Visibility',
            value: _profileVisibility,
            options: const {
              'everyone': 'Everyone',
              'followers': 'Followers Only',
              'private': 'Private',
            },
            onChanged: (v) => setState(() => _profileVisibility = v),
          ),
          _SwitchTile(
            icon: Icons.search_rounded,
            title: 'Appear in Search',
            subtitle: 'Let others find you by name or username',
            value: _showInSearch,
            onChanged: (v) => setState(() => _showInSearch = v),
          ),
          _SwitchTile(
            icon: Icons.location_on_outlined,
            title: 'Show in Nearby',
            subtitle: 'Appear in nearby users list',
            value: _showInNearby,
            onChanged: (v) => setState(() => _showInNearby = v),
          ),
          const _SectionHeader('Online Status'),
          _SwitchTile(
            icon: Icons.circle_outlined,
            title: 'Show Online Status',
            subtitle: 'Let others see when you\'re online',
            value: _showOnlineStatus,
            onChanged: (v) => setState(() => _showOnlineStatus = v),
          ),
          _SwitchTile(
            icon: Icons.access_time_rounded,
            title: 'Show Last Seen',
            subtitle: 'Let others see when you were last active',
            value: _showLastSeen,
            onChanged: (v) => setState(() => _showLastSeen = v),
          ),
          _SwitchTile(
            icon: Icons.location_on_rounded,
            title: 'Show Location',
            subtitle: 'Share your city/country on profile',
            value: _showLocation,
            onChanged: (v) => setState(() => _showLocation = v),
          ),
          const _SectionHeader('Interactions'),
          _SwitchTile(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Allow Messages',
            subtitle: 'Let anyone send you direct messages',
            value: _allowMessages,
            onChanged: (v) => setState(() => _allowMessages = v),
          ),
          _SwitchTile(
            icon: Icons.card_giftcard_rounded,
            title: 'Allow Gifts',
            subtitle: 'Let anyone send you gifts',
            value: _allowGifts,
            onChanged: (v) => setState(() => _allowGifts = v),
          ),
          const _SectionHeader('Stories'),
          _DropdownTile(
            icon: Icons.auto_stories_rounded,
            title: 'Story Visibility',
            value: _storyVisibility,
            options: const {
              'everyone': 'Everyone',
              'followers': 'Followers Only',
              'close_friends': 'Close Friends',
            },
            onChanged: (v) => setState(() => _storyVisibility = v),
          ),
          const _SectionHeader('Blocked Users'),
          ListTile(
            leading: const Icon(Icons.block_rounded, color: AppColors.error),
            title: const Text('Blocked Users',
                style: TextStyle(color: AppColors.white),),
            subtitle: const Text('Manage blocked accounts',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),),
            trailing: const Icon(Icons.arrow_forward_ios_rounded,
                color: AppColors.grey, size: 14,),
            onTap: () {},
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton(
              onPressed: () {
                Get.snackbar('Saved', 'Privacy settings updated',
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
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(title.toUpperCase(),
          style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,),),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.value,
      required this.onChanged,});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.grey, size: 22),
      title: Text(title,
          style: const TextStyle(color: AppColors.white, fontSize: 15),),
      subtitle: Text(subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),),
      trailing: Switch(
          value: value, onChanged: onChanged, activeThumbColor: AppColors.primary,),
    );
  }
}

class _DropdownTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Map<String, String> options;
  final ValueChanged<String> onChanged;
  const _DropdownTile(
      {required this.icon,
      required this.title,
      required this.value,
      required this.options,
      required this.onChanged,});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.grey, size: 22),
      title: Text(title,
          style: const TextStyle(color: AppColors.white, fontSize: 15),),
      trailing: DropdownButton<String>(
        value: value,
        dropdownColor: AppColors.surface,
        underline: const SizedBox(),
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        items: options.entries
            .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}


