import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class GamesController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;
  final RxInt gameBalance = 0.obs;
  final RxBool canClaimDailyBonus = true.obs;

  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    loadGameBalance();
  }

  Future<void> loadGameBalance() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) {
      // Listen for user login
      ever<UserModel?>(Get.find<AuthController>().currentUser, (u) {
        if (u != null) gameBalance.value = u.coins;
      });
      return;
    }
    gameBalance.value = user.coins;

    if (_isMock && Get.isRegistered<MockService>()) {
      ever<UserModel?>(Get.find<MockService>().currentUser, (u) {
        if (u != null) gameBalance.value = u.coins;
      });
    }
  }

  void playGame(String route) {
    if (gameBalance.value < 10) {
      Get.snackbar(
        'Insufficient Balance',
        'You need at least 10 coins to play.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    Get.toNamed(route);
  }

  Future<void> claimDailyBonus() async {
    if (!canClaimDailyBonus.value) {
      Get.snackbar('Already Claimed', 'Come back tomorrow!',
          snackPosition: SnackPosition.BOTTOM,);
      return;
    }
    const bonusAmount = 100;
    if (_isMock && Get.isRegistered<MockService>()) {
      Get.find<MockService>().addCoins(bonusAmount);
      gameBalance.value += bonusAmount;
    } else if (!_isMock) {
      try {
        final user = Get.find<AuthController>().currentUser.value;
        if (user == null) return;

        final userData = await _parseRepo.getById('users', user.uid);
        if (userData == null) throw 'User not found';
        
        final lastClaimValue = userData['lastGameBonusClaim'];
        DateTime? lastClaim;
        if (lastClaimValue is DateTime) {
          lastClaim = lastClaimValue;
        } else if (lastClaimValue is Map && lastClaimValue['__type'] == 'Date') {
          lastClaim = DateTime.parse(lastClaimValue['iso']);
        }

        if (lastClaim != null) {
          final now = DateTime.now();
          if (lastClaim.year == now.year && lastClaim.month == now.month && lastClaim.day == now.day) {
             Get.snackbar('Already Claimed', 'You already claimed your bonus today.');
             canClaimDailyBonus.value = false;
             return;
          }
        }

        final currentCoins = (userData['coins'] as int?) ?? 0;
        await _parseRepo.update('users', user.uid, {
          'coins': currentCoins + bonusAmount,
          'lastGameBonusClaim': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        });
        
        gameBalance.value += bonusAmount;
      } catch (e) {
        Get.log('Error claiming daily bonus: $e');
        Get.snackbar('Error', 'Failed to claim bonus: $e',
            snackPosition: SnackPosition.BOTTOM,);
        return;
      }
    }
    canClaimDailyBonus.value = false;
    Get.snackbar('Bonus Claimed!', 'You received $bonusAmount coins!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,);
  }

  /// Play a game with server-side validation
  /// 
  /// Calls the 'playGame' Parse Cloud Function.
  /// Returns a Map containing the result (e.g. winIndex, winAmount, sequence).
  Future<Map<String, dynamic>?> playGameOnServer({
    required String gameType,
    required int betAmount,
    Map<String, dynamic>? extraParams,
  }) async {
    if (_isMock) {
      // Mock logic for local testing
      await Future.delayed(const Duration(milliseconds: 800));
      if (gameBalance.value < betAmount) return {'success': false, 'error': 'Insufficient balance'};
      
      gameBalance.value -= betAmount;
      final win = (DateTime.now().millisecond % 10 == 0) ? betAmount * 5 : 0;
      gameBalance.value += win;
      
      return {
        'success': true,
        'winAmount': win,
        'winIndex': DateTime.now().millisecond % 8, // for wheel
        'balance': gameBalance.value,
      };
    }

    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user == null) throw 'User not authenticated';

      final params = {
        'gameType': gameType,
        'betAmount': betAmount,
        ...?extraParams,
      };

      // Call Parse Cloud Function
      final result = await _parseRepo.callFunction('playGame', params: params);
      
      if (result != null && result['success'] == true) {
        // Sync balance from server response
        if (result['balance'] != null) {
          gameBalance.value = (result['balance'] as num).toInt();
        }
        return result;
      } else {
        Get.snackbar('Game Error', result?['error'] ?? 'Failed to play game',
            snackPosition: SnackPosition.BOTTOM);
        return null;
      }
    } catch (e) {
      Get.log('Error playing game on server: $e');
      Get.snackbar('Error', 'Connection error: $e',
          snackPosition: SnackPosition.BOTTOM);
      return null;
    }
  }
}
