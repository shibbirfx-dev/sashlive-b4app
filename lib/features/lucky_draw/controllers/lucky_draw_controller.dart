import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../games/controllers/games_controller.dart';
import '../../auth/controllers/auth_controller.dart';

class LuckyDrawController extends GetxController {
  late ConfettiController confettiController;

  final RxInt freeSpins = 3.obs;
  final RxBool isSpinning = false.obs;
  final RxDouble rotation = 0.0.obs;

  bool get _isMock => MockService.enabled;

  final List<Map<String, dynamic>> prizes = [
    {
      'name': '100 Coins',
      'value': 100,
      'type': 'coins',
      'icon': '🪙',
      'color': Colors.amber,
      'probability': 0.3,
    },
    {
      'name': '500 Coins',
      'value': 500,
      'type': 'coins',
      'icon': '💰',
      'color': Colors.orange,
      'probability': 0.2,
    },
    {
      'name': '1000 Coins',
      'value': 1000,
      'type': 'coins',
      'icon': '💎',
      'color': Colors.blue,
      'probability': 0.15,
    },
    {
      'name': '50 Diamonds',
      'value': 50,
      'type': 'diamonds',
      'icon': '💠',
      'color': Colors.cyan,
      'probability': 0.1,
    },
    {
      'name': 'VIP 1 Day',
      'value': 1,
      'type': 'vip',
      'icon': '👑',
      'color': AppColors.vipGold,
      'probability': 0.1,
    },
    {
      'name': 'Avatar Frame',
      'value': 1,
      'type': 'frame',
      'icon': '🖼️',
      'color': Colors.purple,
      'probability': 0.08,
    },
    {
      'name': 'Better Luck',
      'value': 0,
      'type': 'none',
      'icon': '😢',
      'color': Colors.grey,
      'probability': 0.07,
    },
  ];

  @override
  void onInit() {
    super.onInit();
    confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    ever(Get.find<AuthController>().currentUser, (user) {
      if (user != null) loadFreeSpins();
    });
    if (Get.find<AuthController>().currentUser.value != null) {
      loadFreeSpins();
    }
  }

  @override
  void onClose() {
    confettiController.dispose();
    super.onClose();
  }

  Future<void> loadFreeSpins() async {
    if (_isMock) {
      freeSpins.value = 3;
      return;
    }
    // Firebase implementation goes here in production
    freeSpins.value = 3;
  }

  Future<void> _updateRotation(int prizeIndex) async {
    final targetRotation =
        (prizeIndex / prizes.length) + Random().nextDouble() * 0.1;
    rotation.value += 3 + targetRotation;
  }

  Future<void> spin() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null || isSpinning.value) return;

    final gamesController = Get.find<GamesController>();
    isSpinning.value = true;

    // Request result from server
    final result = await gamesController.playGameOnServer(
      gameType: 'lucky_draw',
      betAmount: freeSpins.value > 0 ? 0 : 100,
    );

    if (result == null || result['success'] == false) {
      isSpinning.value = false;
      return;
    }

    if (freeSpins.value > 0) {
      freeSpins.value--;
    }

    final prizeIndex = (result['winIndex'] as num).toInt();
    final winAmount = (result['winAmount'] as num).toInt();
    final prize = prizes[prizeIndex];

    // Animate rotation
    await _updateRotation(prizeIndex);

    await Future.delayed(const Duration(seconds: 3));

    isSpinning.value = false;

    if (winAmount > 0) {
      confettiController.play();
    }

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(
          winAmount > 0 ? 'Congratulations! 🎉' : 'Better Luck Next Time!',
          style: const TextStyle(color: AppColors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(prize['icon'] as String, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              'You won: ${prize['name']}',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('OK')),
        ],
      ),
    );
  }
}
