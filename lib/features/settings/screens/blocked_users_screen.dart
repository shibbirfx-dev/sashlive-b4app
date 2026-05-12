import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Blocked Users Screen  SashLive-style blocked users management
class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});
  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  // Mock blocked users (first 2 from mock data)
  late List<UserModel> _blockedUsers;

  @override
  void initState() {
    super.initState();
    _blockedUsers = MockData.users.take(2).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Blocked Users'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _blockedUsers.isEmpty
          ? _buildEmpty()
          : Column(
              children: [
                // Info banner
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.info.withValues(alpha: 0.3),),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_rounded, color: AppColors.info, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Blocked users cannot send you messages, gifts, or see your profile.',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12,),
                        ),
                      ),
                    ],
                  ),
                ),
                // List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _blockedUsers.length,
                    itemBuilder: (_, i) => _BlockedUserTile(
                      user: _blockedUsers[i],
                      onUnblock: () => _unblock(i),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🚫', style: TextStyle(fontSize: 56)),
          SizedBox(height: 16),
          Text('No Blocked Users',
              style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,),),
          SizedBox(height: 8),
          Text('Users you block will appear here',
              style: TextStyle(color: AppColors.grey, fontSize: 13),),
        ],
      ),
    );
  }

  void _unblock(int index) {
    final user = _blockedUsers[index];
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Unblock User',
            style: TextStyle(color: AppColors.white),),
        content: Text(
          'Unblock ${user.displayName}? They will be able to interact with you again.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.grey),),),
          ElevatedButton(
            onPressed: () {
              Get.back();
              setState(() => _blockedUsers.removeAt(index));
              Get.snackbar(
                  '? Unblocked', '${user.displayName} has been unblocked',
                  backgroundColor: AppColors.success, colorText: Colors.white,);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Unblock'),
          ),
        ],
      ),
    );
  }
}

class _BlockedUserTile extends StatelessWidget {
  final UserModel user;
  final VoidCallback onUnblock;

  const _BlockedUserTile({required this.user, required this.onUnblock});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Avatar (greyed out for blocked)
          Opacity(
            opacity: 0.5,
            child: ClipOval(
              child: Image.network(user.avatar,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                      width: 48,
                      height: 48,
                      color: AppColors.card,
                      child: const Icon(Icons.person_rounded,
                          color: AppColors.grey,),),),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.displayName,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,),),
                Text('@${user.username}',
                    style:
                        const TextStyle(color: AppColors.grey, fontSize: 11),),
              ],
            ),
          ),
          GestureDetector(
            onTap: onUnblock,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: AppColors.error.withValues(alpha: 0.4)),
              ),
              child: const Text('Unblock',
                  style: TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,),),
            ),
          ),
        ],
      ),
    );
  }
}

