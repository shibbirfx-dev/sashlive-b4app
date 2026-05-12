import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/vip_model.dart';
import 'package:sashlive/core/services/revenue_cat_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../wallet/controllers/wallet_controller.dart';

class VipController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;

  bool get _isMock => MockService.enabled;

  // State
  final RxInt currentVipLevel = 0.obs;
  final RxBool isVip = false.obs;
  final Rx<DateTime?> vipExpiresAt = Rx<DateTime?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isPurchasing = false.obs;
  final RxList<VipModel> vipTiers = <VipModel>[].obs;
  final RxList<String> activePrivileges = <String>[].obs;

  // Subscription status
  final RxBool hasMonthlySubscription = false.obs;
  final RxBool hasYearlySubscription = false.obs;

  @override
  void onInit() {
    super.onInit();
    vipTiers.value = VipModel.getDefaultLevels();
    ever(Get.find<AuthController>().currentUser, (user) {
      if (user != null) {
        currentVipLevel.value = user.vipLevel;
        isVip.value = user.vipLevel > 0;
        _loadActivePrivileges();
      }
    });
    final user = Get.find<AuthController>().currentUser.value;
    if (user != null) {
      currentVipLevel.value = user.vipLevel;
      isVip.value = user.vipLevel > 0;
      _loadVipStatus();
    }
  }

  // ─── Load ──────────────────────────────────────────────────────────────────

  Future<void> _loadVipStatus() async {
    isLoading.value = true;
    try {
      if (_isMock) {
        _loadMockVipStatus();
        return;
      }

      final uid = Get.find<AuthController>().currentUser.value?.uid;
      if (uid == null) return;

      final userData = await _parseRepo.getById('users', uid);
      if (userData == null) return;

      currentVipLevel.value = (userData['vipLevel'] as num?)?.toInt() ?? 0;
      isVip.value = currentVipLevel.value > 0;

      final expiresMap = userData['vipExpiresAt'] as Map?;
      if (expiresMap != null && expiresMap['__type'] == 'Date') {
        final date = DateTime.parse(expiresMap['iso']);
        vipExpiresAt.value = date;
        // Check if expired
        if (date.isBefore(DateTime.now())) {
          await _expireVip(uid);
        }
      }

      // Check RevenueCat subscriptions
      if (Get.isRegistered<RevenueCatService>()) {
        final rcService = Get.find<RevenueCatService>();
        hasMonthlySubscription.value =
            rcService.activeEntitlements.contains('vip_monthly');
        hasYearlySubscription.value =
            rcService.activeEntitlements.contains('vip_yearly');
      }

      _loadActivePrivileges();
    } catch (e) {
      debugPrint('[VipController] _loadVipStatus error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _loadMockVipStatus() {
    final user = Get.find<AuthController>().currentUser.value;
    currentVipLevel.value = user?.vipLevel ?? 0;
    isVip.value = currentVipLevel.value > 0;
    if (isVip.value) {
      vipExpiresAt.value = DateTime.now().add(const Duration(days: 30));
    }
    _loadActivePrivileges();
  }

  void _loadActivePrivileges() {
    if (currentVipLevel.value <= 0) {
      activePrivileges.clear();
      return;
    }
    final tier =
        vipTiers.firstWhereOrNull((t) => t.level == currentVipLevel.value);
    activePrivileges.value = tier?.privileges ?? [];
  }

  // ─── Purchase ──────────────────────────────────────────────────────────────

  /// Purchase VIP with coins (one-time, 30-day duration)
  Future<bool> purchaseVipWithCoins(int vipLevel) async {
    if (isPurchasing.value) return false;

    final tier = vipTiers.firstWhereOrNull((t) => t.level == vipLevel);
    if (tier == null) return false;

    isPurchasing.value = true;
    try {
      final wallet = Get.find<WalletController>();

      if (wallet.coins.value < tier.monthlyPrice) {
        Get.snackbar(
          'Insufficient Coins',
          'You need ${tier.monthlyPrice} coins for ${tier.name}',
          backgroundColor: AppColors.error,
          colorText: AppColors.white,
        );
        return false;
      }

      if (_isMock) {
        wallet.coins.value -= tier.monthlyPrice;
        Get.find<MockService>().deductCoins(tier.monthlyPrice);
        await _applyVip(vipLevel, duration: const Duration(days: 30));
        return true;
      }

      // Production: sequential updates
      final uid = Get.find<AuthController>().currentUser.value?.uid;
      if (uid == null) return false;

      final userData = await _parseRepo.getById('users', uid);
      if (userData == null) return false;
      
      final currentCoins = (userData['coins'] as num?)?.toInt() ?? 0;
      if (currentCoins < tier.monthlyPrice) throw 'Insufficient coins';

      final expiresAt = DateTime.now().add(const Duration(days: 30));
      
      // 1. Update user
      await _parseRepo.update('users', uid, {
        'coins': currentCoins - tier.monthlyPrice,
        'vipLevel': vipLevel,
        'vipExpiresAt': {'__type': 'Date', 'iso': expiresAt.toIso8601String()},
      });

      // 2. Log transaction
      await _parseRepo.create('transactions', {
        'userId': uid,
        'type': 'vip_purchase',
        'amount': -tier.monthlyPrice,
        'description': 'VIP ${tier.name} (30 days)',
        'vipLevel': vipLevel,
        'createdAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      });

      await _applyVip(vipLevel, duration: const Duration(days: 30));
      return true;
    } catch (e) {
      debugPrint('[VipController] purchaseVipWithCoins error: $e');
      Get.snackbar('Purchase Failed', 'Could not complete VIP purchase: $e',
          backgroundColor: AppColors.error);
      return false;
    } finally {
      isPurchasing.value = false;
    }
  }

  /// Purchase VIP via IAP subscription (RevenueCat)
  Future<bool> purchaseVipSubscription(String packageId, int vipLevel) async {
    if (isPurchasing.value) return false;
    isPurchasing.value = true;

    try {
      if (_isMock) {
        await _applyVip(vipLevel, duration: const Duration(days: 30));
        return true;
      }

      if (!Get.isRegistered<RevenueCatService>()) {
        Get.snackbar('Error', 'Payment service not available');
        return false;
      }

      final result =
          await Get.find<RevenueCatService>().purchasePackage(packageId);
      if (!result.success) {
        Get.snackbar('Purchase Failed', result.error ?? 'Unknown error',
            backgroundColor: AppColors.error);
        return false;
      }

      await _applyVip(vipLevel, duration: const Duration(days: 30));
      return true;
    } catch (e) {
      debugPrint('[VipController] purchaseVipSubscription error: $e');
      return false;
    } finally {
      isPurchasing.value = false;
    }
  }

  Future<void> _applyVip(int level, {required Duration duration}) async {
    final expiresAt = DateTime.now().add(duration);
    currentVipLevel.value = level;
    isVip.value = true;
    vipExpiresAt.value = expiresAt;
    _loadActivePrivileges();

    // Update auth controller user
    final authCtrl = Get.find<AuthController>();
    if (authCtrl.currentUser.value != null) {
      authCtrl.currentUser.value =
          authCtrl.currentUser.value!.copyWith(vipLevel: level);
    }

    final tier = vipTiers.firstWhereOrNull((t) => t.level == level);
    Get.snackbar(
      '👑 VIP Activated!',
      'Welcome to ${tier?.name ?? 'VIP'}! Enjoy your privileges.',
      backgroundColor: AppColors.vipGold,
      colorText: AppColors.white,
      duration: const Duration(seconds: 4),
    );
  }

  Future<void> _expireVip(String uid) async {
    currentVipLevel.value = 0;
    isVip.value = false;
    vipExpiresAt.value = null;
    activePrivileges.clear();

    await _parseRepo.update('users', uid, {
      'vipLevel': 0,
      'vipExpiresAt': null,
    });
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  /// Check if user has a specific VIP privilege
  bool hasPrivilege(String privilege) =>
      activePrivileges.contains(privilege) || currentVipLevel.value >= 5;

  /// Days remaining on VIP
  int get daysRemaining {
    if (vipExpiresAt.value == null) return 0;
    return vipExpiresAt.value!.difference(DateTime.now()).inDays.clamp(0, 365);
  }

  /// VIP tier name for current level
  String get currentTierName {
    if (currentVipLevel.value <= 0) return 'No VIP';
    return vipTiers
            .firstWhereOrNull((t) => t.level == currentVipLevel.value)
            ?.name ??
        'VIP ${currentVipLevel.value}';
  }

  /// Restore purchases (for IAP)
  Future<void> restorePurchases() async {
    if (!Get.isRegistered<RevenueCatService>()) return;
    isLoading.value = true;
    try {
      await Get.find<RevenueCatService>().restorePurchases();
      await _loadVipStatus();
      Get.snackbar('Restored', 'Purchases restored successfully',
          backgroundColor: AppColors.success);
    } finally {
      isLoading.value = false;
    }
  }
}
