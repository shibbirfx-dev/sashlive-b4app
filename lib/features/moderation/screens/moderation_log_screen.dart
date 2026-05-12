import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/moderation_controller.dart';

/// Moderation Log Screen — full audit trail of all moderation actions.
class ModerationLogScreen extends StatelessWidget {
  const ModerationLogScreen({super.key});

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
          'Audit Log',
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
            onPressed: ctrl.loadAuditLog,
          ),
        ],
      ),
      body: Obx(() {
        if (ctrl.isLoadingLog.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (ctrl.auditLog.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('📋', style: TextStyle(fontSize: 56)),
                SizedBox(height: 16),
                Text(
                  'No Actions Yet',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Moderation actions will appear here',
                  style: TextStyle(color: AppColors.grey, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: ctrl.loadAuditLog,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            itemCount: ctrl.auditLog.length,
            itemBuilder: (_, i) => _AuditLogEntry(entry: ctrl.auditLog[i]),
          ),
        );
      }),
    );
  }
}

class _AuditLogEntry extends StatelessWidget {
  final Map<String, dynamic> entry;

  const _AuditLogEntry({required this.entry});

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
      case 'dismiss':
        return AppColors.grey;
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
      case 'dismiss':
        return Icons.close_rounded;
      default:
        return Icons.admin_panel_settings_rounded;
    }
  }

  String get _actionLabel {
    switch (entry['action'] as String?) {
      case 'ban':
        return 'Permanent Ban';
      case 'suspend':
        return 'Suspended';
      case 'warn':
        return 'Warning Issued';
      case 'remove_content':
        return 'Content Removed';
      case 'unban':
        return 'Ban Lifted';
      case 'dismiss':
        return 'Report Dismissed';
      default:
        return (entry['action'] as String? ?? '').toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reason = entry['reason'] as String? ?? '';
    final targetId = entry['targetUserId'] as String? ?? '';
    final moderatorId = entry['moderatorId'] as String? ?? '';
    final meta = entry['meta'] as Map<String, dynamic>? ?? {};
    final timestamp = entry['timestamp'];
    String timeStr = '';
    if (timestamp is String) {
      try {
        timeStr = _formatDate(DateTime.parse(timestamp));
      } catch (_) {}
    } else if (timestamp != null && timestamp.runtimeType.toString() == 'Timestamp') {
      try {
        timeStr = _formatDate((timestamp as dynamic).toDate());
      } catch (_) {}
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _actionColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _actionColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(_actionIcon, color: _actionColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _actionColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _actionLabel,
                        style: TextStyle(
                          color: _actionColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      timeStr,
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _InfoRow(label: 'Target', value: targetId),
                _InfoRow(label: 'Reason', value: reason),
                _InfoRow(label: 'By', value: moderatorId),
                if (meta.containsKey('days'))
                  _InfoRow(label: 'Duration', value: '${meta['days']} days'),
                if (meta.containsKey('contentType'))
                  _InfoRow(
                    label: 'Content',
                    value: meta['contentType'] as String,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: AppColors.grey,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
