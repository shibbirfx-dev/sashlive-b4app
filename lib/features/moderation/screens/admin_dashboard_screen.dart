import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../controllers/moderation_controller.dart';

/// Admin Dashboard — entry point for platform moderation.
///
/// Shows high-level stats and quick-access tiles for:
///  - Moderation queue (pending reports)
///  - User management (ban/suspend/warn)
///  - Content review
///  - Audit log
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<ModerationController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: () async {
          await ctrl.loadReports();
          await ctrl.loadAuditLog();
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              backgroundColor: AppColors.background,
              systemOverlayStyle: SystemUiOverlayStyle.light,
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_rounded,
                  color: AppColors.white,
                ),
                onPressed: () => Get.back(),
              ),
              actions: [
                IconButton(
                  icon:
                      const Icon(Icons.refresh_rounded, color: AppColors.white),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    ctrl.loadReports();
                    ctrl.loadAuditLog();
                  },
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -20,
                        top: -20,
                        child: Icon(
                          Icons.admin_panel_settings_rounded,
                          size: 180,
                          color: AppColors.white.withValues(alpha: 0.05),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '🛡️ Admin Central',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Platform moderation and analytics dashboard',
                                  style: TextStyle(
                                    color: AppColors.white.withValues(alpha: 0.6),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // ── Stats Row ────────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Obx(() => _StatsRow(
                      pending: ctrl.totalPending.value,
                      resolved: ctrl.totalResolved.value,
                      banned: ctrl.totalBanned.value,
                      warned: ctrl.totalWarned.value,
                    )),
              ),
            ),

            // ── Pending Reports Alert ────────────────────────────────────────
            SliverToBoxAdapter(
              child: Obx(() {
                if (ctrl.totalPending.value == 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.notification_important_rounded,
                          color: AppColors.error,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${ctrl.totalPending.value} report(s) awaiting review',
                            style: const TextStyle(
                              color: AppColors.error,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Get.toNamed(AppRoutes.moderationQueue);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Review',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),

            // ── Moderation Tools Grid ────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionLabel('MODERATION TOOLS'),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      children: [
                        Obx(() => _QuickActionCard(
                              icon: Icons.report_rounded,
                              label: 'Report Queue',
                              value: '${ctrl.totalPending.value} pending',
                              color: AppColors.error,
                              onTap: () => Get.toNamed(AppRoutes.moderationQueue),
                            )),
                        _QuickActionCard(
                          icon: Icons.manage_accounts_rounded,
                          label: 'User Management',
                          value: 'Ban · Suspend · Warn',
                          color: AppColors.warning,
                          onTap: () => Get.toNamed(AppRoutes.userManagement),
                        ),
                        _QuickActionCard(
                          icon: Icons.content_paste_search_rounded,
                          label: 'Content Review',
                          value: 'Posts · Lives · Vlogs',
                          color: AppColors.info,
                          onTap: () => Get.toNamed(AppRoutes.contentReview),
                        ),
                        _QuickActionCard(
                          icon: Icons.history_rounded,
                          label: 'Audit Log',
                          value: 'All mod actions',
                          color: AppColors.secondary,
                          onTap: () => Get.toNamed(AppRoutes.moderationLog),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Recent Reports ───────────────────────────────────────────────
            const SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel('RECENT REPORTS'),
                    SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            Obx(() {
              if (ctrl.isLoadingReports.value) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  ),
                );
              }
              if (ctrl.pendingReports.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: _EmptyState(
                      icon: '✅',
                      title: 'All Clear',
                      subtitle: 'No pending reports at this time',
                    ),
                  ),
                );
              }
              final preview = ctrl.pendingReports.take(3).toList();
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index < preview.length) {
                        final r = preview[index];
                        return _ReportPreviewTile(
                          report: r,
                          onTap: () => ctrl.showActionDialog(r),
                        );
                      }
                      if (ctrl.pendingReports.length > 3) {
                        return GestureDetector(
                          onTap: () => Get.toNamed(AppRoutes.moderationQueue),
                          child: Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Center(
                              child: Text(
                                'View all ${ctrl.pendingReports.length} reports →',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      }
                      return null;
                    },
                    childCount: preview.length + (ctrl.pendingReports.length > 3 ? 1 : 0),
                  ),
                ),
              );
            }),

            // ── Recent Audit Log ──────────────────────────────────────────────
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
              sliver: SliverToBoxAdapter(
                child: _SectionLabel('RECENT MOD ACTIONS'),
              ),
            ),
            Obx(() {
              if (ctrl.isLoadingLog.value) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  ),
                );
              }
              if (ctrl.auditLog.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: _EmptyState(
                      icon: '📋',
                      title: 'No Actions Yet',
                      subtitle: 'Moderation actions will appear here',
                    ),
                  ),
                );
              }
              final preview = ctrl.auditLog.take(4).toList();
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _AuditLogTile(entry: preview[index]),
                    childCount: preview.length,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ── Stats row ──────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final int pending;
  final int resolved;
  final int banned;
  final int warned;

  const _StatsRow({
    required this.pending,
    required this.resolved,
    required this.banned,
    required this.warned,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(label: 'Pending', value: '$pending', color: AppColors.error),
        const SizedBox(width: 10),
        _StatCard(
            label: 'Resolved', value: '$resolved', color: AppColors.success),
        const SizedBox(width: 10),
        _StatCard(label: 'Banned', value: '$banned', color: AppColors.warning),
        const SizedBox(width: 10),
        _StatCard(label: 'Warned', value: '$warned', color: AppColors.info),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Quick action card ──────────────────────────────────────────────────────────

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Report preview tile ────────────────────────────────────────────────────────

class _ReportPreviewTile extends StatelessWidget {
  final dynamic report;
  final VoidCallback onTap;

  const _ReportPreviewTile({required this.report, required this.onTap});

  Color get _reasonColor {
    switch (report.reason as String) {
      case 'harassment':
        return AppColors.error;
      case 'spam':
        return AppColors.warning;
      case 'inappropriate':
        return AppColors.error;
      case 'hate':
        return AppColors.error;
      case 'fake':
        return AppColors.info;
      default:
        return AppColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _reasonColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _iconForType(report.targetType as String),
                color: _reasonColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.targetName as String,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 3, right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _reasonColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          report.reason as String,
                          style: TextStyle(
                            color: _reasonColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        _timeAgo(report.createdAt as DateTime),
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
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.grey,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'user':
        return Icons.person_rounded;
      case 'post':
        return Icons.article_rounded;
      case 'live':
        return Icons.live_tv_rounded;
      case 'vlog':
        return Icons.videocam_rounded;
      default:
        return Icons.flag_rounded;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

// ── Audit log tile ─────────────────────────────────────────────────────────────

class _AuditLogTile extends StatelessWidget {
  final Map<String, dynamic> entry;

  const _AuditLogTile({required this.entry});

  Color get _actionColor {
    switch (entry['action'] as String?) {
      case 'ban':
        return AppColors.error;
      case 'suspend':
        return AppColors.warning;
      case 'warn':
        return AppColors.warning;
      case 'remove_content':
        return AppColors.info;
      case 'unban':
        return AppColors.success;
      default:
        return AppColors.grey;
    }
  }

  IconData get _actionIcon {
    switch (entry['action'] as String?) {
      case 'ban':
        return Icons.block_rounded;
      case 'suspend':
        return Icons.pause_circle_rounded;
      case 'warn':
        return Icons.warning_rounded;
      case 'remove_content':
        return Icons.delete_rounded;
      case 'unban':
        return Icons.check_circle_rounded;
      default:
        return Icons.admin_panel_settings_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final action = (entry['action'] as String? ?? '').toUpperCase();
    final reason = entry['reason'] as String? ?? '';
    final timestamp = entry['timestamp'];
    String timeStr = '';
    if (timestamp is String) {
      try {
        timeStr = _timeAgo(DateTime.parse(timestamp));
      } catch (_) {}
    } else if (timestamp != null &&
        timestamp.runtimeType.toString() == 'Timestamp') {
      try {
        timeStr = _timeAgo((timestamp as dynamic).toDate());
      } catch (_) {}
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _actionColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(_actionIcon, color: _actionColor, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _actionColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        action,
                        style: TextStyle(
                          color: _actionColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      timeStr,
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  reason,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 36)),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
