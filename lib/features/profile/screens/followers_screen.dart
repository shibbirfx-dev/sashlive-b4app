import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

class FollowersScreen extends StatelessWidget {
  const FollowersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>? ?? {};

    // FIX: support both 'type' key (from user_profile_screen) and
    // 'tab' key (from profile_screen) so both callers work correctly.
    final int initialTab = () {
      if (args.containsKey('tab')) {
        final t = args['tab'] as int? ?? 0;
        return t.clamp(0, 1);
      }
      final type = args['type'] as String? ?? 'followers';
      return type == 'following' ? 1 : 0;
    }();

    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(initialTab == 1 ? 'Following' : 'Followers'),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            tabs: [
              Tab(text: 'Followers (${_fmt(MockData.currentUser.followers)})'),
              Tab(text: 'Following (${_fmt(MockData.currentUser.following)})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _UserList(users: MockData.users, showFollowBack: true),
            _UserList(
              users: MockData.users.reversed.toList(),
              showFollowBack: false,
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _UserList extends StatelessWidget {
  final List<UserModel> users;
  final bool showFollowBack;
  const _UserList({required this.users, required this.showFollowBack});

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline_rounded,
                color: AppColors.grey, size: 56),
            const SizedBox(height: 12),
            Text(
              showFollowBack ? 'No followers yet' : 'Not following anyone yet',
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return _UserTile(user: user, showFollowBack: showFollowBack);
      },
    );
  }
}

class _UserTile extends StatefulWidget {
  final UserModel user;
  final bool showFollowBack;
  const _UserTile({required this.user, required this.showFollowBack});

  @override
  State<_UserTile> createState() => _UserTileState();
}

class _UserTileState extends State<_UserTile> {
  bool _following = false;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: UserAvatar(url: user.avatar, size: 48, isOnline: user.isOnline),
      title: Row(
        children: [
          Flexible(
            child: Text(
              user.displayName,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (user.isVerified) ...[
            const SizedBox(width: 4),
            const Icon(Icons.verified_rounded,
                color: AppColors.primary, size: 14),
          ],
        ],
      ),
      // FIX: replaced broken replacement character (�) with a proper bullet
      subtitle: Text(
        '@${user.username}  ·  ${_fmt(user.followers)} followers',
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
      trailing: widget.showFollowBack
          ? GestureDetector(
              onTap: () => setState(() => _following = !_following),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  gradient: _following ? null : AppColors.primaryGradient,
                  color: _following ? AppColors.surface : null,
                  borderRadius: BorderRadius.circular(20),
                  border:
                      _following ? Border.all(color: AppColors.border) : null,
                ),
                child: Text(
                  _following ? 'Following' : 'Follow Back',
                  style: TextStyle(
                    color: _following ? AppColors.textSecondary : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          : null,
      onTap: () => Get.toNamed(
        AppRoutes.userProfile,
        arguments: {'userId': user.uid},
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}
