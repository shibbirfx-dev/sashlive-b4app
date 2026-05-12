import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

// ── Fish type data ────────────────────────────────────────────────────────────

class _FishType {
  final String emoji;
  final int value;
  final double probability;
  const _FishType(this.emoji, this.value, this.probability);
}

const List<_FishType> _kFishData = [
  _FishType('🐟', 10, 0.40),
  _FishType('🐠', 20, 0.25),
  _FishType('🐡', 50, 0.15),
  _FishType('🦈', 100, 0.10),
  _FishType('🐙', 200, 0.07),
  _FishType('🦑', 500, 0.03),
];

// ── Fish instance ─────────────────────────────────────────────────────────────

class _Fish {
  final int id;
  final _FishType type;
  final double x;
  final double y;
  const _Fish({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
  });
}

// ── Screen ────────────────────────────────────────────────────────────────────

/// Ocean Hunt — tap fish to win coins before they swim away.
class OceanHuntGame extends StatefulWidget {
  const OceanHuntGame({super.key});

  @override
  State<OceanHuntGame> createState() => _OceanHuntGameState();
}

class _OceanHuntGameState extends State<OceanHuntGame>
    with SingleTickerProviderStateMixin {
  final GamesController _ctrl = Get.find<GamesController>();

  int _currentBet = 10;
  int _totalWinnings = 0;
  final List<_Fish> _fishes = [];
  final Random _random = Random();

  Timer? _spawnTimer;
  late AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    // Spawn a fish every 600 ms
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 600), (_) {
      if (!mounted) return;
      _spawnFish();
    });
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    _waveCtrl.dispose();
    super.dispose();
  }

  // ── Game logic ──────────────────────────────────────────────────────────────

  void _spawnFish() {
    // Pick fish type by weighted probability
    final roll = _random.nextDouble();
    double cumulative = 0;
    _FishType type = _kFishData.last;
    for (final f in _kFishData) {
      cumulative += f.probability;
      if (roll <= cumulative) {
        type = f;
        break;
      }
    }

    setState(() {
      _fishes.add(_Fish(
        id: DateTime.now().microsecondsSinceEpoch,
        type: type,
        x: _random.nextDouble(),
        y: _random.nextDouble() * 0.65 + 0.05,
      ));
      if (_fishes.length > 15) _fishes.removeAt(0);
    });
  }

  void _shootFish(_Fish fish) {
    if (_ctrl.gameBalance.value < _currentBet) {
      Get.snackbar(
        'Insufficient Balance',
        'Add more coins to continue',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _ctrl.gameBalance.value -= _currentBet;

    // 60 % catch rate
    if (_random.nextDouble() < 0.60) {
      final win =
          (fish.type.value * (_currentBet / 10)).toInt().clamp(1, 99999);
      setState(() {
        _totalWinnings += win;
        _fishes.remove(fish);
      });
      _ctrl.gameBalance.value += win;

      Get.snackbar(
        '${fish.type.emoji} Caught!',
        'You won $win coins!',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        duration: const Duration(seconds: 1),
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      setState(() => _fishes.remove(fish));
      Get.snackbar(
        'Missed!',
        'The fish got away.',
        backgroundColor: AppColors.surface,
        colorText: AppColors.textSecondary,
        duration: const Duration(milliseconds: 800),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF001F3F),
      appBar: AppBar(
        title: const Text('🌊 Ocean Hunt'),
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
                      '${_ctrl.gameBalance.value}',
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
          // Ocean gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF001F3F),
                  Color(0xFF003D7A),
                  Color(0xFF0074D9),
                ],
              ),
            ),
          ),

          // Animated wave shimmer
          AnimatedBuilder(
            animation: _waveCtrl,
            builder: (_, __) => Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 80,
              child: Opacity(
                opacity: 0.12,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.4),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                      begin: Alignment(-1 + _waveCtrl.value * 2, 0),
                      end: Alignment(1 + _waveCtrl.value * 2, 0),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Fish targets
          ...(_fishes.map((fish) {
            return AnimatedPositioned(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOut,
              left: fish.x * (size.width - 90),
              top: fish.y * (size.height - 220),
              child: GestureDetector(
                onTap: () => _shootFish(fish),
                child: _FishWidget(fish: fish),
              ),
            );
          })),

          // Stats bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _StatBadge(
                        label: 'Balance', value: _ctrl.gameBalance.value),
                    _StatBadge(label: 'Winnings', value: _totalWinnings),
                  ],
                ),
              ),
            ),
          ),

          // Bet controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BetControls(
              currentBet: _currentBet,
              onBetChanged: (b) => setState(() => _currentBet = b),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Fish widget ───────────────────────────────────────────────────────────────

class _FishWidget extends StatelessWidget {
  final _Fish fish;
  const _FishWidget({required this.fish});

  @override
  Widget build(BuildContext context) {
    const sizes = [40.0, 48.0, 56.0, 72.0, 88.0, 100.0];
    final idx = _kFishData.indexOf(fish.type);
    final sz = (idx >= 0 && idx < sizes.length) ? sizes[idx] : 48.0;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(fish.type.emoji, style: TextStyle(fontSize: sz * 0.55)),
          Text(
            '${fish.type.value}x',
            style: const TextStyle(
              color: Colors.yellow,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stat badge ────────────────────────────────────────────────────────────────

class _StatBadge extends StatelessWidget {
  final String label;
  final int value;
  const _StatBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
          Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bet controls ──────────────────────────────────────────────────────────────

class _BetControls extends StatelessWidget {
  final int currentBet;
  final ValueChanged<int> onBetChanged;
  const _BetControls({required this.currentBet, required this.onBetChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Bet per Shot',
            style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [10, 50, 100, 500].map((bet) {
              final sel = currentBet == bet;
              return GestureDetector(
                onTap: () => onBetChanged(bet),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: sel ? AppColors.primaryGradient : null,
                    color: sel ? null : Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: sel
                          ? Colors.transparent
                          : Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    '$bet 🪙',
                    style: TextStyle(
                      color: sel ? Colors.white : Colors.white70,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
