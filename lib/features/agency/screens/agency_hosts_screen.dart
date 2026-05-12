import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/models/agency_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

import '../controllers/agency_controller.dart';

class AgencyHostsScreen extends StatelessWidget {
  const AgencyHostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AgencyController>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          title: const Text(
            'My Talent Network',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20),
          ),
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.white38,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            tabs: [Tab(text: 'Active Hosts'), Tab(text: 'Pending')],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.person_add_rounded, color: Colors.white70),
              onPressed: () => _showInviteDialog(context, controller),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: TabBarView(
          children: [
            _ActiveHostsList(controller: controller),
            _PendingRequestsList(controller: controller),
          ],
        ),
      ),
    );
  }

  void _showInviteDialog(BuildContext context, AgencyController controller) {
    final ctrl = TextEditingController();
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Invite Host', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter the username or user ID to invite:',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: '@username or user ID',
                hintStyle: const TextStyle(color: Colors.white24),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel', style: TextStyle(color: Colors.white38))),
          ElevatedButton(
            onPressed: () {
              HapticFeedback.mediumImpact();
              Get.back();
              Get.snackbar('Invitation Sent', 'Invite sent to ${ctrl.text}', backgroundColor: AppColors.success, colorText: Colors.white);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Send Invite'),
          ),
        ],
      ),
    );
  }
}

class _ActiveHostsList extends StatelessWidget {
  final AgencyController controller;
  const _ActiveHostsList({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hosts = controller.hosts;
      if (hosts.isEmpty) {
        return const _EmptyState(text: 'No active hosts yet', icon: Icons.people_outline_rounded);
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: hosts.length,
        itemBuilder: (_, i) => _HostRow(host: hosts[i], controller: controller),
      );
    });
  }
}

class _PendingRequestsList extends StatelessWidget {
  final AgencyController controller;
  const _PendingRequestsList({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final requests = controller.pendingRequests;
      if (requests.isEmpty) {
        return const _EmptyState(text: 'No pending requests', icon: Icons.hourglass_empty_rounded);
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: requests.length,
        itemBuilder: (_, i) => _RequestRow(request: requests[i], controller: controller),
      );
    });
  }
}

class _HostRow extends StatelessWidget {
  final UserModel host;
  final AgencyController controller;
  const _HostRow({required this.host, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          UserAvatar(url: host.avatar, size: 52, isOnline: host.isOnline, isLive: host.isLive),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(host.displayName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                Text('@${host.username}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _SmallBadge('Lv.${host.level}', AppColors.secondary),
                    const SizedBox(width: 8),
                    _SmallBadge('${host.followers} Followers', AppColors.primary),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white24),
            onSelected: (v) {
              if (v == 'remove') {
                HapticFeedback.vibrate();
                controller.removeHost(host.uid);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'stats', child: Text('View Performance')),
              const PopupMenuItem(value: 'remove', child: Text('Remove from Agency', style: TextStyle(color: AppColors.error))),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequestRow extends StatelessWidget {
  final AgencyHostRequestModel request;
  final AgencyController controller;
  const _RequestRow({required this.request, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          UserAvatar(url: request.hostAvatar, size: 52),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(request.hostName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                Text('Requested ${request.requestedAt.hour}:${request.requestedAt.minute}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                const SizedBox(height: 4),
                Text('Lv.${request.level} · ${request.followers} followers', style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => controller.rejectHostRequest(request.id),
            icon: const Icon(Icons.close_rounded, color: AppColors.error),
          ),
          IconButton(
            onPressed: () {
              HapticFeedback.mediumImpact();
              controller.acceptHostRequest(request.id, request.hostId);
            },
            icon: const Icon(Icons.check_rounded, color: AppColors.success),
          ),
        ],
      ),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _SmallBadge(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String text;
  final IconData icon;
  const _EmptyState({required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.white12),
          const SizedBox(height: 16),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white38, fontSize: 16)),
        ],
      ),
    );
  }
}
