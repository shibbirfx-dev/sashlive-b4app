import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/mock/mock_data.dart';
import '../../../core/models/report_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/moderation_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';

/// ModerationController — drives the admin/moderation dashboard.
///
/// Exposes reactive state for:
///  - pending reports list
///  - moderation audit log
///  - loading / error states
///  - stats counters
class ModerationController extends GetxController {
  final ModerationService _service = Get.find<ModerationService>();
  final AuthController _auth = Get.find<AuthController>();

  // ── Reactive state ─────────────────────────────────────────────────────────
  final RxList<ReportModel> pendingReports = <ReportModel>[].obs;
  final RxList<ReportModel> resolvedReports = <ReportModel>[].obs;
  final RxList<Map<String, dynamic>> auditLog = <Map<String, dynamic>>[].obs;

  final RxBool isLoadingReports = false.obs;
  final RxBool isLoadingLog = false.obs;
  final RxString errorMessage = ''.obs;

  // Stats
  final RxInt totalPending = 0.obs;
  final RxInt totalResolved = 0.obs;
  final RxInt totalBanned = 0.obs;
  final RxInt totalWarned = 0.obs;

  // Filter
  final RxString selectedFilter = 'all'.obs; // 'all' | 'user' | 'post' | 'live'
  final RxString selectedStatus =
      'pending'.obs; // 'pending' | 'resolved' | 'dismissed'

  // User Management
  final RxList<UserModel> allUsers = <UserModel>[].obs;
  final RxSet<String> bannedIds = <String>{}.obs;
  final RxSet<String> suspendedIds = <String>{}.obs;
  final RxBool isLoadingUsers = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadReports();
    loadAuditLog();
    loadUsers();
  }

  // ── Data loading ───────────────────────────────────────────────────────────

  Future<void> loadReports() async {
    isLoadingReports.value = true;
    errorMessage.value = '';
    try {
      final reports = await _service.fetchPendingReports();
      pendingReports.assignAll(reports.where((r) => r.status == 'pending'));
      resolvedReports.assignAll(
        reports.where((r) => r.status == 'resolved' || r.status == 'dismissed'),
      );
      totalPending.value = pendingReports.length;
      totalResolved.value = resolvedReports.length;
    } catch (e) {
      errorMessage.value = 'Failed to load reports: $e';
    } finally {
      isLoadingReports.value = false;
    }
  }

  Future<void> loadAuditLog() async {
    isLoadingLog.value = true;
    try {
      final log = await _service.fetchAuditLog();
      auditLog.assignAll(log);
      totalBanned.value = log.where((l) => l['action'] == 'ban').length;
      totalWarned.value = log.where((l) => l['action'] == 'warn').length;
    } catch (e) {
      debugPrint('[ModerationController] loadAuditLog error: $e');
    } finally {
      isLoadingLog.value = false;
    }
  }

  Future<void> loadUsers() async {
    isLoadingUsers.value = true;
    try {
      // In a real app, this might fetch from a paginated API or Firebase
      // For now we use the mock data
      await Future.delayed(const Duration(milliseconds: 500));
      final users = MockData.users;
      allUsers.assignAll(users);
      
      // Sync banned/suspended status from audit log or specific API
      // Here we just simulate it
      bannedIds.clear();
      suspendedIds.clear();
    } catch (e) {
      debugPrint('[ModerationController] loadUsers error: $e');
    } finally {
      isLoadingUsers.value = false;
    }
  }

  // ── Filtered reports ───────────────────────────────────────────────────────

  List<ReportModel> get filteredReports {
    final source =
        selectedStatus.value == 'pending' ? pendingReports : resolvedReports;
    if (selectedFilter.value == 'all') return source.toList();
    return source.where((r) => r.targetType == selectedFilter.value).toList();
  }

  // ── Moderation actions ─────────────────────────────────────────────────────

  Future<void> dismissReport(String reportId) async {
    final moderatorId = _auth.currentUser.value?.uid ?? 'admin';
    final ok = await _service.resolveReport(
      reportId: reportId,
      reviewedBy: moderatorId,
      action: 'dismiss',
    );
    if (ok) {
      _moveToResolved(reportId, 'dismissed');
      _showSnack('Report dismissed', AppColors.grey);
    }
  }

  Future<void> warnUser({
    required String reportId,
    required String userId,
    required String reason,
  }) async {
    final moderatorId = _auth.currentUser.value?.uid ?? 'admin';
    final ok = await _service.warnUser(
      userId: userId,
      reason: reason,
      moderatorId: moderatorId,
    );
    if (ok) {
      if (reportId.isNotEmpty) {
        await _service.resolveReport(
          reportId: reportId,
          reviewedBy: moderatorId,
          action: 'warn',
        );
        _moveToResolved(reportId, 'resolved');
      }
      totalWarned.value++;
      _showSnack('⚠️ Warning issued to user', AppColors.warning);
      loadAuditLog();
    }
  }

  Future<void> suspendUser({
    required String reportId,
    required String userId,
    required int days,
    required String reason,
  }) async {
    final moderatorId = _auth.currentUser.value?.uid ?? 'admin';
    final ok = await _service.suspendUser(
      userId: userId,
      days: days,
      reason: reason,
      moderatorId: moderatorId,
    );
    if (ok) {
      if (reportId.isNotEmpty) {
        await _service.resolveReport(
          reportId: reportId,
          reviewedBy: moderatorId,
          action: 'suspend',
        );
        _moveToResolved(reportId, 'resolved');
      }
      suspendedIds.add(userId);
      _showSnack('🚫 User suspended for $days days', AppColors.warning);
      loadAuditLog();
    }
  }

  Future<void> banUser({
    required String reportId,
    required String userId,
    required String reason,
  }) async {
    final moderatorId = _auth.currentUser.value?.uid ?? 'admin';
    final ok = await _service.banUser(
      userId: userId,
      reason: reason,
      moderatorId: moderatorId,
    );
    if (ok) {
      if (reportId.isNotEmpty) {
        await _service.resolveReport(
          reportId: reportId,
          reviewedBy: moderatorId,
          action: 'ban',
        );
        _moveToResolved(reportId, 'resolved');
      }
      bannedIds.add(userId);
      suspendedIds.remove(userId);
      totalBanned.value++;
      _showSnack('🔨 User permanently banned', AppColors.error);
      loadAuditLog();
    }
  }

  Future<void> unbanUser(String userId) async {
    final moderatorId = _auth.currentUser.value?.uid ?? 'admin';
    final ok = await _service.unbanUser(
      userId: userId,
      moderatorId: moderatorId,
    );
    if (ok) {
      bannedIds.remove(userId);
      suspendedIds.remove(userId);
      _showSnack('✅ User unbanned', AppColors.success);
      loadAuditLog();
    }
  }

  Future<void> removeContent({
    required String reportId,
    required String contentId,
    required String contentType,
    required String reason,
  }) async {
    final moderatorId = _auth.currentUser.value?.uid ?? 'admin';
    final ok = await _service.removeContent(
      contentId: contentId,
      contentType: contentType,
      reason: reason,
      moderatorId: moderatorId,
    );
    if (ok) {
      await _service.resolveReport(
        reportId: reportId,
        reviewedBy: moderatorId,
        action: 'remove_content',
      );
      _moveToResolved(reportId, 'resolved');
      _showSnack('🗑️ Content removed', AppColors.info);
      loadAuditLog();
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  void _moveToResolved(String reportId, String newStatus) {
    final idx = pendingReports.indexWhere((r) => r.id == reportId);
    if (idx != -1) {
      final updated = pendingReports[idx].copyWith(
        status: newStatus,
        reviewedAt: DateTime.now(),
      );
      pendingReports.removeAt(idx);
      resolvedReports.insert(0, updated);
      totalPending.value = pendingReports.length;
      totalResolved.value = resolvedReports.length;
    }
  }

  void _showSnack(String message, Color color) {
    Get.snackbar(
      'Moderation',
      message,
      backgroundColor: color.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
    );
  }

  // ── Action dialog helpers ──────────────────────────────────────────────────

  void showActionDialog(ReportModel report) {
    Get.bottomSheet(
      _ModerationActionSheet(report: report, controller: this),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

// ── Action bottom sheet ────────────────────────────────────────────────────────

class _ModerationActionSheet extends StatelessWidget {
  final ReportModel report;
  final ModerationController controller;

  const _ModerationActionSheet({
    required this.report,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Action for: ${report.targetName}',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            'Reason: ${report.reason}',
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 20),
          _ActionTile(
            icon: Icons.check_circle_outline_rounded,
            label: 'Dismiss Report',
            subtitle: 'No action needed',
            color: AppColors.grey,
            onTap: () {
              Get.back();
              controller.dismissReport(report.id);
            },
          ),
          _ActionTile(
            icon: Icons.warning_amber_rounded,
            label: 'Warn User',
            subtitle: 'Send a warning notification',
            color: AppColors.warning,
            onTap: () {
              Get.back();
              controller.warnUser(
                reportId: report.id,
                userId: report.targetId,
                reason: report.reason,
              );
            },
          ),
          if (report.targetType == 'post' ||
              report.targetType == 'live' ||
              report.targetType == 'vlog')
            _ActionTile(
              icon: Icons.delete_outline_rounded,
              label: 'Remove Content',
              subtitle: 'Delete the reported content',
              color: AppColors.info,
              onTap: () {
                Get.back();
                controller.removeContent(
                  reportId: report.id,
                  contentId: report.targetId,
                  contentType: report.targetType,
                  reason: report.reason,
                );
              },
            ),
          _ActionTile(
            icon: Icons.pause_circle_outline_rounded,
            label: 'Suspend 7 Days',
            subtitle: 'Temporarily restrict account',
            color: AppColors.warning,
            onTap: () {
              Get.back();
              controller.suspendUser(
                reportId: report.id,
                userId: report.targetId,
                days: 7,
                reason: report.reason,
              );
            },
          ),
          _ActionTile(
            icon: Icons.block_rounded,
            label: 'Permanent Ban',
            subtitle: 'Permanently remove from platform',
            color: AppColors.error,
            onTap: () {
              Get.back();
              _confirmBan(context, report, controller);
            },
          ),
        ],
      ),
    );
  }

  void _confirmBan(
    BuildContext context,
    ReportModel report,
    ModerationController controller,
  ) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          '⚠️ Confirm Permanent Ban',
          style: TextStyle(color: AppColors.white, fontSize: 16),
        ),
        content: Text(
          'Are you sure you want to permanently ban "${report.targetName}"? This action cannot be undone.',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child:
                const Text('Cancel', style: TextStyle(color: AppColors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.banUser(
                reportId: report.id,
                userId: report.targetId,
                reason: report.reason,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Ban User'),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color, size: 18),
          ],
        ),
      ),
    );
  }
}
