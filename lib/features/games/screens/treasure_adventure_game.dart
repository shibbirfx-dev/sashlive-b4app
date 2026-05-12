import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

/// Treasure Adventure - Adventure/exploration game
class TreasureAdventureGame extends StatefulWidget {
  const TreasureAdventureGame({super.key});

  @override
  State<TreasureAdventureGame> createState() => _TreasureAdventureGameState();
}

class _TreasureAdventureGameState extends State<TreasureAdventureGame> {
  final GamesController controller = Get.find<GamesController>();
  final RxInt currentBet = 20.obs;
  final RxInt currentLevel = 1.obs;
  final RxInt totalTreasure = 0.obs;
  final RxBool isExploring = false.obs;
  final Random random = Random();

  void _explore() {
    if (controller.gameBalance.value < currentBet.value) {
      Get.snackbar('Insufficient Balance', 'Add more coins to continue');
      return;
    }

    controller.gameBalance.value -= currentBet.value;
    isExploring.value = true;

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        final chance = random.nextDouble();
        int reward = 0;

        if (chance < 0.10) {
          // Legendary treasure
          reward = currentBet.value * 25;
          _showResult('Legendary Treasure!', '🐉', reward);
        } else if (chance < 0.30) {
          // Rare treasure
          reward = currentBet.value * 10;
          _showResult('Rare Treasure!', '💎', reward);
        } else if (chance < 0.60) {
          // Common treasure
          reward = currentBet.value * 3;
          _showResult('Treasure Found!', '🏆', reward);
        } else {
          _showResult('Empty Chest', '📦', 0);
        }

        if (reward > 0) {
          controller.gameBalance.value += reward;
          totalTreasure.value += reward;
          currentLevel.value++;
        }

        isExploring.value = false;
      }
    });
  }

  void _showResult(String title, String emoji, int amount) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo.shade700, Colors.indigo.shade900],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 80)),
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
      backgroundColor: const Color(0xFF2C1810),
      appBar: AppBar(
        title: const Text('Treasure Adventure'),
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
                    Icons.account_balance_wallet),
                _buildStatCard('Level', currentLevel.value, Icons.star),
                _buildStatCard('Treasure', totalTreasure.value, Icons.diamond),
              ],
            ),
          ),

          Expanded(
            child: Center(
              child: Obx(
                () => isExploring.value
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Colors.amber),
                          SizedBox(height: 16),
                          Text(
                            'Exploring...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    : const Text('🗺️', style: TextStyle(fontSize: 120)),
              ),
            ),
          ),

          // Controls
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Bet Amount',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => Wrap(
                    spacing: 12,
                    children: [20, 50, 100, 500].map((bet) {
                      return ChoiceChip(
                        label: Text('$bet'),
                        selected: currentBet.value == bet,
                        onSelected: (selected) {
                          if (selected) currentBet.value = bet;
                        },
                        selectedColor: AppColors.primary,
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: isExploring.value ? null : _explore,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Explore',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.amber, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
          Text(
            value.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
