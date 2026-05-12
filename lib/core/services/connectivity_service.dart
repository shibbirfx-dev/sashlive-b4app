import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import 'offline_queue_service.dart';

/// Monitors network connectivity and flushes the offline queue on reconnect.
class ConnectivityService extends GetxService {
  final RxBool isConnected = true.obs;
  final Connectivity _connectivity = Connectivity();
  final RxList<Map<String, dynamic>> offlineQueue =
      <Map<String, dynamic>>[].obs;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _checkConnectivity();
    _subscription = _connectivity.onConnectivityChanged.listen(
      (List<ConnectivityResult> result) => _updateStatus(result),
    );
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }

  Future<void> _checkConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    _updateStatus(result);
  }

  void _updateStatus(List<ConnectivityResult> result) {
    final connected =
        result.isNotEmpty && result.any((r) => r != ConnectivityResult.none);
    final wasOffline = !isConnected.value;
    isConnected.value = connected;

    // Guard: do not show snackbars before the GetX overlay system is ready.
    // Get.context is null during the very first connectivity check at startup.
    if (Get.context == null) return;

    if (!connected) {
      Get.snackbar(
        'No Internet',
        'You are offline. Actions will be queued.',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        duration: const Duration(seconds: 3),
        snackPosition: SnackPosition.TOP,
      );
    } else if (wasOffline && connected) {
      Get.snackbar(
        'Back Online',
        'Connection restored',
        backgroundColor: AppColors.success,
        colorText: AppColors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
      );
      // Flush persisted offline queue
      _flushOfflineQueue();
      // Also flush the Hive-backed queue
      if (Get.isRegistered<OfflineQueueService>()) {
        Get.find<OfflineQueueService>().flush();
      }
    }
  }

  /// Add an action to the in-memory offline queue.
  void queueAction(String type, Map<String, dynamic> data) {
    offlineQueue.add({
      'type': type,
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Flush in-memory offline queue when connection is restored.
  Future<void> _flushOfflineQueue() async {
    if (offlineQueue.isEmpty) return;
    final count = offlineQueue.length;
    final processed = <int>[];

    for (int i = 0; i < offlineQueue.length; i++) {
      final action = offlineQueue[i];
      final type = action['type'] as String? ?? '';
      try {
        switch (type) {
          case 'send_message':
          case 'like_post':
          case 'follow_user':
          case 'send_gift':
            // These are handled by the Hive-backed OfflineQueueService.
            // Mark as processed here so we don't double-process.
            processed.add(i);
            break;
          default:
            processed.add(i);
        }
      } catch (e) {
        debugPrint('[ConnectivityService] Failed to process action $type: $e');
      }
    }

    for (final i in processed.reversed) {
      offlineQueue.removeAt(i);
    }

    if (count > 0) {
      Get.snackbar(
        'Synced',
        '$count queued action${count > 1 ? 's' : ''} processed',
        backgroundColor: AppColors.success,
        colorText: AppColors.white,
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Widget to show offline banner — embed in Scaffold body.
  Widget offlineBanner() {
    return Obx(() {
      if (isConnected.value) return const SizedBox.shrink();
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        color: AppColors.error,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, color: AppColors.white, size: 16),
            const SizedBox(width: 8),
            const Text(
              'No internet connection',
              style: TextStyle(color: AppColors.white, fontSize: 12),
            ),
            if (offlineQueue.isNotEmpty) ...[
              const SizedBox(width: 8),
              Obx(() => Text(
                    '(${offlineQueue.length} queued)',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  )),
            ],
          ],
        ),
      );
    });
  }
}
