import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class CheckinController extends GetxController {
  late ConfettiController confettiController;
  final _db = ParseRepository.to;
  final _authController = Get.find<AuthController>();

  final RxBool isLoading = false.obs;
  final RxBool canCheckinToday = true.obs;
  final RxBool hasCheckedInToday = false.obs;
  final RxBool showConfetti = false.obs;
  final RxInt currentStreak = 0.obs;
  final RxInt monthlyCheckins = 0.obs;
  final RxInt totalCheckins = 0.obs;
  final RxInt currentDay = 1.obs;
  final RxList<int> checkedDays = <int>[].obs;

  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    ever(_authController.currentUser, (user) {
      if (user != null) loadCheckinData();
    });
    if (_authController.currentUser.value != null) {
      loadCheckinData();
    }
  }

  @override
  void onClose() {
    confettiController.dispose();
    super.onClose();
  }

  Future<void> loadCheckinData() async {
    try {
      isLoading.value = true;
      if (_isMock) {
        _loadMockData();
        return;
      }
      await _loadFromParse();
    } catch (e) {
      Get.log('CheckinController error: $e');
      _loadMockData();
    } finally {
      isLoading.value = false;
    }
  }

  void _loadMockData() {
    currentStreak.value = 3;
    monthlyCheckins.value = 12;
    totalCheckins.value = 45;
    checkedDays.value = [1, 2, 3];
    currentDay.value = 4;
    hasCheckedInToday.value = false;
    canCheckinToday.value = true;
  }

  Future<void> _loadFromParse() async {
    final user = _authController.currentUser.value;
    if (user == null) return;

    try {
      final results = await _db.getCollection('CheckinStatus',
          where: [['userId', '==', user.uid]], limit: 1);

      if (results.isNotEmpty) {
        final data = results.first;
        currentStreak.value = data['currentStreak'] as int? ?? 0;
        monthlyCheckins.value = data['monthlyCheckins'] as int? ?? 0;
        totalCheckins.value = data['totalCheckins'] as int? ?? 0;
        checkedDays.value = List<int>.from(data['checkedDays'] as Iterable? ?? []);
        currentDay.value = data['currentDay'] as int? ?? 1;

        final lastCheckin = data['lastCheckinDate'] != null
            ? DateTime.parse(data['lastCheckinDate'] as String)
            : null;

        if (lastCheckin != null) {
          final now = DateTime.now();
          final diff = DateTime(now.year, now.month, now.day)
              .difference(DateTime(lastCheckin.year, lastCheckin.month, lastCheckin.day))
              .inDays;

          if (diff == 0) {
            hasCheckedInToday.value = true;
            canCheckinToday.value = false;
          } else if (diff > 1) {
            // Streak broken
            currentStreak.value = 0;
            checkedDays.clear();
            currentDay.value = 1;
            hasCheckedInToday.value = false;
            canCheckinToday.value = true;
          } else {
            hasCheckedInToday.value = false;
            canCheckinToday.value = true;
          }
        }
      } else {
        _loadMockData(); // Initial state
      }
    } catch (e) {
      Get.log('Error loading checkin from Parse: $e');
      _loadMockData();
    }
  }

  Future<void> checkIn() async {
    if (hasCheckedInToday.value) return;
    try {
      final reward = getRewardForDay(currentDay.value);

      if (_isMock) {
        currentStreak.value++;
        monthlyCheckins.value++;
        totalCheckins.value++;
        checkedDays.add(currentDay.value);
        hasCheckedInToday.value = true;
        canCheckinToday.value = false;
        currentDay.value = (currentDay.value % 7) + 1;
      } else {
        final user = _authController.currentUser.value;
        if (user == null) return;

        // Update local state
        currentStreak.value++;
        monthlyCheckins.value++;
        totalCheckins.value++;
        checkedDays.add(currentDay.value);
        hasCheckedInToday.value = true;
        canCheckinToday.value = false;
        
        final nextDay = (currentDay.value % 7) + 1;
        
        // Persist to Parse
        final results = await _db.getCollection('CheckinStatus',
            where: [['userId', '==', user.uid]], limit: 1);
        
        final checkinData = {
          'userId': user.uid,
          'currentStreak': currentStreak.value,
          'monthlyCheckins': monthlyCheckins.value,
          'totalCheckins': totalCheckins.value,
          'checkedDays': checkedDays.toList(),
          'currentDay': nextDay,
          'lastCheckinDate': DateTime.now().toIso8601String(),
        };

        if (results.isNotEmpty) {
          await _db.updateDoc('CheckinStatus', results.first['objectId'], checkinData);
        } else {
          await _db.addDoc('CheckinStatus', checkinData);
        }

        // Award coins
        final userData = await _db.getDoc('User', user.uid);
        final currentCoins = (userData?['coins'] as num?)?.toInt() ?? 0;
        await _db.updateDoc('User', user.uid, {'coins': currentCoins + reward});
        
        currentDay.value = nextDay;
      }

      // Show confetti
      showConfetti.value = true;
      confettiController.play();
      Future.delayed(const Duration(seconds: 3), () {
        showConfetti.value = false;
      });

      _showRewardDialog(reward);
      _checkBonusRewards();
    } catch (e) {
      Get.snackbar('Error', 'Failed to check in. Please try again.',
          backgroundColor: AppColors.error, colorText: AppColors.white,);
    }
  }

  int getRewardForDay(int day) {
    final baseReward = 10 + (day * 5);
    if (day == 7) return baseReward + 50;
    return baseReward;
  }

  void _showRewardDialog(int reward) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.celebration_rounded,
                  size: 64, color: Colors.white,),
              const SizedBox(height: 16),
              const Text('Check-in Successful!',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,),),
              const SizedBox(height: 8),
              const Text('You received:',
                  style: TextStyle(color: Colors.white70, fontSize: 14),),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.monetization_on,
                      color: Color(0xFFFFD700), size: 32,),
                  const SizedBox(width: 8),
                  Text('$reward Coins',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,),),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF6A11CB),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),),
                ),
                child: const Text('Awesome!',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold),),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _checkBonusRewards() {
    final streak = currentStreak.value;
    String? bonusMessage;
    int bonusCoins = 0;

    if (streak == 7) {
      bonusMessage = 'Week Streak Bonus!';
      bonusCoins = 100;
    } else if (streak == 14) {
      bonusMessage = '2 Week Streak Bonus!';
      bonusCoins = 200;
    } else if (streak == 21) {
      bonusMessage = '3 Week Streak Bonus!';
      bonusCoins = 300;
    } else if (streak == 30) {
      bonusMessage = 'Monthly Streak Bonus!';
      bonusCoins = 500;
    }

    if (bonusMessage != null && bonusCoins > 0) {
      Get.snackbar(bonusMessage, 'You earned $bonusCoins bonus coins!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.coinGold,
          colorText: Colors.black,
          duration: const Duration(seconds: 4),);
    }
  }
}

