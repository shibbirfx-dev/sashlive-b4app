import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../mock/mock_service.dart';

/// RevenueCat Service
/// Handles in-app purchases, subscriptions (VIP tiers), and coin packages
/// Uses RevenueCat (purchases_flutter) for unified IAP across iOS and Android
class RevenueCatService extends GetxService {
  static const _iosApiKey =
      String.fromEnvironment('REVENUECAT_IOS_KEY', defaultValue: '');
  static const _androidApiKey =
      String.fromEnvironment('REVENUECAT_ANDROID_KEY', defaultValue: '');

  bool _isInitialized = false;
  CustomerInfo? _customerInfo;
  Offerings? _offerings;

  CustomerInfo? get customerInfo => _customerInfo;
  bool get isInitialized => _isInitialized;
  Offerings? get offerings => _offerings;

  bool get isPro => _customerInfo?.entitlements.all['pro']?.isActive == true;
  bool get isVIP => _customerInfo?.entitlements.all['vip']?.isActive == true;

  Future<bool> initialize() async {
    if (MockService.enabled) {
      _isInitialized = true;
      Get.log('[RevenueCat] Initialized (mock mode)');
      return true;
    }

    try {
      final apiKey = GetPlatform.isIOS ? _iosApiKey : _androidApiKey;
      if (apiKey.isEmpty) {
        debugPrint('[RevenueCat] API key not set — skipping initialization');
        return false;
      }

      await Purchases.setLogLevel(
        kDebugMode ? LogLevel.debug : LogLevel.error,
      );
      final config = PurchasesConfiguration(apiKey);
      await Purchases.configure(config);

      // Identify user if logged in — anonymous sessions are fine; skip logIn
      // rather than aborting initialization when no user is present yet.
      try {
        final user = await ParseUser.currentUser() as ParseUser?;
        final uid = user?.objectId;
        if (uid != null) {
          await Purchases.logIn(uid);
        }
      } catch (_) {
        // AuthController may not be ready yet — proceed anonymously.
      }

      // Listen to customer info updates
      Purchases.addCustomerInfoUpdateListener((info) {
        _customerInfo = info;
        Get.log('[RevenueCat] Customer info updated');
      });

      // Load offerings
      await _loadOfferings();

      _isInitialized = true;
      Get.log('[RevenueCat] Initialized successfully');
      return true;
    } catch (e) {
      debugPrint('[RevenueCat] Init error: $e');
      _isInitialized = false; // ensure callers know init failed
      return false;
    }
  }

  Future<void> _loadOfferings() async {
    try {
      _offerings = await Purchases.getOfferings();
      Get.log('[RevenueCat] Loaded offerings');
    } catch (e) {
      debugPrint('[RevenueCat] Load offerings error: $e');
    }
  }

  /// Purchase a coin package or subscription
  Future<AppPurchaseResult> purchasePackage(String packageId) async {
    if (MockService.enabled) {
      await Future<void>.delayed(const Duration(seconds: 1));
      Get.log('[RevenueCat] Mock purchase: $packageId');
      return AppPurchaseResult(success: true);
    }

    try {
      final user = await ParseUser.currentUser() as ParseUser?;
      final uid = user?.objectId;
      if (uid == null) {
        return AppPurchaseResult(
            success: false, error: 'No offerings available');
      }

      final current = _offerings?.current;
      if (current == null) {
        return AppPurchaseResult(
            success: false, error: 'No offerings available');
      }

      final package = current.availablePackages.firstWhereOrNull(
        (p) => p.identifier == packageId,
      );
      if (package == null) {
        return AppPurchaseResult(success: false, error: 'Package not found');
      }

      // ignore: deprecated_member_use
      final result = await Purchases.purchasePackage(package);
      _customerInfo = result.customerInfo;
      return AppPurchaseResult(success: true);
    } catch (e) {
      debugPrint('[RevenueCat] Purchase error: $e');
      return AppPurchaseResult(success: false, error: e.toString());
    }
  }

  /// Restore purchases (for cross-device sync)
  Future<AppPurchaseResult> restorePurchases() async {
    if (MockService.enabled) {
      await Future<void>.delayed(const Duration(seconds: 1));
      return AppPurchaseResult(success: true);
    }

    try {
      final customerInfo = await Purchases.restorePurchases();
      _customerInfo = customerInfo;
      Get.log('[RevenueCat] Purchases restored');
      return AppPurchaseResult(success: true);
    } catch (e) {
      debugPrint('[RevenueCat] Restore error: $e');
      return AppPurchaseResult(success: false, error: e.toString());
    }
  }

  /// Get the active entitlements for current user
  Set<String> get activeEntitlements {
    if (_customerInfo == null) return {};
    return _customerInfo!.entitlements.all.entries
        .where((e) => e.value.isActive)
        .map((e) => e.key)
        .toSet();
  }

  @override
  void onClose() {
    // Purchases handles listener cleanup internally in recent versions
    super.onClose();
  }
}

class AppPurchaseResult {
  final bool success;
  final String? error;

  AppPurchaseResult({required this.success, this.error});
}
