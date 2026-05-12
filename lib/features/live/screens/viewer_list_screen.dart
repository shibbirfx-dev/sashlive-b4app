import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/animated_badge.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

class ViewerListScreen extends StatelessWidget {
  const ViewerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Viewers (${MockData.users.length * 100})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              showSearch(
                context: context,
                delegate: _ViewerSearchDelegate(),
              );
            },
            tooltip: 'Search viewers',
          ),
        ],
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            const TabBar(
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              tabs: [
                Tab(text: 'All'),
                Tab(text: '🏆 Top Fans'),
                Tab(text: '👑 VIP'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _ViewerList(users: MockData.users, showAll: true),
                  _ViewerList(
                    users: MockData.users
                        .where((u) => u.totalGiftsSent > 1000)
                        .toList(),
                    showAll: false,
                  ),
                  _ViewerList(
                    users: MockData.users.where((u) => u.vipLevel > 0).toList(),
                    showAll: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewerList extends StatelessWidget {
  final List<UserModel> users;
  final bool showAll;
  const _ViewerList({required this.users, required this.showAll});

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return const Center(
        child: Text(
          'No viewers in this category',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: showAll ? users.length * 20 : users.length,
      itemBuilder: (context, index) {
        final user = users[index % users.length];
        return ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: UserAvatar(url: user.avatar, size: 44, isOnline: true),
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
                const Icon(
                  Icons.verified_rounded,
                  color: AppColors.primary,
                  size: 13,
                ),
              ],
              if (user.vipLevel > 0) ...[
                const SizedBox(width: 4),
                VIPBadge(level: user.vipLevel),
              ],
            ],
          ),
          subtitle: Row(
            children: [
              LevelBadge(level: user.level),
              const SizedBox(width: 6),
              Text(
                '${_fmt(user.totalGiftsSent)} gifts sent',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          trailing: GestureDetector(
            onTap: () => Get.toNamed(
              AppRoutes.userProfile,
              arguments: {'userId': user.uid},
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'View',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
          ),
        );
      },
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ─── Viewer Search Delegate ───────────────────────────────────────────────────
class _ViewerSearchDelegate extends SearchDelegate<UserModel?> {
  @override
  String get searchFieldLabel => 'Search viewers…';

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.white,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: AppColors.textSecondary),
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear_rounded),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _buildList();

  @override
  Widget buildSuggestions(BuildContext context) => _buildList();

  Widget _buildList() {
    final q = query.toLowerCase();
    final results = q.isEmpty
        ? MockData.users
        : MockData.users
            .where((u) =>
                u.displayName.toLowerCase().contains(q) ||
                u.username.toLowerCase().contains(q))
            .toList();

    if (results.isEmpty) {
      return const Center(
        child: Text('No viewers found',
            style: TextStyle(color: AppColors.textSecondary)),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, i) {
        final user = results[i];
        return ListTile(
          leading: UserAvatar(url: user.avatar, size: 40),
          title: Text(user.displayName,
              style: const TextStyle(color: AppColors.white)),
          subtitle: Text('@${user.username}',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
          onTap: () {
            close(context, user);
            Get.toNamed(AppRoutes.userProfile, arguments: {'userId': user.uid});
          },
        );
      },
    );
  }
}
