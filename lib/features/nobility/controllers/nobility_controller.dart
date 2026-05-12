import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../wallet/controllers/wallet_controller.dart';

class NobilityController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;
  final Rx<Map<String, dynamic>?> currentNobility =
      Rx<Map<String, dynamic>?>(null);
  final RxBool isLoading = false.obs;

  bool get _isMock => MockService.enabled;

  final List<Map<String, dynamic>> nobilityTiers = [
    {
      'level': 1,
      'name': 'Baron',
      'price': 1000,
      'color': const Color(0xFFC0C0C0),
    },
    {
      'level': 2,
      'name': 'Viscount',
      'price': 2000,
      'color': const Color(0xFF32CD32),
    },
    {
      'level': 3,
      'name': 'Earl',
      'price': 4000,
      'color': const Color(0xFF00CED1),
    },
    {
      'level': 4,
      'name': 'Marquis',
      'price': 8000,
      'color': const Color(0xFF4169E1),
    },
    {
      'level': 5,
      'name': 'Duke',
      'price': 15000,
      'color': const Color(0xFF9370DB),
    },
    {
      'level': 6,
      'name': 'King',
      'price': 30000,
      'color': const Color(0xFFFFD700),
    },
    {
      'level': 7,
      'name': 'Emperor',
      'price': 50000,
      'color': const Color(0xFFFF0000),
    },
  ];

  @override
  void onInit() {
    super.onInit();
    ever(Get.find<AuthController>().currentUser, (user) {
      if (user != null) loadNobilityStatus();
    });
    if (Get.find<AuthController>().currentUser.value != null) {
      loadNobilityStatus();
    }
  }

  Future<void> loadNobilityStatus() async {
    try {
      isLoading.value = true;
      if (_isMock) {
        // Mock: no active nobility by default
        currentNobility.value = null;
        return;
      }
      await _loadFromParse();
    } catch (e) {
      Get.log('NobilityController error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadFromParse() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    try {
      final userData = await _parseRepo.getById('users', user.uid);
      if (userData == null) return;

      final nobilityRank = userData['nobilityRank'] as String?;
      final nobilityExpiry = userData['nobilityExpiry'];

      if (nobilityRank != null && nobilityExpiry != null) {
        final DateTime expiresAt;
        if (nobilityExpiry is DateTime) {
          expiresAt = nobilityExpiry;
        } else if (nobilityExpiry is Map && nobilityExpiry['__type'] == 'Date') {
          expiresAt = DateTime.parse(nobilityExpiry['iso']);
        } else {
          expiresAt = DateTime.now().subtract(const Duration(days: 1));
        }

        if (expiresAt.isAfter(DateTime.now())) {
          final tier = nobilityTiers.firstWhereOrNull(
            (t) =>
                (t['name'] as String).toLowerCase() ==
                nobilityRank.toLowerCase(),
          );
          if (tier != null) {
            currentNobility.value = {
              'level': tier['level'],
              'name': tier['name'],
              'color': tier['color'],
              'daysLeft': expiresAt.difference(DateTime.now()).inDays,
              'expiresAt': _formatDate(expiresAt),
            };
          }
        } else {
          // Expired — clear nobility rank
          await _parseRepo.update('users', user.uid, {
            'nobilityRank': null,
            'nobilityExpiry': null,
          });
        }
      }
    } catch (e) {
      Get.log('[NobilityController] _loadFromParse error: $e');
    }
  }

  Future<void> purchaseNobility(int level, int price) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    if (user.coins < price) {
      Get.snackbar(
        'Insufficient Coins',
        'You need $price coins to purchase this nobility tier',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
      return;
    }

    final tier = nobilityTiers.firstWhere((t) => t['level'] == level);
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          'Confirm Purchase',
          style: TextStyle(color: AppColors.white),
        ),
        content: Text(
          'Purchase ${tier['name']} nobility for $price coins?\nDuration: 30 days',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: tier['color'] as Color,
            ),
            child: const Text('Purchase'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    if (_isMock) {
      currentNobility.value = {
        'level': level,
        'name': tier['name'],
        'color': tier['color'],
        'daysLeft': 30,
        'expiresAt': _formatDate(DateTime.now().add(const Duration(days: 30))),
      };
      Get.snackbar(
        'Success!',
        'You are now a ${tier['name']}!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: tier['color'] as Color,
        colorText: AppColors.white,
        duration: const Duration(seconds: 4),
      );
      return;
    }

    // Production: sequential update pattern
    try {
      final uid = user.uid;
      final expiresAt = DateTime.now().add(const Duration(days: 30));

      final userData = await _parseRepo.getById('users', uid);
      if (userData == null) throw 'User not found';
      
      final currentCoins = (userData['coins'] as int?) ?? 0;
      if (currentCoins < price) throw 'Insufficient coins';

      // Update user nobility
      await _parseRepo.update('users', uid, {
        'coins': currentCoins - price,
        'nobilityRank': tier['name'],
        'nobilityExpiry': {'__type': 'Date', 'iso': expiresAt.toIso8601String()},
      });

      // Record transaction
      await _parseRepo.create('transactions', {
        'userId': uid,
        'type': 'nobility_purchase',
        'amount': -price,
        'description': 'Purchased ${tier['name']} nobility (30 days)',
        'nobilityLevel': level,
      });

      // Sync local wallet
      if (Get.isRegistered<WalletController>()) {
        Get.find<WalletController>().coins.value -= price;
      }

      currentNobility.value = {
        'level': level,
        'name': tier['name'],
        'color': tier['color'],
        'daysLeft': 30,
        'expiresAt': _formatDate(expiresAt),
      };

      Get.snackbar(
        'Success!',
        'You are now a ${tier['name']}!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: tier['color'] as Color,
        colorText: AppColors.white,
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      Get.log('[NobilityController] purchaseNobility error: $e');
      Get.snackbar('Purchase Failed', 'Could not complete purchase: $e',
          backgroundColor: AppColors.error, colorText: AppColors.white);
    }
  }

  Future<void> renewNobility() async {
    if (currentNobility.value == null) return;
    final level = currentNobility.value!['level'] as int;
    final price = nobilityTiers[level - 1]['price'] as int;
    await purchaseNobility(level, price);
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
