import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/games_controller.dart';

/// Jungle Hunt Game — tap animals to earn points before time runs out.
class JungleHuntGame extends StatefulWidget {
  const JungleHuntGame({super.key});

  @override
  State<JungleHuntGame> createState() => _JungleHuntGameState();
}

class _JungleHuntGameState extends State<JungleHuntGame> {
  final GamesController _gamesCtrl = Get.find<GamesController>();

  int _betAmount = 10;
  int _score = 0;
  int _timeLeft = 60;
  bool _isPlaying = false;

  final List<Map<String, dynamic>> _targets = [];
  final Random _random = Random();

  Timer? _gameTimer;
  Timer? _spawnTimer;

  static const _animals = [
    {'emoji': '🦁', 'points': 100},
    {'emoji': '🐯', 'points': 150},
    {'emoji': '🐘', 'points': 80},
    {'emoji': '🦒', 'points': 120},
    {'emoji': '🦓', 'points': 90},
    {'emoji': '🐆', 'points': 200},
    {'emoji': '🦏', 'points': 60},
  ];

  @override
  void dispose() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    super.dispose();
  }

  // ── Game lifecycle ──────────────────────────────────────────────────────────

  void _startGame() {
    if (_gamesCtrl.gameBalance.value < _betAmount) {
      Get.snackbar(
        'Insufficient Balance',
        'You need at least $_betAmount coins to play.',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _gamesCtrl.gameBalance.value -= _betAmount;

    setState(() {
      _isPlaying = true;
      _score = 0;
      _timeLeft = 60;
      _targets.clear();
    });

    // Countdown timer — ticks every second
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) {
        t.cancel();
        _endGame();
      }
    });

    // Spawn timer — adds a new target every 1.2 s
    _spawnTimer?.cancel();
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 1200), (t) {
      if (!mounted || !_isPlaying) {
        t.cancel();
        return;
      }
      _spawnTarget();
    });
  }

  void _spawnTarget() {
    final size = MediaQuery.of(context).size;
    final animal = _animals[_random.nextInt(_animals.length)];
    setState(() {
      _targets.add({
        'id': DateTime.now().microsecondsSinceEpoch,
        'emoji': animal['emoji'],
        'points': animal['points'],
        'x': _random.nextDouble() * (size.width - 80),
        'y': _random.nextDouble() * (size.height - 260) + 100,
      });
      // Keep at most 12 targets on screen
      if (_targets.length > 12) _targets.removeAt(0);
    });
  }

  void _shootTarget(Map<String, dynamic> target) {
    setState(() {
      _score += target['points'] as int;
      _targets.remove(target);
    });
  }

  void _endGame() {
    _spawnTimer?.cancel();
    if (!mounted) return;
    setState(() => _isPlaying = false);

    final winnings = (_score * _betAmount / 100).toInt();
    _gamesCtrl.gameBalance.value += winnings;

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '🏁 Game Over!',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Score: $_score',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You won: $winnings coins!',
              style: const TextStyle(
                color: AppColors.coinGold,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Exit',
              style: TextStyle(color: AppColors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _startGame();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B5E20),
      appBar: AppBar(
        title: const Text('🌿 Jungle Hunt'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Obx(() => Row(
                  children: [
                    const Icon(Icons.monetization_on_rounded,
                        color: AppColors.coinGold, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${_gamesCtrl.gameBalance.value}',
                      style: const TextStyle(
                        color: AppColors.coinGold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Game area
          if (_isPlaying) _buildGameArea() else _buildStartScreen(),
          // HUD overlay
          if (_isPlaying) _buildHUD(),
        ],
      ),
    );
  }

  Widget _buildStartScreen() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🦁 Jungle Hunt',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tap animals to earn points!\nRarer animals give more points.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // Animal legend
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _animals
                  .map((a) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${a['emoji']}  ${a['points']} pts',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 24),
            const Text(
              'Select Bet Amount:',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [10, 50, 100, 500].map((amount) {
                final sel = _betAmount == amount;
                return GestureDetector(
                  onTap: () => setState(() => _betAmount = amount),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.primaryGradient : null,
                      color: sel ? null : Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: sel ? Colors.transparent : Colors.white24,
                      ),
                    ),
                    child: Text(
                      '$amount 🪙',
                      style: TextStyle(
                        color: sel ? Colors.white : Colors.white70,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            GradientButton(
              text: '🎯 Start Hunt',
              onPressed: _startGame,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameArea() {
    return Stack(
      children: _targets.map((target) {
        return Positioned(
          left: target['x'] as double,
          top: target['y'] as double,
          child: GestureDetector(
            onTap: () => _shootTarget(target),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    target['emoji'] as String,
                    style: const TextStyle(fontSize: 44),
                  ),
                  Text(
                    '+${target['points']}',
                    style: const TextStyle(
                      color: AppColors.coinGold,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHUD() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _HudChip(
              icon: '🎯',
              label: 'Score',
              value: '$_score',
              color: AppColors.primary,
            ),
            // Time bar
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_timeLeft}s',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _timeLeft / 60,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _timeLeft > 20
                              ? AppColors.success
                              : _timeLeft > 10
                                  ? AppColors.warning
                                  : AppColors.error,
                        ),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _HudChip(
              icon: '🪙',
              label: 'Bet',
              value: '$_betAmount',
              color: AppColors.coinGold,
            ),
          ],
        ),
      ),
    );
  }
}

class _HudChip extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color color;

  const _HudChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 9),
          ),
        ],
      ),
    );
  }
}
