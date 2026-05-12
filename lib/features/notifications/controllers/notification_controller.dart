import 'dart:async';
import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart' as app_mock;
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/notification_model.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../wallet/controllers/wallet_controller.dart';

class NotificationController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxInt unreadCount = 0.obs;
  final RxInt unreadMessages = 0.obs; // unread chat messages badge
  final RxString selectedFilter = 'all'.obs;
  final RxBool isLoading = false.obs;

  bool get _isMock => MockService.enabled;
  
  StreamSubscription? _notifSub;
  StreamSubscription? _chatSub;

  @override
  void onInit() {
    super.onInit();
    ever(Get.find<AuthController>().currentUser, (user) {
      if (user != null) loadNotifications();
    });
    if (Get.find<AuthController>().currentUser.value != null) {
      loadNotifications();
    }
  }

  @override
  void onClose() {
    _notifSub?.cancel();
    _chatSub?.cancel();
    super.onClose();
  }

  Future<void> loadNotifications() async {
    isLoading.value = true;
    try {
      if (_isMock) {
        // Extended mock data for better UI testing
        final List<Map<String, dynamic>> mockData = [
          ...app_mock.MockData.notifications,
          {
            'id': 'notif_006',
            'type': 'gift',
            'title': '🎁 Gift Received!',
            'body': 'Sofia 👑 sent you a Sports Car during your live stream.',
            'avatar': 'https://i.pravatar.cc/150?img=9',
            'time': DateTime.now().subtract(const Duration(hours: 2)),
            'isRead': false,
            'action': 'view_live',
          },
          {
            'id': 'notif_007',
            'type': 'live',
            'title': '🔴 Kai 🎵 is Live!',
            'body': 'Kai 🎵 just started a live stream: "Original Songs & Covers"',
            'avatar': 'https://i.pravatar.cc/150?img=12',
            'time': DateTime.now().subtract(const Duration(hours: 3)),
            'isRead': false,
            'action': 'watch_live',
          },
          {
            'id': 'notif_008',
            'type': 'system',
            'title': '✅ Task Completed!',
            'body': 'You completed "Stream for 60 minutes". Claim your 200 SashCoin reward.',
            'avatar': null,
            'time': DateTime.now().subtract(const Duration(hours: 4)),
            'isRead': true,
            'action': 'claim_reward',
            'claimable': true,
            'claimed': false,
          },
        ];
        notifications.assignAll(mockData.map((m) => NotificationModel.fromMap(m)).toList());
        _updateUnreadCount();
        return;
      }
      await _loadFromParse();
    } catch (e) {
      debugPrint('[NotificationController] loadNotifications error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadFromParse() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    try {
      // Real-time listener for notifications
      _notifSub?.cancel();
      _notifSub = _parseRepo.collectionStream(
        'Notification',
        where: [['userId', '==', user.uid]],
        orderBy: 'createdAt',
        descending: true,
        limit: 50,
      ).listen((docs) {
        notifications.assignAll(docs
            .map((d) => NotificationModel.fromMap(d, id: d['objectId']))
            .toList());
        _updateUnreadCount();
      });

      // Real-time listener for unread chat messages badge
      _chatSub?.cancel();
      _chatSub = _parseRepo.collectionStream(
        'Chat',
        where: [['participants', 'arrayContains', user.uid]],
      ).listen((docs) {
        int total = 0;
        for (final data in docs) {
          final unreadMap = (data['unreadCount'] as Map<String, dynamic>?) ?? {};
          total += (unreadMap[user.uid] as int?) ?? 0;
        }
        unreadMessages.value = total;
      });
    } catch (e) {
      debugPrint('[NotificationController] _loadFromParse error: $e');
    }
  }

  void _updateUnreadCount() {
    unreadCount.value = notifications.where((n) => !n.isRead).length;
  }

  Future<void> markAllRead() async {
    for (int i = 0; i < notifications.length; i++) {
      if (!notifications[i].isRead) {
        notifications[i] = notifications[i].copyWith(isRead: true);
      }
    }
    _updateUnreadCount();
    
    if (!_isMock) {
      final user = Get.find<AuthController>().currentUser.value;
      if (user == null) return;
      
      // Batch update in Parse
      for (final notif in notifications) {
        if (notif.isRead) {
            _parseRepo.update('Notification', notif.id, {'isRead': true});
        }
      }
    }
  }

  void markRead(String notifId) {
    final idx = notifications.indexWhere((n) => n.id == notifId);
    if (idx != -1 && !notifications[idx].isRead) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
      _updateUnreadCount();
      
      if (!_isMock) {
        _parseRepo.update('Notification', notifId, {'isRead': true});
      }
    }
  }

  Future<void> claimReward(String notifId) async {
    final idx = notifications.indexWhere((n) => n.id == notifId);
    if (idx != -1) {
      final notif = notifications[idx];
      if (notif.claimable && !notif.claimed) {
        notifications[idx] = notif.copyWith(claimed: true, isRead: true);
        _updateUnreadCount();

        // In a real app, this would involve a Cloud Function for wallet update
        if (!_isMock) {
           await _parseRepo.update('Notification', notifId, {'claimed': true, 'isRead': true});
           // Wallet update should be handled server-side or via Cloud Function
        }

        if (Get.isRegistered<WalletController>()) {
          Get.find<WalletController>().coins.value += 200;
        }

        Get.snackbar(
          'Reward Claimed!',
          '200 SashCoins added to your wallet.',
          backgroundColor: const Color(0xFF4CAF50),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  void sendNotification({
    required String title,
    required String body,
    required String type,
  }) {
    final newNotif = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      type: type,
      isRead: false,
      time: DateTime.now(),
    );
    notifications.insert(0, newNotif);
    _updateUnreadCount();

    if (!_isMock) {
      final user = Get.find<AuthController>().currentUser.value;
      if (user == null) return;
      
      // Save notification to DB
      _parseRepo.create('Notification', {
        ...newNotif.toMap(),
        'userId': user.uid,
        'createdAt': DateTime.now(),
      });
      
      // Trigger actual Push Notification via Cloud Code
      ParseCloudFunction('sendPushNotification').execute(parameters: {
        'userId': user.uid,
        'title': title,
        'body': body,
        'data': {'type': type},
      });
    }
  }

  List<NotificationModel> get filteredNotifications {
    if (selectedFilter.value == 'all') return notifications;
    return notifications.where((n) => n.type == selectedFilter.value).toList();
  }
}
