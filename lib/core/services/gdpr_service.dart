import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mock/mock_service.dart';
import '../theme/app_colors.dart';
import 'parse_repository.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

/// GDPR Compliance Service
///
/// Implements:
/// - Right to Access (data export)
/// - Right to Erasure (account + data deletion)
/// - Right to Rectification (data correction)
/// - Data portability (JSON export)
/// - Consent management
class GdprService extends GetxService {
  ParseRepository get _parseRepo => ParseRepository.to;

  final RxBool isDeletingAccount = false.obs;
  final RxBool isExportingData = false.obs;
  final RxDouble deletionProgress = 0.0.obs;


  // ─── Data Export ───────────────────────────────────────────────────────────

  /// Export all user data as a JSON map (Right to Access / Portability)
  Future<Map<String, dynamic>?> exportUserData() async {
    isExportingData.value = true;
    try {
      if (MockService.enabled) {
        await Future.delayed(const Duration(seconds: 2));
        return _buildMockExport();
      }

      final user = await ParseUser.currentUser() as ParseUser?;
      if (user == null) return null;

      final uid = user.objectId!;
      final export = <String, dynamic>{
        'exportedAt': DateTime.now().toIso8601String(),
        'userId': uid,
        'email': user.emailAddress,
        'username': user.username,
      };

      // Profile data
      final userData = await _parseRepo.getDoc('User', uid);
      if (userData != null) {
        export['profile'] = _sanitizeForExport(userData);
      }

      // Posts
      final posts = await _parseRepo.getCollection(
        'posts',
        where: [['authorId', '==', uid]],
        orderBy: 'createdAt',
        descending: true,
        limit: 500,
      );
      export['posts'] =
          posts.map((d) => _sanitizeForExport(d)).toList();

      // Transactions
      final transactions = await _parseRepo.getCollection(
        'transactions',
        where: [['userId', '==', uid]],
        orderBy: 'createdAt',
        descending: true,
        limit: 1000,
      );
      export['transactions'] =
          transactions.map((d) => _sanitizeForExport(d)).toList();

      // Notifications
      final notifications = await _parseRepo.getCollection(
        'notifications',
        where: [['userId', '==', uid]],
        orderBy: 'createdAt',
        descending: true,
        limit: 200,
      );
      export['notifications'] =
          notifications.map((d) => _sanitizeForExport(d)).toList();

      debugPrint('[GDPR] Data export complete for user: $uid');
      return export;
    } catch (e) {
      debugPrint('[GDPR] Export error: $e');
      Get.snackbar('Export Failed', 'Could not export your data: $e',
          backgroundColor: AppColors.error);
      return null;
    } finally {
      isExportingData.value = false;
    }
  }

  /// Convert export data to a formatted JSON string
  String exportToJson(Map<String, dynamic> data) {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(data);
  }

  // ─── Account Deletion ──────────────────────────────────────────────────────

  /// Delete all user data and account (Right to Erasure)
  Future<bool> deleteAccount({String? password}) async {
    if (isDeletingAccount.value) return false;
    isDeletingAccount.value = true;
    deletionProgress.value = 0.0;

    try {
      if (MockService.enabled) {
        await _simulateMockDeletion();
        return true;
      }

      final user = await ParseUser.currentUser() as ParseUser?;
      if (user == null) return false;

      final uid = user.objectId!;

      // Step 1: Delete data in flat collections (20%)
      deletionProgress.value = 0.2;
      await _deleteUserDataFromCollections(uid);

      // Step 2: Delete posts (40%)
      deletionProgress.value = 0.4;
      await _deleteUserPosts(uid);

      // Step 3: Delete live streams (60%)
      deletionProgress.value = 0.6;
      await _deleteUserLiveStreams(uid);

      // Step 4: Delete user document (80%)
      deletionProgress.value = 0.8;
      await _parseRepo.deleteDoc('_User', uid);

      // Step 5: Logout and Clear local data (100%)
      await user.logout();
      deletionProgress.value = 1.0;
      await _clearLocalData();

      debugPrint('[GDPR] Account deleted for user: $uid');
      return true;
    } catch (e) {
      debugPrint('[GDPR] Account deletion error: $e');
      Get.snackbar('Deletion Failed', 'Could not delete account: $e',
          backgroundColor: AppColors.error);
      return false;
    } finally {
      isDeletingAccount.value = false;
      deletionProgress.value = 0.0;
    }
  }

  // ─── Consent Management ────────────────────────────────────────────────────

  /// Save user consent preferences
  Future<void> saveConsent({
    required bool analytics,
    required bool personalizedAds,
    required bool crashReports,
    required bool marketingEmails,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('consent_analytics', analytics);
      await prefs.setBool('consent_ads', personalizedAds);
      await prefs.setBool('consent_crash', crashReports);
      await prefs.setBool('consent_marketing', marketingEmails);
      await prefs.setString('consent_date', DateTime.now().toIso8601String());

      if (!MockService.enabled) {
        final user = await ParseUser.currentUser() as ParseUser?;
        if (user != null) {
          await _parseRepo.updateDoc('_User', user.objectId!, {
            'consent': {
              'analytics': analytics,
              'personalizedAds': personalizedAds,
              'crashReports': crashReports,
              'marketingEmails': marketingEmails,
              'updatedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
            },
          });
        }
      }

      debugPrint('[GDPR] Consent saved');
    } catch (e) {
      debugPrint('[GDPR] Save consent error: $e');
    }
  }

  /// Load user consent preferences
  Future<Map<String, bool>> loadConsent() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return {
        'analytics': prefs.getBool('consent_analytics') ?? true,
        'personalizedAds': prefs.getBool('consent_ads') ?? false,
        'crashReports': prefs.getBool('consent_crash') ?? true,
        'marketingEmails': prefs.getBool('consent_marketing') ?? false,
      };
    } catch (e) {
      return {
        'analytics': true,
        'personalizedAds': false,
        'crashReports': true,
        'marketingEmails': false,
      };
    }
  }

  /// Check if user has given consent (first launch)
  Future<bool> hasGivenConsent() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('consent_date');
  }

  // ─── Data Rectification ────────────────────────────────────────────────────

  /// Request data correction (sends to admin review queue)
  Future<bool> requestDataCorrection({
    required String field,
    required String currentValue,
    required String requestedValue,
    required String reason,
  }) async {
    try {
      if (MockService.enabled) {
        Get.snackbar('Request Submitted',
            'Your data correction request has been submitted',
            backgroundColor: AppColors.success);
        return true;
      }

      final user = await ParseUser.currentUser() as ParseUser?;
      if (user == null) return false;

      await _parseRepo.addDoc('data_correction_requests', {
        'userId': user.objectId,
        'field': field,
        'currentValue': currentValue,
        'requestedValue': requestedValue,
        'reason': reason,
        'status': 'pending',
      });

      Get.snackbar('Request Submitted',
          'Your data correction request will be reviewed within 30 days',
          backgroundColor: AppColors.success);
      return true;
    } catch (e) {
      debugPrint('[GDPR] Data correction request error: $e');
      return false;
    }
  }

  // ─── Private Helpers ───────────────────────────────────────────────────────

  Future<void> _deleteUserDataFromCollections(String uid) async {
    final collections = [
      'transactions',
      'notifications',
      'blocked_users',
      'user_following',
    ];

    for (final collection in collections) {
      final docs = await _parseRepo.getCollection(
        collection,
        where: [[collection == 'blocked_users' || collection == 'user_following' ? 'followerId' : 'userId', '==', uid]],
      );
      
      for (final doc in docs) {
        await _parseRepo.deleteDoc(collection, doc['objectId']);
      }
    }
  }

  Future<void> _deleteUserPosts(String uid) async {
    final docs = await _parseRepo.getCollection(
      'posts',
      where: [['authorId', '==', uid]],
    );

    for (final doc in docs) {
      await _parseRepo.deleteDoc('posts', doc['objectId']);
    }
  }

  Future<void> _deleteUserLiveStreams(String uid) async {
    final docs = await _parseRepo.getCollection(
      'lives',
      where: [['hostId', '==', uid]],
    );

    for (final doc in docs) {
      await _parseRepo.updateDoc('lives', doc['objectId'], {
        'status': 'deleted',
        'hostId': 'deleted_user',
      });
    }
  }

  Future<void> _clearLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<void> _simulateMockDeletion() async {
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 200));
      deletionProgress.value = i / 10;
    }
    await _clearLocalData();
    Get.snackbar('Account Deleted',
        'Your account and all data have been permanently deleted',
        backgroundColor: AppColors.success);
  }

  Map<String, dynamic> _buildMockExport() => {
        'exportedAt': DateTime.now().toIso8601String(),
        'userId': 'mock_user_001',
        'email': 'user@example.com',
        'displayName': 'Mock User',
        'profile': {
          'username': 'mockuser',
          'level': 12,
          'coins': 5000,
          'followers': 1234,
          'following': 567,
          'createdAt': '2024-01-01T00:00:00Z',
        },
        'posts': [
          {
            'id': 'post_001',
            'content': 'Hello world!',
            'likes': 42,
            'createdAt': '2024-06-01T12:00:00Z',
          }
        ],
        'transactions': [
          {
            'type': 'purchase',
            'amount': 1000,
            'description': 'Purchased 1000 coins',
            'createdAt': '2024-06-01T10:00:00Z',
          }
        ],
        'notifications': [],
      };

  /// Remove sensitive fields from export data
  Map<String, dynamic> _sanitizeForExport(Map<String, dynamic> data) {
    final sanitized = Map<String, dynamic>.from(data);
    // Remove internal/sensitive fields
    sanitized.remove('fcmToken');
    sanitized.remove('password');
    sanitized.remove('pinHash');
    sanitized.remove('walletPin');
    
    // Ensure all dates are strings
    sanitized.forEach((key, value) {
      if (value is Map && value['__type'] == 'Date') {
        sanitized[key] = value['iso'];
      }
    });
    
    return sanitized;
  }
}
