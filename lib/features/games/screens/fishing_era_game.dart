import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

/// New Fishing Era - Fishing game
class FishingEraGame extends StatefulWidget {
  const FishingEraGame({super.key});

  @override
  State<FishingEraGame> createState() => _FishingEraGameState();
}

class _FishingEraGameState extends State<FishingEraGame> {
  final GamesController controller = Get.find<GamesController>();
  final RxInt currentBet = 10.obs;
  final RxInt totalCatch = 0.obs;
  final RxBool isFishing = false.obs;
  final Random random = Random();

  void _startFishing() {
    if (controller.gameBalance.value < currentBet.value) {
      Get.snackbar('Insufficient Balance', 'Add more coins to continue');
      return;
    }

    controller.gameBalance.value -= currentBet.value;
    isFishing.value = true;

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        final catchChance = random.nextDouble();
        int winAmount = 0;

        if (catchChance < 0.05) {
          // Legendary catch - 50x
          winAmount = currentBet.value * 50;
          _showCatchDialog('Legendary Catch!', '🐉', winAmount);
        } else if (catchChance < 0.15) {
          // Rare catch - 20x
          winAmount = currentBet.value * 20;
          _showCatchDialog('Rare Catch!', '🐠', winAmount);
        } else if (catchChance < 0.40) {
          // Good catch - 5x
          winAmount = currentBet.value * 5;
          _showCatchDialog('Good Catch!', '🐟', winAmount);
        } else if (catchChance < 0.70) {
          // Common catch - 2x
          winAmount = currentBet.value * 2;
          _showCatchDialog('Common Catch', '🐡', winAmount);
        } else {
          _showCatchDialog('Nothing Caught', '🎣', 0);
        }

        if (winAmount > 0) {
          controller.gameBalance.value += winAmount;
          totalCatch.value += winAmount;
        }

        isFishing.value = false;
      }
    });
  }

  void _showCatchDialog(String title, String emoji, int amount) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade700, Colors.blue.shade900],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                emoji,
                style: const TextStyle(fontSize: 80),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (amount > 0) ...[
                const SizedBox(height: 8),
                Text(
                  '+$amount coins',
                  style: const TextStyle(
                    color: Colors.yellow,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF87CEEB),
      appBar: AppBar(
        title: const Text('New Fishing Era'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Stats
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('Balance', controller.gameBalance.value,
                    Icons.account_balance_wallet,),
                _buildStatCard(
                    'Total Catch', totalCatch.value, Icons.emoji_events,),
              ],
            ),
          ),

          // Fishing area
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.blue.shade300,
                    Colors.blue.shade700,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Obx(() => isFishing.value
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 16),
                          Text(
                            'Fishing...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    : const Text(
                        '🎣',
                        style: TextStyle(fontSize: 100),
                      ),),
              ),
            ),
          ),

          // Bet controls
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Select Bet Amount',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() => Wrap(
                      spacing: 12,
                      children: [10, 50, 100, 500, 1000].map((bet) {
                        return ChoiceChip(
                          label: Text('$bet'),
                          selected: currentBet.value == bet,
                          onSelected: (selected) {
                            if (selected) currentBet.value = bet;
                          },
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: currentBet.value == bet
                                ? Colors.white
                                : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }).toList(),
                    ),),
                const SizedBox(height: 16),
                Obx(() => SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isFishing.value ? null : _startFishing,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          isFishing.value ? 'Fishing...' : 'Cast Line',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 32),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

