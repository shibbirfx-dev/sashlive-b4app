import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../mock/mock_service.dart';
import '../models/report_model.dart';
import './offline_queue_service.dart';
import 'parse_repository.dart';

/// ModerationService — handles all admin/moderator actions:
/// - Fetching and resolving reports
/// - Banning / suspending / warning users
/// - Removing flagged content (posts, comments, live streams)
/// - Tracking moderation audit log
class ModerationService extends GetxService {
  ParseRepository get _parseRepo => ParseRepository.to;
  final _offlineQueue = Get.find<OfflineQueueService>();


  // ── Report management ──────────────────────────────────────────────────────

  /// Fetch all pending reports (admin only)
  Future<List<ReportModel>> fetchPendingReports() async {
    if (MockService.enabled) {
      return _mockReports.where((r) => r.status == 'pending').toList();
    }
    try {
      final docs = await _parseRepo.getCollection(
        'reports',
        filters: {'status': 'pending'},
        orderBy: 'createdAt',
        descending: true,
        limit: 50,
      );
      return docs
          .map((d) => ReportModel.fromMap(d..['id'] = d['objectId']))
          .toList();
    } catch (e) {
      debugPrint('[ModerationService] fetchPendingReports error: $e');
      return [];
    }
  }

  /// Fetch all reports (any status) for a given target
  Future<List<ReportModel>> fetchReportsForTarget(String targetId) async {
    if (MockService.enabled) {
      return _mockReports.where((r) => r.targetId == targetId).toList();
    }
    try {
      final docs = await _parseRepo.getCollection(
        'reports',
        filters: {'targetId': targetId},
        orderBy: 'createdAt',
        descending: true,
      );
      return docs
          .map((d) => ReportModel.fromMap(d..['id'] = d['objectId']))
          .toList();
    } catch (e) {
      debugPrint('[ModerationService] fetchReportsForTarget error: $e');
      return [];
    }
  }

  /// Resolve a report with a given action
  Future<bool> resolveReport({
    required String reportId,
    required String reviewedBy,
    required String
        action, // 'warn' | 'suspend' | 'ban' | 'dismiss' | 'remove_content'
    String? note,
  }) async {
    if (MockService.enabled) {
      final idx = _mockReports.indexWhere((r) => r.id == reportId);
      if (idx != -1) {
        _mockReports[idx] = _mockReports[idx].copyWith(
          status: action == 'dismiss' ? 'dismissed' : 'resolved',
          reviewedAt: DateTime.now(),
        );
      }
      return true;
    }
    try {
      final data = {
        'status': action == 'dismiss' ? 'dismissed' : 'resolved',
        'reviewedBy': reviewedBy,
        'reviewAction': action,
        'reviewNote': note,
        'reviewedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      };
      await _parseRepo.update('reports', reportId, data);
      return true;
    } catch (e) {
      debugPrint('[ModerationService] resolveReport error, enqueuing: $e');
      await _offlineQueue.enqueue(
        operation: 'update',
        collection: 'reports',
        docId: reportId,
        data: {
          'status': action == 'dismiss' ? 'dismissed' : 'resolved',
          'reviewedBy': reviewedBy,
          'reviewAction': action,
          'reviewNote': note,
          'reviewedAt': DateTime.now().millisecondsSinceEpoch,
        },
      );
      return true; // Return true as it's enqueued
    }
  }

  // ── User moderation actions ────────────────────────────────────────────────

  /// Warn a user — adds a warning to their profile
  Future<bool> warnUser({
    required String userId,
    required String reason,
    required String moderatorId,
  }) async {
    if (MockService.enabled) {
      debugPrint('[ModerationService] MOCK: warn user $userId — $reason');
      return true;
    }
    try {
      final userData = await _parseRepo.getById('users', userId);
      final currentWarnings = (userData?['warnings'] as int? ?? 0);
      
      final data = {
        'warnings': currentWarnings + 1,
        'lastWarningReason': reason,
        'lastWarningAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      };
      await _parseRepo.update('users', userId, data);
      await _logAction(
        userId: userId,
        action: 'warn',
        reason: reason,
        moderatorId: moderatorId,
      );
      return true;
    } catch (e) {
      debugPrint('[ModerationService] warnUser error, enqueuing: $e');
      await _offlineQueue.enqueue(
        operation: 'update',
        collection: 'users',
        docId: userId,
        data: {
          'lastWarningReason': reason,
          'lastWarningAt': DateTime.now().millisecondsSinceEpoch,
        },
      );
      return true;
    }
  }

  /// Suspend a user for a given number of days
  Future<bool> suspendUser({
    required String userId,
    required int days,
    required String reason,
    required String moderatorId,
  }) async {
    if (MockService.enabled) {
      debugPrint(
          '[ModerationService] MOCK: suspend user $userId for $days days');
      return true;
    }
    try {
      final until = DateTime.now().add(Duration(days: days));
      final data = {
        'isSuspended': true,
        'suspendedUntil': {'__type': 'Date', 'iso': until.toIso8601String()},
        'suspensionReason': reason,
      };
      await _parseRepo.update('users', userId, data);
      await _logAction(
        userId: userId,
        action: 'suspend',
        reason: reason,
        moderatorId: moderatorId,
        meta: {'days': days, 'until': until.toIso8601String()},
      );
      return true;
    } catch (e) {
      debugPrint('[ModerationService] suspendUser error, enqueuing: $e');
      final until = DateTime.now().add(Duration(days: days));
      await _offlineQueue.enqueue(
        operation: 'update',
        collection: 'users',
        docId: userId,
        data: {
          'isSuspended': true,
          'suspendedUntil': until.millisecondsSinceEpoch,
          'suspensionReason': reason,
        },
      );
      return true;
    }
  }

  /// Permanently ban a user
  Future<bool> banUser({
    required String userId,
    required String reason,
    required String moderatorId,
  }) async {
    if (MockService.enabled) {
      debugPrint('[ModerationService] MOCK: ban user $userId');
      return true;
    }
    try {
      final data = {
        'isBanned': true,
        'bannedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        'banReason': reason,
      };
      await _parseRepo.update('users', userId, data);
      await _logAction(
        userId: userId,
        action: 'ban',
        reason: reason,
        moderatorId: moderatorId,
      );
      return true;
    } catch (e) {
      debugPrint('[ModerationService] banUser error, enqueuing: $e');
      await _offlineQueue.enqueue(
        operation: 'update',
        collection: 'users',
        docId: userId,
        data: {
          'isBanned': true,
          'bannedAt': DateTime.now().millisecondsSinceEpoch,
          'banReason': reason,
        },
      );
      return true;
    }
  }

  /// Lift a ban or suspension
  Future<bool> unbanUser({
    required String userId,
    required String moderatorId,
  }) async {
    if (MockService.enabled) {
      debugPrint('[ModerationService] MOCK: unban user $userId');
      return true;
    }
    try {
      await _parseRepo.update('users', userId, {
        'isBanned': false,
        'isSuspended': false,
        'suspendedUntil': null,
        'banReason': null,
      });
      await _logAction(
        userId: userId,
        action: 'unban',
        reason: 'Lifted by moderator',
        moderatorId: moderatorId,
      );
      return true;
    } catch (e) {
      debugPrint('[ModerationService] unbanUser error: $e');
      return false;
    }
  }

  // ── Content removal ────────────────────────────────────────────────────────

  /// Remove a piece of content (post, comment, live, etc.)
  Future<bool> removeContent({
    required String contentId,
    required String contentType, // 'post' | 'comment' | 'live' | 'vlog'
    required String reason,
    required String moderatorId,
  }) async {
    if (MockService.enabled) {
      debugPrint('[ModerationService] MOCK: remove $contentType $contentId');
      return true;
    }
    try {
      final collection = _collectionForType(contentType);
      if (collection == null) return false;
      await _parseRepo.update(collection, contentId, {
        'isRemoved': true,
        'removedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        'removalReason': reason,
        'removedBy': moderatorId,
      });
      await _logAction(
        userId: contentId,
        action: 'remove_content',
        reason: reason,
        moderatorId: moderatorId,
        meta: {'contentType': contentType},
      );
      return true;
    } catch (e) {
      debugPrint('[ModerationService] removeContent error: $e');
      return false;
    }
  }

  // ── Audit log ──────────────────────────────────────────────────────────────

  Future<void> _logAction({
    required String userId,
    required String action,
    required String reason,
    required String moderatorId,
    Map<String, dynamic>? meta,
  }) async {
    try {
      await _parseRepo.create('moderation_log', {
        'targetUserId': userId,
        'action': action,
        'reason': reason,
        'moderatorId': moderatorId,
        'meta': meta ?? {},
      });
    } catch (e) {
      debugPrint('[ModerationService] _logAction error: $e');
    }
  }

  /// Fetch recent moderation log entries
  Future<List<Map<String, dynamic>>> fetchAuditLog({int limit = 50}) async {
    if (MockService.enabled) return _mockAuditLog;
    try {
      final docs = await _parseRepo.getCollection(
        'moderation_log',
        orderBy: 'createdAt',
        descending: true,
        limit: limit,
      );
      return docs.map((d) => d..['id'] = d['objectId']).toList();
    } catch (e) {
      debugPrint('[ModerationService] fetchAuditLog error: $e');
      return [];
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  String? _collectionForType(String type) {
    switch (type) {
      case 'post':
        return 'posts';
      case 'comment':
        return 'comments';
      case 'live':
        return 'lives';
      case 'vlog':
        return 'vlogs';
      default:
        return null;
    }
  }

  // ── Mock data ──────────────────────────────────────────────────────────────

  static final List<ReportModel> _mockReports = [
    ReportModel(
      id: 'rpt_001',
      reporterId: 'user_002',
      reporterName: 'Alex Kim',
      targetId: 'user_003',
      targetType: 'user',
      targetName: 'BadActor99',
      reason: 'harassment',
      description: 'Sending threatening messages in live chat.',
      evidenceUrls: [],
      blockUser: true,
      status: 'pending',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    ReportModel(
      id: 'rpt_002',
      reporterId: 'user_004',
      reporterName: 'Maria Santos',
      targetId: 'post_abc',
      targetType: 'post',
      targetName: 'Suspicious Post',
      reason: 'spam',
      description: 'Posting scam links repeatedly.',
      evidenceUrls: [],
      blockUser: false,
      status: 'pending',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    ReportModel(
      id: 'rpt_003',
      reporterId: 'user_005',
      reporterName: 'James Lee',
      targetId: 'user_006',
      targetType: 'user',
      targetName: 'FakeProfile123',
      reason: 'fake',
      description: 'Impersonating a celebrity.',
      evidenceUrls: [],
      blockUser: false,
      status: 'pending',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ReportModel(
      id: 'rpt_004',
      reporterId: 'user_007',
      reporterName: 'Sara Chen',
      targetId: 'live_xyz',
      targetType: 'live',
      targetName: 'Live Stream #4521',
      reason: 'inappropriate',
      description: 'Inappropriate content during live stream.',
      evidenceUrls: [],
      blockUser: true,
      status: 'resolved',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      reviewedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ReportModel(
      id: 'rpt_005',
      reporterId: 'user_008',
      reporterName: 'Tom Wilson',
      targetId: 'user_009',
      targetType: 'user',
      targetName: 'HateSpeaker',
      reason: 'hate',
      description: 'Using discriminatory language in comments.',
      evidenceUrls: [],
      blockUser: true,
      status: 'pending',
      createdAt: DateTime.now().subtract(const Duration(hours: 8)),
    ),
  ];

  static final List<Map<String, dynamic>> _mockAuditLog = [
    {
      'id': 'log_001',
      'targetUserId': 'user_010',
      'action': 'ban',
      'reason': 'Repeated harassment violations',
      'moderatorId': 'admin_001',
      'meta': {},
      'timestamp':
          DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
    },
    {
      'id': 'log_002',
      'targetUserId': 'user_011',
      'action': 'suspend',
      'reason': 'Spam content',
      'moderatorId': 'admin_001',
      'meta': {'days': 7},
      'timestamp':
          DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
    },
    {
      'id': 'log_003',
      'targetUserId': 'post_def',
      'action': 'remove_content',
      'reason': 'Inappropriate image',
      'moderatorId': 'admin_002',
      'meta': {'contentType': 'post'},
      'timestamp':
          DateTime.now().subtract(const Duration(hours: 6)).toIso8601String(),
    },
    {
      'id': 'log_004',
      'targetUserId': 'user_012',
      'action': 'warn',
      'reason': 'First-time minor violation',
      'moderatorId': 'admin_001',
      'meta': {},
      'timestamp':
          DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    },
  ];
}
