import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/models/notification_model.dart';
import '../controllers/notification_controller.dart';

class NotificationsScreen extends GetView<NotificationController> {
  const NotificationsScreen({super.key});

  static const _filterTabs = [
    {'id': 'all', 'label': 'All'},
    {'id': 'gift', 'label': '🎁 Gifts'},
    {'id': 'follow', 'label': '👤 Follows'},
    {'id': 'live', 'label': '🔴 Live'},
    {'id': 'system', 'label': '⚙️ System'},
    {'id': 'comment', 'label': '💬 Comments'},
  ];

  void _handleAction(NotificationModel notif) {
    controller.markRead(notif.id);
    final action = notif.action ?? '';
    switch (action) {
      case 'watch_live':
        Get.toNamed(AppRoutes.liveList);
        break;
      case 'pk_battle':
        Get.toNamed(AppRoutes.pkBattle);
        break;
      case 'renew_vip':
        Get.toNamed(AppRoutes.nobility);
        break;
      case 'view_post':
        Get.toNamed(AppRoutes.feed);
        break;
      case 'view_profile':
        Get.toNamed(AppRoutes.profile);
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            const Text(
              'Notifications',
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            const SizedBox(width: 8),
            Obx(() {
              final count = controller.unreadCount.value;
              if (count == 0) return const SizedBox();
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              );
            }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              controller.markAllRead();
            },
            child: const Text(
              'Mark all read',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Filter tabs
          SizedBox(
            height: 50,
            child: Obx(() => ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _filterTabs.length,
              itemBuilder: (_, i) {
                final tab = _filterTabs[i];
                final sel = controller.selectedFilter.value == tab['id'];
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    controller.selectedFilter.value = tab['id'] as String;
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.primaryGradient : null,
                      color: sel ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: sel ? Colors.transparent : Colors.white.withValues(alpha: 0.05),
                      ),
                      boxShadow: [
                        if (sel)
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                      ],
                    ),
                    child: Text(
                      tab['label'] as String,
                      style: TextStyle(
                        color: sel ? Colors.white : Colors.white60,
                        fontSize: 13,
                        fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            )),
          ),
          const SizedBox(height: 8),
          // Notifications list
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.notifications.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primary));
              }

              final items = controller.filteredNotifications;
              if (items.isEmpty) {
                return _buildEmptyState();
              }

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: controller.loadNotifications,
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _NotifCard(
                    notif: items[i],
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _handleAction(items[i]);
                    },
                    onClaim: () {
                      HapticFeedback.mediumImpact();
                      controller.claimReward(items[i].id);
                    },
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 64,
              color: Colors.white12,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'All caught up!',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No notifications in this category.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final NotificationModel notif;
  final VoidCallback onTap;
  final VoidCallback onClaim;

  const _NotifCard({
    required this.notif,
    required this.onTap,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: notif.isRead ? Colors.transparent : AppColors.primary.withValues(alpha: 0.03),
          border: Border(
            bottom: BorderSide(color: Colors.white.withValues(alpha: 0.03), width: 1),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar / icon
            Stack(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: notif.avatar != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            notif.avatar!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildPlaceholderIcon(),
                          ),
                        )
                      : _buildPlaceholderIcon(),
                ),
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _typeColor(notif.type),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(_typeIcon(notif.type), color: Colors.white, size: 8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: notif.isRead ? FontWeight.bold : FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (!notif.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif.body,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 13,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _timeAgo(notif.time),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 11,
                        ),
                      ),
                      if (notif.claimable && !notif.claimed)
                        _ActionButton(
                          text: 'Claim',
                          onPressed: onClaim,
                          gradient: AppColors.goldGradient,
                          textColor: Colors.black,
                        )
                      else if (notif.claimed)
                        const _StatusTag(text: 'Claimed', color: Colors.white24)
                      else if (notif.type == 'live')
                        _ActionButton(
                          text: 'Watch',
                          onPressed: onTap,
                          gradient: AppColors.liveGradient,
                        )
                      else if (notif.type == 'pk')
                        _ActionButton(
                          text: 'Accept',
                          onPressed: onTap,
                          gradient: AppColors.pkGradient,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Icon(
      _typeIcon(notif.type),
      color: _typeColor(notif.type).withValues(alpha: 0.5),
      size: 24,
    );
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'gift': return Icons.card_giftcard_rounded;
      case 'follow': return Icons.person_add_rounded;
      case 'like': return Icons.favorite_rounded;
      case 'comment': return Icons.chat_bubble_rounded;
      case 'live': return Icons.live_tv_rounded;
      case 'pk': return Icons.sports_kabaddi_rounded;
      default: return Icons.notifications_rounded;
    }
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'gift': return AppColors.giftPink;
      case 'follow': return AppColors.primary;
      case 'like': return AppColors.error;
      case 'comment': return AppColors.info;
      case 'live': return AppColors.liveRed;
      case 'pk': return AppColors.pkPurple;
      case 'system': return AppColors.coinGold;
      default: return AppColors.secondary;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.month}/${dt.day}';
  }
}

class _ActionButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Gradient gradient;
  final Color textColor;

  const _ActionButton({
    required this.text,
    required this.onPressed,
    required this.gradient,
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: (gradient as LinearGradient).colors.first.withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: textColor,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _StatusTag extends StatelessWidget {
  final String text;
  final Color color;

  const _StatusTag({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white38,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
