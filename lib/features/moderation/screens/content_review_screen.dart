import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/moderation_controller.dart';

/// Content Review Screen — shows flagged posts, lives, and vlogs
/// that have been reported and need content-level action.
class ContentReviewScreen extends StatelessWidget {
  const ContentReviewScreen({super.key});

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
          'Content Review',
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
      body: Obx(() {
        if (ctrl.isLoadingReports.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        // Filter to content-type reports only
        final contentReports = ctrl.pendingReports
            .where((r) =>
                r.targetType == 'post' ||
                r.targetType == 'live' ||
                r.targetType == 'vlog' ||
                r.targetType == 'comment')
            .toList();

        if (contentReports.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('✅', style: TextStyle(fontSize: 56)),
                SizedBox(height: 16),
                Text(
                  'No Flagged Content',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'All content is clean',
                  style: TextStyle(color: AppColors.grey, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          itemCount: contentReports.length,
          itemBuilder: (_, i) {
            final report = contentReports[i];
            return _ContentReviewCard(
              report: report,
              onRemove: () => ctrl.removeContent(
                reportId: report.id,
                contentId: report.targetId,
                contentType: report.targetType,
                reason: report.reason,
              ),
              onDismiss: () => ctrl.dismissReport(report.id),
              onWarnAuthor: () => ctrl.warnUser(
                reportId: report.id,
                userId: report.reporterId,
                reason: report.reason,
              ),
            );
          },
        );
      }),
    );
  }
}

class _ContentReviewCard extends StatelessWidget {
  final dynamic report;
  final VoidCallback onRemove;
  final VoidCallback onDismiss;
  final VoidCallback onWarnAuthor;

  const _ContentReviewCard({
    required this.report,
    required this.onRemove,
    required this.onDismiss,
    required this.onWarnAuthor,
  });

  IconData get _typeIcon {
    switch (report.targetType as String) {
      case 'post':
        return Icons.article_rounded;
      case 'live':
        return Icons.live_tv_rounded;
      case 'vlog':
        return Icons.videocam_rounded;
      case 'comment':
        return Icons.comment_rounded;
      default:
        return Icons.flag_rounded;
    }
  }

  Color get _typeColor {
    switch (report.targetType as String) {
      case 'live':
        return AppColors.error;
      case 'post':
        return AppColors.info;
      case 'vlog':
        return AppColors.secondary;
      default:
        return AppColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _typeColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Content type header
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            decoration: BoxDecoration(
              color: _typeColor.withValues(alpha: 0.06),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              children: [
                Icon(_typeIcon, color: _typeColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  (report.targetType as String).toUpperCase(),
                  style: TextStyle(
                    color: _typeColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    (report.reason as String).toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content info
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.targetName as String,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Reported by ${report.reporterName}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                if (report.description != null &&
                    (report.description as String).isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    report.description as String,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          // Action buttons
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: _SmallButton(
                    label: 'Dismiss',
                    color: AppColors.grey,
                    onTap: onDismiss,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SmallButton(
                    label: 'Warn Author',
                    color: AppColors.warning,
                    onTap: onWarnAuthor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SmallButton(
                    label: 'Remove',
                    color: AppColors.error,
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      onRemove();
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SmallButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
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
