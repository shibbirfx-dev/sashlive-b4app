import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Lucky Flip  SashLive-style card flip mini-game
/// Spend coins to flip cards and win prizes
class LuckyFlipScreen extends StatefulWidget {
  const LuckyFlipScreen({super.key});
  @override
  State<LuckyFlipScreen> createState() => _LuckyFlipScreenState();
}

class _LuckyFlipScreenState extends State<LuckyFlipScreen>
    with TickerProviderStateMixin {
  static const _prizes = [
    {
      'label': '50 Coins',
      'icon': '💰',
      'value': 50,
      'type': 'coins',
      'color': Color(0xFFFFD700),
    },
    {
      'label': '100 Coins',
      'icon': '⭐',
      'value': 100,
      'type': 'coins',
      'color': Color(0xFFFFD700),
    },
    {
      'label': '500 Coins',
      'icon': '🏅',
      'value': 500,
      'type': 'coins',
      'color': Color(0xFFFF8C42),
    },
    {
      'label': '1000 Coins',
      'icon': '🏆',
      'value': 1000,
      'type': 'coins',
      'color': Color(0xFF00BFFF),
    },
    {
      'label': '10 Diamonds',
      'icon': '💎',
      'value': 10,
      'type': 'diamonds',
      'color': Color(0xFF6A11CB),
    },
    {
      'label': '50 Diamonds',
      'icon': '💠',
      'value': 50,
      'type': 'diamonds',
      'color': Color(0xFF2575FC),
    },
    {
      'label': 'Rose Gift',
      'icon': '🌹',
      'value': 1,
      'type': 'gift',
      'color': Color(0xFFFF4D8D),
    },
    {
      'label': 'Try Again',
      'icon': '🔄',
      'value': 0,
      'type': 'retry',
      'color': Color(0xFF888888),
    },
    {
      'label': 'Try Again',
      'icon': '🔄',
      'value': 0,
      'type': 'retry',
      'color': Color(0xFF888888),
    },
  ];

  static const _costPerFlip = 50; // coins per flip
  static const _gridSize = 9;

  late List<bool> _flipped;
  late List<int> _prizeIndices;
  late List<AnimationController> _flipControllers;
  late List<Animation<double>> _flipAnimations;

  int _flipsLeft = 3;
  bool _isFlipping = false;
  Map<String, dynamic>? _lastPrize;
  int _totalWon = 0;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _initGame() {
    _flipped = List.filled(_gridSize, false);
    _prizeIndices = List.generate(_gridSize, (i) => i % _prizes.length)
      ..shuffle(math.Random());
    _flipControllers = List.generate(
      _gridSize,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 600),
      ),
    );
    _flipAnimations = _flipControllers
        .map((c) => Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(parent: c, curve: Curves.easeInOut),
            ),)
        .toList();
  }

  @override
  void dispose() {
    for (final c in _flipControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _flipCard(int index) async {
    if (_flipped[index] || _isFlipping || _flipsLeft <= 0) return;

    final mock = MockService.enabled ? Get.find<MockService>() : null;
    if (mock != null && !mock.spendCoins(_costPerFlip)) {
      Get.snackbar('Not Enough Coins', 'You need $_costPerFlip coins to flip',
          backgroundColor: AppColors.error, colorText: Colors.white,);
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _isFlipping = true;
      _flipped[index] = true;
      _flipsLeft--;
    });

    await _flipControllers[index].forward();

    final prize = _prizes[_prizeIndices[index]];
    setState(() {
      _lastPrize = prize;
      _isFlipping = false;
    });

    // Award prize
    if (prize['type'] == 'coins' && mock != null) {
      mock.addCoins(prize['value'] as int);
      _totalWon += prize['value'] as int;
    } else if (prize['type'] == 'diamonds' && mock != null) {
      _totalWon += (prize['value'] as int) * 100;
    }

    if (prize['type'] != 'retry') {
      _showPrizeDialog(prize);
    }
  }

  void _showPrizeDialog(Map<String, dynamic> prize) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(prize['icon'] as String,
                  style: const TextStyle(fontSize: 64),),
              const SizedBox(height: 12),
              ShaderMask(
                shaderCallback: (b) =>
                    AppColors.primaryGradient.createShader(b),
                child: const Text('You Won!',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,),),
              ),
              const SizedBox(height: 8),
              Text(prize['label'] as String,
                  style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,),),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Awesome!',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,),),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _resetGame() {
    for (final c in _flipControllers) {
      c.dispose();
    }
    setState(() {
      _flipsLeft = 3;
      _lastPrize = null;
      _initGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Lucky Flip'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.monetization_on_rounded,
                    color: AppColors.coinGold, size: 18,),
                const SizedBox(width: 4),
                MockService.enabled
                    ? Obx(() {
                        final mock = Get.find<MockService>();
                        return Text(
                          '${mock.currentUser.value?.coins ?? 0}',
                          style: const TextStyle(
                              color: AppColors.coinGold,
                              fontWeight: FontWeight.w800,),
                        );
                      })
                    : const Text('0',
                        style: TextStyle(
                            color: AppColors.coinGold,
                            fontWeight: FontWeight.w800,),),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header info
          _buildHeader(),
          const SizedBox(height: 16),
          // Card grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: _gridSize,
                itemBuilder: (_, i) => _FlipCard(
                  index: i,
                  isFlipped: _flipped[i],
                  prize: _prizes[_prizeIndices[i]],
                  animation: _flipAnimations[i],
                  onTap: () => _flipCard(i),
                  canFlip: !_flipped[i] && _flipsLeft > 0 && !_isFlipping,
                ),
              ),
            ),
          ),
          // Bottom bar
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _InfoChip(
              label: 'Flips Left',
              value: '$_flipsLeft',
              color: AppColors.primary,),
          const _InfoChip(
              label: 'Cost/Flip',
              value: '$_costPerFlip ??',
              color: AppColors.coinGold,),
          _InfoChip(
              label: 'Won Today',
              value: '$_totalWon ??',
              color: AppColors.success,),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          if (_lastPrize != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_lastPrize!['icon'] as String,
                      style: const TextStyle(fontSize: 20),),
                  const SizedBox(width: 8),
                  Text('Last: ${_lastPrize!['label']}',
                      style: const TextStyle(
                          color: AppColors.white, fontWeight: FontWeight.w600,),),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _flipsLeft == 0 ? _resetGame : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient:
                          _flipsLeft == 0 ? AppColors.primaryGradient : null,
                      color: _flipsLeft == 0 ? null : AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: _flipsLeft == 0
                          ? null
                          : Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _flipsLeft == 0
                              ? Icons.refresh_rounded
                              : Icons.touch_app_rounded,
                          color:
                              _flipsLeft == 0 ? Colors.white : AppColors.grey,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _flipsLeft == 0
                              ? 'Play Again (150 ??)'
                              : 'Tap a card to flip ($_flipsLeft left)',
                          style: TextStyle(
                            color:
                                _flipsLeft == 0 ? Colors.white : AppColors.grey,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label, value;
  final Color color;
  const _InfoChip(
      {required this.label, required this.value, required this.color,});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color, fontSize: 16, fontWeight: FontWeight.w800,),),
        Text(label,
            style: const TextStyle(color: AppColors.grey, fontSize: 10),),
      ],
    );
  }
}

class _FlipCard extends StatelessWidget {
  final int index;
  final bool isFlipped;
  final Map<String, dynamic> prize;
  final Animation<double> animation;
  final VoidCallback onTap;
  final bool canFlip;

  const _FlipCard({
    required this.index,
    required this.isFlipped,
    required this.prize,
    required this.animation,
    required this.onTap,
    required this.canFlip,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: canFlip ? onTap : null,
      child: AnimatedBuilder(
        animation: animation,
        builder: (_, __) {
          final angle = animation.value * math.pi;
          final showFront = angle < math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: showFront ? _buildBack() : _buildFront(),
          );
        },
      ),
    );
  }

  Widget _buildBack() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: canFlip
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🃏', style: TextStyle(fontSize: 32)),
          const SizedBox(height: 6),
          Text('Flip!',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,),),
        ],
      ),
    );
  }

  Widget _buildFront() {
    final color = prize['color'] as Color;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(math.pi),
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(prize['icon'] as String, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 6),
            Text(prize['label'] as String,
                style: TextStyle(
                    color: color, fontSize: 10, fontWeight: FontWeight.w700,),
                textAlign: TextAlign.center,
                maxLines: 2,),
          ],
        ),
      ),
    );
  }
}

