import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/models/report_model.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/moderation_controller.dart';

/// Moderation Queue — full list of pending/resolved reports with
/// filter tabs and inline action buttons.
class ModerationQueueScreen extends StatelessWidget {
  const ModerationQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<ModerationController>();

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
        title: const Text(
          'Moderation Queue',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.white),
            onPressed: ctrl.loadReports,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Status tabs ──────────────────────────────────────────────────
          Obx(() => _StatusTabs(
                selected: ctrl.selectedStatus.value,
                pendingCount: ctrl.totalPending.value,
                resolvedCount: ctrl.totalResolved.value,
                onChanged: (s) => ctrl.selectedStatus.value = s,
              )),

          // ── Type filter chips ────────────────────────────────────────────
          Obx(() => _TypeFilterRow(
                selected: ctrl.selectedFilter.value,
                onChanged: (f) => ctrl.selectedFilter.value = f,
              )),

          // ── Report list ──────────────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (ctrl.isLoadingReports.value) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              final reports = ctrl.filteredReports;
              if (reports.isEmpty) {
                return _EmptyQueue(
                  isPending: ctrl.selectedStatus.value == 'pending',
                );
              }
              return RefreshIndicator(
                color: AppColors.primary,
                backgroundColor: AppColors.surface,
                onRefresh: ctrl.loadReports,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: reports.length,
                  itemBuilder: (_, i) => _ReportCard(
                    report: reports[i],
                    isPending: ctrl.selectedStatus.value == 'pending',
                    onAction: () => ctrl.showActionDialog(reports[i]),
                    onDismiss: () => ctrl.dismissReport(reports[i].id),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ── Status tabs ────────────────────────────────────────────────────────────────

class _StatusTabs extends StatelessWidget {
  final String selected;
  final int pendingCount;
  final int resolvedCount;
  final Function(String) onChanged;

  const _StatusTabs({
    required this.selected,
    required this.pendingCount,
    required this.resolvedCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _Tab(
            label: 'Pending',
            count: pendingCount,
            isSelected: selected == 'pending',
            color: AppColors.error,
            onTap: () => onChanged('pending'),
          ),
          _Tab(
            label: 'Resolved',
            count: resolvedCount,
            isSelected: selected == 'resolved',
            color: AppColors.success,
            onTap: () => onChanged('resolved'),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color:
                isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isSelected
                ? Border.all(color: color.withValues(alpha: 0.4))
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? color : AppColors.grey,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? color : AppColors.border,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Type filter row ────────────────────────────────────────────────────────────

class _TypeFilterRow extends StatelessWidget {
  final String selected;
  final Function(String) onChanged;

  const _TypeFilterRow({required this.selected, required this.onChanged});

  static const _filters = [
    {'id': 'all', 'label': 'All', 'icon': '📋'},
    {'id': 'user', 'label': 'Users', 'icon': '👤'},
    {'id': 'post', 'label': 'Posts', 'icon': '📝'},
    {'id': 'live', 'label': 'Lives', 'icon': '📺'},
    {'id': 'vlog', 'label': 'Vlogs', 'icon': '🎬'},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _filters.length,
        itemBuilder: (_, i) {
          final f = _filters[i];
          final isSelected = selected == f['id'];
          return GestureDetector(
            onTap: () => onChanged(f['id']!),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                gradient: isSelected ? AppColors.primaryGradient : null,
                color: isSelected ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? Colors.transparent : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Text(f['icon']!, style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 4),
                  Text(
                    f['label']!,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.grey,
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Report card ────────────────────────────────────────────────────────────────

class _ReportCard extends StatelessWidget {
  final ReportModel report;
  final bool isPending;
  final VoidCallback onAction;
  final VoidCallback onDismiss;

  const _ReportCard({
    required this.report,
    required this.isPending,
    required this.onAction,
    required this.onDismiss,
  });

  Color get _reasonColor {
    switch (report.reason) {
      case 'harassment':
      case 'inappropriate':
      case 'hate':
        return AppColors.error;
      case 'spam':
      case 'underage':
        return AppColors.warning;
      case 'fake':
      case 'copyright':
        return AppColors.info;
      default:
        return AppColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPending
              ? _reasonColor.withValues(alpha: 0.25)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _reasonColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _iconForType(report.targetType),
                    color: _reasonColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.targetName,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Reported by ${report.reporterName}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _reasonColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        report.reason.toUpperCase(),
                        style: TextStyle(
                          color: _reasonColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _timeAgo(report.createdAt),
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

          // Description
          if (report.description != null && report.description!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Text(
                report.description!,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

          // Status badge for resolved
          if (!isPending)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.success,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      report.status.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.success,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (report.reviewedAt != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        _timeAgo(report.reviewedAt!),
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

          // Action buttons (pending only)
          if (isPending)
            Container(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onDismiss();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Center(
                          child: Text(
                            'Dismiss',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        onAction();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.error, Color(0xFFFF6B6B)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Text(
                            'Take Action',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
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

// ── Empty state ────────────────────────────────────────────────────────────────

class _EmptyQueue extends StatelessWidget {
  final bool isPending;
  const _EmptyQueue({required this.isPending});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            isPending ? '✅' : '📋',
            style: const TextStyle(fontSize: 56),
          ),
          const SizedBox(height: 16),
          Text(
            isPending ? 'Queue is Clear!' : 'No Resolved Reports',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isPending
                ? 'No pending reports at this time'
                : 'Resolved reports will appear here',
            style: const TextStyle(color: AppColors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
