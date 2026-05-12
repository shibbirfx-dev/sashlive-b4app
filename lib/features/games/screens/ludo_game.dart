import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

class LudoGame extends StatefulWidget {
  const LudoGame({super.key});

  @override
  State<LudoGame> createState() => _LudoGameState();
}

class _LudoGameState extends State<LudoGame> {
  final GamesController controller = Get.find<GamesController>();
  final Random _random = Random();
  int _diceValue = 1;
  bool _isRolling = false;
  int _currentPlayer = 0;
  final List<Color> _playerColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
  ];
  final List<String> _playerNames = ['You', 'Bot 1', 'Bot 2', 'Bot 3'];
  final List<int> _playerPositions = [0, 0, 0, 0];
  bool _gameStarted = false;

  void _rollDice() {
    if (_isRolling) return;
    setState(() {
      _isRolling = true;
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      final roll = _random.nextInt(6) + 1;
      setState(() {
        _diceValue = roll;
        _isRolling = false;
        if (_gameStarted) {
          _playerPositions[_currentPlayer] =
              (_playerPositions[_currentPlayer] + roll) % 52;
          _currentPlayer = (_currentPlayer + 1) % 4;
          if (_playerPositions[0] >= 51) {
            _showWinDialog();
          }
        }
      });
    });
  }

  void _showWinDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        title:
            const Text('🏆 You Win!', style: TextStyle(color: AppColors.white)),
        content: const Text(
          'Congratulations! You reached home first!',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Get.back();
              setState(() {
                _playerPositions.fillRange(0, 4, 0);
                _gameStarted = false;
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text('Ludo'),
        backgroundColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Obx(
              () => Row(
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: AppColors.coinGold,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${controller.gameBalance.value}',
                    style: const TextStyle(
                      color: AppColors.coinGold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Board
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300, width: 2),
                  ),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 11,
                    ),
                    itemCount: 121,
                    itemBuilder: (context, index) {
                      final row = index ~/ 11;
                      final col = index % 11;
                      Color cellColor = Colors.white;
                      if (row < 5 && col < 5) cellColor = Colors.red.shade100;
                      if (row < 5 && col > 5) cellColor = Colors.blue.shade100;
                      if (row > 5 && col < 5) cellColor = Colors.green.shade100;
                      if (row > 5 && col > 5) {
                        cellColor = Colors.yellow.shade100;
                      }
                      if (row == 5 && col == 5) {
                        cellColor = Colors.grey.shade200;
                      }
                      return Container(
                        decoration: BoxDecoration(
                          color: cellColor,
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 0.5,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // Players & dice
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.black.withValues(alpha: 0.3),
            child: Column(
              children: [
                // Current player indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    4,
                    (i) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _currentPlayer == i
                            ? _playerColors[i].withValues(alpha: 0.3)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _currentPlayer == i
                              ? _playerColors[i]
                              : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        _playerNames[i],
                        style: TextStyle(
                          color: _playerColors[i],
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Dice
                    GestureDetector(
                      onTap: _rollDice,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withValues(alpha: 0.3),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            ['⚀', '⚁', '⚂', '⚃', '⚄', '⚅'][_diceValue - 1],
                            style: const TextStyle(fontSize: 40),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    ElevatedButton(
                      onPressed: () {
                        if (!_gameStarted) {
                          setState(() => _gameStarted = true);
                          Get.snackbar(
                            'Game Started!',
                            'Roll the dice to move',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        } else {
                          _rollDice();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _gameStarted ? 'Roll Dice' : 'Start Game',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
