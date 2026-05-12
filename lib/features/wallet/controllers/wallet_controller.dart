import 'dart:async';
import 'dart:convert';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/gift_model.dart';
import 'package:sashlive/core/services/commission_service.dart';
import 'package:sashlive/core/services/monitoring_service.dart';
import 'package:sashlive/core/services/gift_catalog_service.dart';
import 'package:sashlive/core/services/analytics_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';

class WalletController extends GetxController {
  final RxInt coins = 0.obs;
  final RxInt diamonds = 0.obs;
  final RxDouble totalEarnings = 0.0.obs;
  final RxList<Map<String, dynamic>> transactions =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> coinPackages =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt dailyStreakDays = 1.obs;
  final RxBool hasClaimedToday = false.obs;
  final Rx<DateTime?> lastClaimDate = Rx<DateTime?>(null);
  ParseRepository get _parseRepo => ParseRepository.to;

  bool get _isMock => MockService.enabled;

  static const List<Map<String, dynamic>> coinPacks = [
    {
      'id': 'coins_100',
      'coins': 100,
      'price': '\$0.99',
      'bonus': 0,
      'popular': false,
    },
    {
      'id': 'coins_500',
      'coins': 500,
      'price': '\$4.99',
      'bonus': 50,
      'popular': false,
    },
    {
      'id': 'coins_1000',
      'coins': 1000,
      'price': '\$9.99',
      'bonus': 150,
      'popular': true,
    },
    {
      'id': 'coins_5000',
      'coins': 5000,
      'price': '\$49.99',
      'bonus': 1000,
      'popular': false,
    },
    {
      'id': 'coins_10000',
      'coins': 10000,
      'price': '\$99.99',
      'bonus': 3000,
      'popular': false,
    },
    {
      'id': 'coins_50000',
      'coins': 50000,
      'price': '\$499.99',
      'bonus': 20000,
      'popular': false,
    },
  ];

  @override
  void onInit() {
    super.onInit();
    _loadWallet();
    _loadTransactions();
    _checkDailyStreak();
  }

  void _checkDailyStreak() {
    final now = DateTime.now();
    if (lastClaimDate.value != null) {
      final diff = now.difference(lastClaimDate.value!).inDays;
      if (diff == 0) {
        hasClaimedToday.value = true;
      } else if (diff == 1) {
        hasClaimedToday.value = false;
      } else {
        // Streak broken
        dailyStreakDays.value = 1;
        hasClaimedToday.value = false;
      }
    }
  }

  Future<void> claimDailyReward() async {
    if (hasClaimedToday.value) return;

    final rewards = [50, 100, 150, 200, 250, 300, 500];
    final day = dailyStreakDays.value;
    final rewardIndex = (day - 1) % rewards.length;
    final coinsReward = rewards[rewardIndex];

    // Bonus for milestones
    int bonusCoins = 0;
    if (day == 7) bonusCoins = 500;
    if (day == 14) bonusCoins = 700;
    if (day == 21) bonusCoins = 1000;
    if (day == 30) bonusCoins = 2000;

    final totalReward = coinsReward + bonusCoins;

    if (_isMock) {
      Get.find<MockService>().addCoins(totalReward);
      coins.value += totalReward;
    } else {
      // Production: Parse atomic update via Cloud Code
      final userId = Get.find<AuthController>().currentUser.value?.objectId ??
          Get.find<AuthController>().currentUser.value?.uid;
      if (userId != null) {
        try {
          final response =
              await ParseCloudFunction('claimDailyReward').execute(parameters: {
            'userId': userId,
            'rewardAmount': totalReward,
            'streakDay': day,
          });

          if (response.success && response.result != null) {
            coins.value += totalReward;
          }
        } catch (e) {
          Get.log('claimDailyReward error: $e');
          return;
        }
      }
    }

    dailyStreakDays.value++;
    hasClaimedToday.value = true;
    lastClaimDate.value = DateTime.now();

    Get.snackbar(
      '🎉 Daily Reward Claimed!',
      'You received $totalReward coins!',
      backgroundColor: AppColors.success,
      colorText: AppColors.white,
      duration: const Duration(seconds: 3),
    );
  }

  void _loadWallet() {
    // Listen to auth changes to load wallet when user logs in
    ever(Get.find<AuthController>().currentUser, (user) {
      if (user != null) {
        coins.value = user.coins;
        diamonds.value = user.diamonds;
        if (!_isMock) _startRealtimeWalletListener(user.uid);
      }
    });

    // Also load immediately if user is already logged in
    final user = Get.find<AuthController>().currentUser.value;
    if (user != null) {
      coins.value = user.coins;
      diamonds.value = user.diamonds;
      if (!_isMock) _startRealtimeWalletListener(user.uid);
    }

    if (_isMock && Get.isRegistered<MockService>()) {
      ever(Get.find<MockService>().currentUser, (u) {
        if (u != null) {
          coins.value = u.coins;
          diamonds.value = u.diamonds;
        }
      });
    }
  }

  StreamSubscription? _walletSub;

  /// Real-time Parse listener so coins/diamonds update instantly
  /// when gifts are received or purchases complete on another device.
  void _startRealtimeWalletListener(String userId) {
    _walletSub?.cancel();
    _walletSub = _parseRepo.docStream('User', userId).listen((snap) {
      if (snap != null) {
        coins.value = (snap['coins'] as int?) ?? coins.value;
        diamonds.value = (snap['diamonds'] as int?) ?? diamonds.value;
        totalEarnings.value =
            (snap['totalEarnings'] as num?)?.toDouble() ?? totalEarnings.value;
      }
    }, onError: (e) {
      Get.log('WalletController stream error: $e');
      // Surface a non-intrusive snackbar so the user knows balance
      // may be stale, without blocking the UI.
      Get.snackbar(
        'Sync Issue',
        'Live balance updates paused. Pull to refresh.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF1E1E1E),
        colorText: Colors.white70,
        duration: const Duration(seconds: 4),
        isDismissible: true,
      );
    });
  }

  @override
  void onClose() {
    _walletSub?.cancel();
    super.onClose();
  }

  Future<void> _loadTransactions() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    if (_isMock) {
      transactions.value = [
        {
          'type': 'purchase',
          'amount': 1000,
          'description': 'Purchased 1000 coins',
          'createdAt': DateTime.now().subtract(const Duration(days: 2)),
        },
        {
          'type': 'gift_sent',
          'amount': -100,
          'description': 'Sent Diamond Ring gift',
          'createdAt': DateTime.now().subtract(const Duration(days: 1)),
        },
        {
          'type': 'gift_received',
          'amount': 500,
          'description': 'Received Sports Car gift',
          'createdAt': DateTime.now().subtract(const Duration(hours: 5)),
        },
      ];
      return;
    }

    try {
      final results = await _parseRepo.getCollection(
        'Transaction',
        where: [
          ['userId', '==', user.uid]
        ],
        orderBy: 'createdAt',
        descending: true,
        limit: 50,
      );
      transactions.value = results;
    } catch (e) {
      Get.log('Error loading transactions: $e');
    }
  }

  Future<void> purchaseCoins(Map<String, dynamic> pack) async {
    if (_isMock) {
      final total = ((pack['coins'] as num?)?.toInt() ?? 0) +
          ((pack['bonus'] as num?)?.toInt() ?? 0);
      Get.find<MockService>().addCoins(total);
      coins.value += total;
      Get.snackbar('Purchase Successful', 'Added $total coins to your wallet');
      return;
    }

    final packageId = pack['id'] as String?;
    if (packageId != null) {
      await Get.find<MonitoringService>().timeFunction(
        'purchase_coins',
        () => purchaseCoinsPackage(packageId),
        description: 'User purchasing $packageId',
      );
    }
  }

  Future<void> requestWithdrawal(
    double amount,
    String method,
    String accountInfo,
  ) async {
    final diamondsNeeded = (amount * 1000).round();
    if (diamonds.value < diamondsNeeded) {
      Get.snackbar(
        'Insufficient Diamonds',
        'You need $diamondsNeeded diamonds',
        backgroundColor: AppColors.error,
      );
      return;
    }
    if (_isMock) {
      diamonds.value -= diamondsNeeded;
      Get.snackbar(
        'Withdrawal Requested',
        'Your withdrawal is being processed',
        backgroundColor: AppColors.success,
      );
      return;
    }
  }

  Future<void> tradeCoin(String targetUserId, int amount) async {
    if (coins.value < amount) {
      Get.snackbar(
        'Insufficient Coins',
        'Not enough coins',
        backgroundColor: AppColors.error,
      );
      return;
    }
    if (_isMock) {
      coins.value -= amount;
      Get.snackbar('Trade Successful', 'Sent $amount coins');
      return;
    }
  }

  /// P2P Escrow / Trade Initiation
  Future<bool> initiateP2PTrade(
      {required String listingId,
      required String tradeType,
      required int amount}) async {
    try {
      if (tradeType == 'sell') {
        if (coins.value < amount) {
          Get.snackbar(
              'Insufficient Coins', 'You do not have enough coins to sell.',
              backgroundColor: AppColors.error);
          return false;
        }
        if (_isMock) {
          coins.value -= amount;
          Get.find<MockService>().deductCoins(amount);
        }
      }

      // In production, this would create an escrow document and start a chat session
      if (_isMock) {
        transactions.insert(0, {
          'type': 'p2p_trade',
          'amount': tradeType == 'sell' ? -amount : amount,
          'description': 'P2P Trade Initiated',
          'status': 'escrow',
          'createdAt': DateTime.now(),
        });
      }
      return true;
    } catch (e) {
      Get.log('[ProfileController] Get suggested users error: $e');
      return false;
    }
  }

  /// Deduct coins for a shop item purchase and record the transaction.
  Future<bool> purchaseShopItem(String itemName, int price) async {
    if (price == 0) return true; // free items always succeed
    if (coins.value < price) {
      Get.snackbar(
        'Insufficient Coins',
        'You need $price coins',
        backgroundColor: AppColors.error,
      );
      return false;
    }
    if (_isMock) {
      coins.value -= price;
      Get.find<MockService>().deductCoins(price);
      transactions.insert(0, {
        'type': 'shop_purchase',
        'amount': -price,
        'description': 'Purchased $itemName',
        'createdAt': DateTime.now(),
      });
      return true;
    }
    // Production: Parse atomic operation
    final userId = Get.find<AuthController>().currentUser.value?.objectId ??
        Get.find<AuthController>().currentUser.value?.uid;
    if (userId == null) return false;
    try {
      // Use Parse Cloud Code for transaction
      final response =
          await ParseCloudFunction('purchaseShopItem').execute(parameters: {
        'itemName': itemName,
        'price': price,
      });

      if (response.success && response.result != null) {
        coins.value -= price;
        transactions.insert(0, {
          'type': 'shop_purchase',
          'amount': -price,
          'description': 'Purchased $itemName',
          'createdAt': DateTime.now(),
        });
        return true;
      } else {
        throw response.error?.message ?? 'Purchase failed';
      }
    } catch (e) {
      Get.snackbar(
        'Purchase Failed',
        e.toString(),
        backgroundColor: AppColors.error,
      );
      return false;
    }
  }

  /// Task 56.1: Send gift with atomic transaction via Parse Cloud Code
  /// Debit sender coins, credit host diamonds, log transaction
  /// Reject if insufficient balance (Property 1, Property 2)
  Future<bool> sendGift(String giftId, String hostId) async {
    try {
      if (_isMock) {
        final mockService = Get.find<MockService>();
        final gift = mockService.gifts.firstWhereOrNull((g) => g.id == giftId);
        if (gift == null) {
          Get.snackbar(
            'Error',
            'Gift not found',
            backgroundColor: AppColors.error,
          );
          return false;
        }

        // Check balance (Property 1: reject if insufficient)
        if (coins.value < gift.coins) {
          Get.snackbar(
            'Insufficient Coins',
            'You need ${gift.coins} coins to send this gift',
            backgroundColor: AppColors.error,
          );
          return false;
        }

        // Atomic transaction: debit sender, credit host, log transaction
        final user = Get.find<AuthController>().currentUser.value;
        if (user == null) return false;

        // Debit sender coins
        coins.value -= gift.coins;
        mockService.deductCoins(gift.coins);

        // Credit host diamonds (1 coin = 1 diamond for simplicity)
        mockService.creditHostDiamonds(hostId, gift.coins);

        // Log transaction
        transactions.insert(0, {
          'type': 'gift_sent',
          'amount': -gift.coins,
          'description': 'Sent ${gift.name} gift',
          'giftId': giftId,
          'hostId': hostId,
          'createdAt': DateTime.now(),
        });

        Get.snackbar(
          'Gift Sent!',
          '${gift.name} sent successfully',
          backgroundColor: AppColors.success,
        );
        return true;
      }

      // Production: Call Parse Cloud Code for atomic transaction
      final user = Get.find<AuthController>().currentUser.value;
      if (user == null) return false;

      // Get gift data from GiftCatalogService
      GiftModel? gift;
      if (Get.isRegistered<GiftCatalogService>()) {
        gift = Get.find<GiftCatalogService>()
            .gifts
            .firstWhereOrNull((g) => g.id == giftId);
      }
      if (gift == null) return false;

      // Call Parse Cloud Code function 'sendGift'
      final response =
          await ParseCloudFunction('sendGift').execute(parameters: {
        'giftId': giftId,
        'hostId': hostId,
        'liveId': '',
      });

      if (response.success && response.result != null) {
        // Update local state
        coins.value -= gift.coins;
        transactions.insert(0, {
          'type': 'gift_sent',
          'amount': -gift.coins,
          'description': 'Sent ${gift.name} gift',
          'giftId': giftId,
          'hostId': hostId,
          'createdAt': DateTime.now(),
        });

        // Track analytics
        if (Get.isRegistered<AnalyticsService>()) {
          Get.find<AnalyticsService>().logGiftSent(
            giftId: giftId,
            giftName: gift.name,
            coins: gift.coins,
            receiverId: hostId,
          );
        }

        Get.snackbar(
          'Gift Sent!',
          'Gift sent successfully',
          backgroundColor: AppColors.success,
        );
        return true;
      } else {
        Get.snackbar(
          'Error',
          'Failed to send gift',
          backgroundColor: AppColors.error,
        );
        return false;
      }
    } catch (e, s) {
      Get.find<MonitoringService>().reportError(e, s, hint: 'send_gift_failed');
      Get.snackbar(
        'Error',
        'Failed to send gift: $e',
        backgroundColor: AppColors.error,
      );
      return false;
    }
  }

  /// Task 56.2: Purchase coins via IAP or Stripe
  /// Credit balance on success, no balance change on failure (Property 8)
  Future<bool> purchaseCoinsPackage(String packageId) async {
    try {
      final pack = coinPacks.firstWhereOrNull((p) => p['id'] == packageId);
      if (pack == null) {
        return false;
      }

      if (_isMock) {
        // Simulate payment processing
        await Future.delayed(const Duration(seconds: 1));

        // On success: credit balance
        final total = ((pack['coins'] as num?)?.toInt() ?? 0) +
            ((pack['bonus'] as num?)?.toInt() ?? 0);
        Get.find<MockService>().addCoins(total);
        coins.value += total;

        // Log transaction
        transactions.insert(0, {
          'type': 'purchase',
          'amount': total,
          'description': 'Purchased ${pack['coins']} coins',
          'packageId': packageId,
          'createdAt': DateTime.now(),
        });

        // Track analytics
        if (Get.isRegistered<AnalyticsService>()) {
          Get.find<AnalyticsService>().logPurchase(
            transactionId: 'mock_${DateTime.now().millisecondsSinceEpoch}',
            value: 0.0,
            currency: 'USD',
            itemId: packageId,
            itemName: '${pack['coins']} coins',
          );
        }

        Get.snackbar(
          'Purchase Successful!',
          'Added $total coins to your wallet',
          backgroundColor: AppColors.success,
        );
        return true;
      }

      // Stripe Integration
      if (!MockService.enabled) {
        final userId = Get.find<AuthController>().currentUser.value?.objectId ??
            Get.find<AuthController>().currentUser.value?.uid;
        if (userId == null) return false;

        // 1. Create PaymentIntent via Parse Cloud Function
        final response = await ParseCloudFunction('createPaymentIntent')
            .execute(parameters: {
          'packageId': packageId,
        });

        if (!response.success || response.result == null) {
          throw Exception(
              'Failed to initialize payment: ${response.error?.message}');
        }

        final data = response.result as Map<String, dynamic>;
        final clientSecret = data['clientSecret'] as String;
        final ephemeralKey = data['ephemeralKey'] as String?;
        final customerId = data['customer'] as String?;

        // 2. Initialize PaymentSheet
        await Stripe.instance.initPaymentSheet(
          paymentSheetParameters: SetupPaymentSheetParameters(
            paymentIntentClientSecret: clientSecret,
            customerEphemeralKeySecret: ephemeralKey,
            customerId: customerId,
            merchantDisplayName: 'SashLive',
            appearance: const PaymentSheetAppearance(
              colors: PaymentSheetAppearanceColors(
                primary: AppColors.primary,
              ),
            ),
          ),
        );

        // 3. Present PaymentSheet
        await Stripe.instance.presentPaymentSheet();

        // 4. Verify payment and add coins via Parse Cloud Function
        final verifyResponse =
            await ParseCloudFunction('verifyPayment').execute(parameters: {
          'paymentIntentId': data['id'],
          'packageId': packageId,
        });

        if (verifyResponse.success && verifyResponse.result != null) {
          final total = ((pack['coins'] as num?)?.toInt() ?? 0) +
              ((pack['bonus'] as num?)?.toInt() ?? 0);
          coins.value += total;

          transactions.insert(0, {
            'type': 'purchase',
            'amount': total,
            'description': 'Purchased ${pack['coins']} coins',
            'packageId': packageId,
            'createdAt': DateTime.now(),
          });

          Get.snackbar(
            'Purchase Successful!',
            'Added $total coins to your wallet',
            backgroundColor: AppColors.success,
          );
          return true;
        } else {
          throw Exception('Payment verification failed.');
        }
      }

      return false;
    } catch (e, s) {
      // On failure: no balance change (Property 8)
      if (!MockService.enabled && e is! StripeException) {
        Get.find<MonitoringService>()
            .reportError(e, s, hint: 'purchase_coins_package_failed');
      }

      final msg = e is StripeException
          ? e.error.localizedMessage ?? 'Payment cancelled'
          : 'Your payment could not be processed. Please check your payment method and try again.';

      Get.dialog(
        AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Purchase Failed',
            style:
                TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
          ),
          content: Text(
            msg,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child:
                  const Text('OK', style: TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      );
      return false;
    }
  }

  /// Task 56.3: Request withdrawal with validation
  /// Validate >= 1000 diamonds, require PIN if wallet security enabled
  Future<bool> requestWithdrawalWithValidation(
    double amount,
    String method,
    String accountInfo, {
    String? pin,
  }) async {
    try {
      final diamondsNeeded = (amount * 1000).round();

      // Validate minimum withdrawal amount
      if (diamondsNeeded < 1000) {
        Get.snackbar(
          'Minimum Withdrawal',
          'Minimum withdrawal is 1000 diamonds (\$1.00)',
          backgroundColor: AppColors.error,
        );
        return false;
      }

      // Check balance
      if (diamonds.value < diamondsNeeded) {
        Get.snackbar(
          'Insufficient Diamonds',
          'You need $diamondsNeeded diamonds but only have ${diamonds.value}',
          backgroundColor: AppColors.error,
        );
        return false;
      }

      // Validate PIN if wallet security is enabled
      const secureStorage = FlutterSecureStorage();
      final walletSecurityEnabled =
          (await secureStorage.read(key: 'wallet_security_enabled')) == 'true';
      if (walletSecurityEnabled) {
        if (pin == null || pin.isEmpty) {
          Get.snackbar(
            'PIN Required',
            'Please enter your wallet PIN',
            backgroundColor: AppColors.error,
          );
          return false;
        }
        final storedPinHash = await secureStorage.read(key: 'wallet_pin_hash');
        if (storedPinHash == null) {
          // No PIN set — allow withdrawal (security not configured)
        } else {
          // Compare SHA-256 hash of entered PIN with stored hash
          final enteredHash = _hashPin(pin);
          if (enteredHash != storedPinHash) {
            Get.snackbar(
              'Invalid PIN',
              'The PIN you entered is incorrect',
              backgroundColor: AppColors.error,
            );
            return false;
          }
        }
      }

      if (_isMock) {
        // Deduct diamonds
        diamonds.value -= diamondsNeeded;
        Get.find<MockService>().deductDiamonds(diamondsNeeded);

        // Log transaction
        transactions.insert(0, {
          'type': 'withdrawal',
          'amount': -diamondsNeeded,
          'description': 'Withdrawal request: $amount',
          'method': method,
          'status': 'pending',
          'createdAt': DateTime.now(),
        });

        Get.snackbar(
          'Withdrawal Requested',
          'Your withdrawal of $amount is being processed',
          backgroundColor: AppColors.success,
        );
        return true;
      }

      // Production: Use Parse Cloud Code for atomic transaction
      final userId = Get.find<AuthController>().currentUser.value?.objectId ??
          Get.find<AuthController>().currentUser.value?.uid;
      if (userId == null) return false;

      // Call Parse Cloud Code function
      final response =
          await ParseCloudFunction('withdrawDiamonds').execute(parameters: {
        'diamonds': diamondsNeeded,
        'paymentMethod': method,
        'accountInfo': accountInfo,
      });

      if (response.success && response.result != null) {
        diamonds.value -= diamondsNeeded;
        transactions.insert(0, {
          'type': 'withdrawal',
          'amount': -diamondsNeeded,
          'description': 'Withdrawal request: $amount',
          'method': method,
          'status': 'pending',
          'createdAt': DateTime.now(),
        });

        Get.snackbar(
          'Withdrawal Requested',
          'Your withdrawal of $amount is being processed',
          backgroundColor: AppColors.success,
        );
        return true;
      } else {
        Get.snackbar(
          'Error',
          'Failed to process withdrawal',
          backgroundColor: AppColors.error,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to process withdrawal: $e',
        backgroundColor: AppColors.error,
      );
      return false;
    }
  }

  /// Task 56.4: Agency commission calculation
  /// On gift to managed host, credit agency commission
  Future<void> processAgencyCommission(
    String giftId,
    String hostId,
    String agencyId,
    double commissionRate,
  ) async {
    try {
      if (_isMock) {
        final mockService = Get.find<MockService>();
        final gift = mockService.gifts.firstWhereOrNull((g) => g.id == giftId);
        if (gift == null) return;

        // Calculate commission
        final diamondValue = gift.coins; // 1 coin = 1 diamond
        final commissionDelta = (diamondValue * commissionRate).round();

        // Credit agency commission
        Get.log(
          'Agency $agencyId earned $commissionDelta diamonds commission from gift $giftId',
        );

        // Log transaction
        transactions.insert(0, {
          'type': 'agency_commission',
          'amount': commissionDelta,
          'description': 'Agency commission from ${gift.name}',
          'giftId': giftId,
          'hostId': hostId,
          'agencyId': agencyId,
          'createdAt': DateTime.now(),
        });
      } else {
        // Production: Use CommissionService.
        // Gift metadata comes from GiftCatalogService, not MockService
        // (MockService is not registered in production builds).
        GiftModel? gift;
        if (Get.isRegistered<GiftCatalogService>()) {
          gift = Get.find<GiftCatalogService>()
              .gifts
              .firstWhereOrNull((g) => g.id == giftId);
        }
        if (gift == null) return;

        final commissionService = Get.find<CommissionService>();
        await commissionService.processGiftRevenue(
          hostId: hostId,
          agencyId: agencyId,
          giftValue: gift.coins.toDouble(),
          giftId: giftId,
        );
      }
    } catch (e) {
      Get.log('Error processing agency commission: $e');
    }
  }

  /// Hash a PIN using SHA-256 for secure comparison
  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<List<Map<String, dynamic>>> fetchTopGifters(String period) async {
    if (_isMock) {
      return MockData.users
          .map((u) => {
                'user': u,
                'totalCoins': u.totalGiftsSent,
                'giftCount': (u.totalGiftsSent / 100).toInt(),
                'topGift': 'Universe',
                'topGiftEmoji': '🌠',
              })
          .toList()
        ..sort((a, b) =>
            (b['totalCoins'] as int).compareTo(a['totalCoins'] as int));
    }

    try {
      final results = await _parseRepo.getCollection(
        '_User',
        orderBy: 'totalGiftsSent',
        descending: true,
        limit: 50,
      );

      return results.map((u) {
        return {
          'user': u,
          'totalCoins': (u['totalGiftsSent'] as num?)?.toInt() ?? 0,
          'giftCount': ((u['totalGiftsSent'] as num? ?? 0) / 100).toInt(),
          'topGift': 'Galaxy',
          'topGiftEmoji': '🌌',
        };
      }).toList();
    } catch (e) {
      Get.log('Error fetching top gifters: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchTopReceivers(String period) async {
    if (_isMock) {
      return MockData.users
          .map((u) => {
                'user': u,
                'totalCoins': u.totalGiftsReceived,
                'giftCount': (u.totalGiftsReceived / 80).toInt(),
                'topGift': 'Galaxy',
                'topGiftEmoji': '🌌',
              })
          .toList()
        ..sort((a, b) =>
            (b['totalCoins'] as int).compareTo(a['totalCoins'] as int));
    }

    try {
      final results = await _parseRepo.getCollection(
        '_User',
        orderBy: 'totalGiftsReceived',
        descending: true,
        limit: 50,
      );

      return results.map((u) {
        return {
          'user': u,
          'totalCoins': (u['totalGiftsReceived'] as num?)?.toInt() ?? 0,
          'giftCount': ((u['totalGiftsReceived'] as num? ?? 0) / 80).toInt(),
          'topGift': 'Universe',
          'topGiftEmoji': '🌠',
        };
      }).toList();
    } catch (e) {
      Get.log('Error fetching top receivers: $e');
      return [];
    }
  }
}
