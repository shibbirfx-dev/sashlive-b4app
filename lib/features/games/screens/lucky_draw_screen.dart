import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/games_controller.dart';

// ignore_for_file: unused_element
// This file is a games-embedded lucky draw widget; the routable LuckyDrawScreen
// lives in features/lucky_draw/screens/lucky_draw_screen.dart.
class _GamesLuckyDrawScreen extends StatefulWidget {
  const _GamesLuckyDrawScreen();

  @override
  State<_GamesLuckyDrawScreen> createState() => _GamesLuckyDrawScreenState();
}

class _GamesLuckyDrawScreenState extends State<_GamesLuckyDrawScreen>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _spinController;
  late Animation<double> _spinAnimation;
  bool _isSpinning = false;
  int _freeSpins = 3;
  final _random = Random();

  final List<Map<String, dynamic>> _prizes = [
    {
      'name': '100 Coins',
      'icon': '💰',
      'value': 100,
      'type': 'coins',
      'color': 0xFFFFD700,
      'probability': 0.30,
    },
    {
      'name': '500 Coins',
      'icon': '🏅',
      'value': 500,
      'type': 'coins',
      'color': 0xFFFF8C42,
      'probability': 0.20,
    },
    {
      'name': '1,000 Coins',
      'icon': '🏆',
      'value': 1000,
      'type': 'coins',
      'color': 0xFF2575FC,
      'probability': 0.15,
    },
    {
      'name': '5,000 Coins',
      'icon': '💎',
      'value': 5000,
      'type': 'coins',
      'color': 0xFF6A11CB,
      'probability': 0.10,
    },
    {
      'name': 'VIP 1 Day',
      'icon': '👑',
      'value': 1,
      'type': 'vip',
      'color': 0xFFFF4D8D,
      'probability': 0.08,
    },
    {
      'name': 'Avatar Frame',
      'icon': '🖼️',
      'value': 1,
      'type': 'frame',
      'color': 0xFF00C853,
      'probability': 0.07,
    },
    {
      'name': '50 Coins',
      'icon': '⭐',
      'value': 50,
      'type': 'coins',
      'color': 0xFF9E9E9E,
      'probability': 0.10,
    },
  ];

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    _spinController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3));
    _spinAnimation =
        CurvedAnimation(parent: _spinController, curve: Curves.decelerate);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _spinController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _pickPrize() {
    final rand = _random.nextDouble();
    double cumulative = 0;
    for (final prize in _prizes) {
      cumulative += prize['probability'] as double;
      if (rand <= cumulative) return prize;
    }
    return _prizes.last;
  }

  Future<void> _spin({bool useFree = false}) async {
    final controller = Get.find<GamesController>();
    if (!useFree && controller.gameBalance.value < 100) {
      Get.snackbar(
        'Insufficient Coins',
        'You need 100 coins to spin',
        backgroundColor: AppColors.error,
      );
      return;
    }
    if (!useFree) controller.gameBalance.value -= 100;
    if (useFree) setState(() => _freeSpins--);

    setState(() {
      _isSpinning = true;
    });
    _spinController.reset();
    await _spinController.forward();

    final prize = _pickPrize();
    setState(() {
      _isSpinning = false;
    });

    if (prize['type'] == 'coins') {
      controller.gameBalance.value += prize['value'] as int;
    }

    _confettiController.play();
    _showWinDialog(prize);
  }

  void _showWinDialog(Map<String, dynamic> prize) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(prize['icon'] as String, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 12),
            const Text(
              '🎉 Congratulations!',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You won ${prize['name']}!',
              style: TextStyle(
                color: Color(prize['color'] as int),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            GradientButton(
              text: 'Awesome!',
              onPressed: () => Get.back(),
              height: 44,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Lucky Draw'),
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
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${Get.find<GamesController>().gameBalance.value}',
                    style: const TextStyle(
                      color: AppColors.coinGold,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Wheel
                _buildWheel(),
                const SizedBox(height: 24),

                // Free spins indicator
                if (_freeSpins > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '🎰 $_freeSpins Free Spins Available!',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Spin buttons
                Row(
                  children: [
                    if (_freeSpins > 0)
                      Expanded(
                        child: GestureDetector(
                          onTap:
                              _isSpinning ? null : () => _spin(useFree: true),
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: AppColors.goldGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Center(
                              child: Text(
                                '🎁 Free Spin',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_freeSpins > 0) const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: _isSpinning ? null : () => _spin(),
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Center(
                            child: Text(
                              '🎡 Spin (100 coins)',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Prize list
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Possible Prizes',
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ...(_prizes.map(
                  (p) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Color(p['color'] as int).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Color(p['color'] as int).withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(p['icon'] as String,
                            style: const TextStyle(fontSize: 24)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            p['name'] as String,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${((p['probability'] as double) * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: Color(p['color'] as int),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
            ),
          ),
          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              particleDrag: 0.05,
              emissionFrequency: 0.05,
              numberOfParticles: 30,
              gravity: 0.1,
              colors: const [
                Colors.pink,
                Colors.blue,
                Colors.orange,
                Colors.green,
                Colors.purple,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWheel() {
    return Center(
      child: SizedBox(
        width: 280,
        height: 280,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Wheel
            AnimatedBuilder(
              animation: _spinAnimation,
              builder: (context, child) => Transform.rotate(
                angle: _spinAnimation.value * 2 * pi * 5,
                child: CustomPaint(
                  size: const Size(280, 280),
                  painter: _WheelPainter(_prizes),
                ),
              ),
            ),
            // Center button
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'SPIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            // Pointer
            Positioned(
              top: 0,
              child: Container(
                width: 20,
                height: 30,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(10),
                    bottomRight: Radius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<Map<String, dynamic>> prizes;
  _WheelPainter(this.prizes);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final sweepAngle = 2 * pi / prizes.length;

    for (int i = 0; i < prizes.length; i++) {
      final paint = Paint()
        ..color = Color(prizes[i]['color'] as int)
        ..style = PaintingStyle.fill;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweepAngle,
        sweepAngle,
        true,
        paint,
      );

      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweepAngle,
        sweepAngle,
        true,
        borderPaint,
      );

      final angle = i * sweepAngle + sweepAngle / 2;
      final textPainter = TextPainter(
        text: TextSpan(
          text: prizes[i]['icon'] as String,
          style: const TextStyle(fontSize: 20),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final textX =
          center.dx + cos(angle) * radius * 0.65 - textPainter.width / 2;
      final textY =
          center.dy + sin(angle) * radius * 0.65 - textPainter.height / 2;
      textPainter.paint(canvas, Offset(textX, textY));
    }

    canvas.drawCircle(center, 32, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
