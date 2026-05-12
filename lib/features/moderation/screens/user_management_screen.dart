import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/models/user_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/user_avatar.dart';
import '../controllers/moderation_controller.dart';

/// User Management Screen — search users and apply moderation actions
/// (warn, suspend, ban, unban).
class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _searchCtrl = TextEditingController();
  final _ctrl = Get.find<ModerationController>();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      setState(() {
        _searchQuery = _searchCtrl.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'User Management',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.white),
            onPressed: () => _ctrl.loadUsers(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: AppColors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search by name or username...',
                hintStyle: const TextStyle(color: AppColors.hintText, fontSize: 14),
                prefixIcon:
                    const Icon(Icons.search_rounded, color: AppColors.grey, size: 20),
                suffixIcon: _searchQuery.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppColors.grey, size: 18),
                      onPressed: () => _searchCtrl.clear(),
                    )
                  : null,
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // User list
          Expanded(
            child: Obx(() {
              if (_ctrl.isLoadingUsers.value) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              final filtered = _ctrl.allUsers.where((u) {
                return u.displayName.toLowerCase().contains(_searchQuery) ||
                    u.username.toLowerCase().contains(_searchQuery);
              }).toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🔍', style: TextStyle(fontSize: 48)),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isEmpty ? 'No users found' : 'No results for "$_searchQuery"',
                        style: const TextStyle(color: AppColors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => _ctrl.loadUsers(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final user = filtered[i];
                    return _UserManagementTile(
                      user: user,
                      isBanned: _ctrl.bannedIds.contains(user.uid),
                      isSuspended: _ctrl.suspendedIds.contains(user.uid),
                      onWarn: () => _ctrl.warnUser(
                        reportId: '',
                        userId: user.uid,
                        reason: 'Manual warning',
                      ),
                      onSuspend: () => _ctrl.suspendUser(
                        reportId: '',
                        userId: user.uid,
                        days: 7,
                        reason: 'Manual suspension',
                      ),
                      onBan: () => _ctrl.banUser(
                        reportId: '',
                        userId: user.uid,
                        reason: 'Manual ban',
                      ),
                      onUnban: () => _ctrl.unbanUser(user.uid),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ── User management tile ───────────────────────────────────────────────────────

class _UserManagementTile extends StatelessWidget {
  final UserModel user;
  final bool isBanned;
  final bool isSuspended;
  final VoidCallback onWarn;
  final VoidCallback onSuspend;
  final VoidCallback onBan;
  final VoidCallback onUnban;

  const _UserManagementTile({
    required this.user,
    required this.isBanned,
    required this.isSuspended,
    required this.onWarn,
    required this.onSuspend,
    required this.onBan,
    required this.onUnban,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor = AppColors.success;
    String statusLabel = 'Active';
    if (isBanned) {
      statusColor = AppColors.error;
      statusLabel = 'Banned';
    } else if (isSuspended) {
      statusColor = AppColors.warning;
      statusLabel = 'Suspended';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isBanned
              ? AppColors.error.withValues(alpha: 0.3)
              : isSuspended
                  ? AppColors.warning.withValues(alpha: 0.3)
                  : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              UserAvatar(url: user.avatar, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          user.displayName,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '@${user.username}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          'Lv.${user.level}',
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${user.followers} followers',
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Action buttons
          if (isBanned)
            _ActionButton(
              label: '✅ Unban User',
              color: AppColors.success,
              onTap: onUnban,
            )
          else
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    label: '⚠️ Warn',
                    color: AppColors.warning,
                    onTap: onWarn,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionButton(
                    label: isSuspended ? '🔄 Re-suspend' : '⏸️ Suspend',
                    color: AppColors.warning,
                    onTap: onSuspend,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionButton(
                    label: '🔨 Ban',
                    color: AppColors.error,
                    onTap: () {
                      HapticFeedback.heavyImpact();
                      onBan();
                    },
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
