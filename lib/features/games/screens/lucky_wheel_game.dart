import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

// ── Wheel segment data ────────────────────────────────────────────────────────

class _Segment {
  final String label;
  final int value; // 0 = JACKPOT
  final Color color;
  final Color textColor;

  const _Segment({
    required this.label,
    required this.value,
    required this.color,
    this.textColor = Colors.white,
  });
}

const List<_Segment> _segments = [
  _Segment(label: '10', value: 10, color: Color(0xFF6A11CB)),
  _Segment(label: '50', value: 50, color: Color(0xFFFF4D8D)),
  _Segment(label: '100', value: 100, color: Color(0xFF11998E)),
  _Segment(label: '200', value: 200, color: Color(0xFF2575FC)),
  _Segment(label: '500', value: 500, color: Color(0xFFF7971E)),
  _Segment(label: '1000', value: 1000, color: Color(0xFF9C27B0)),
  _Segment(label: '5000', value: 5000, color: Color(0xFFFF0844)),
  _Segment(
    label: 'JACKPOT',
    value: 0,
    color: Color(0xFFFFD700),
    textColor: Colors.black,
  ),
];

const List<int> _betOptions = [10, 50, 100, 500];

// ── Screen ────────────────────────────────────────────────────────────────────

class LuckyWheelGame extends StatefulWidget {
  const LuckyWheelGame({super.key});

  @override
  State<LuckyWheelGame> createState() => _LuckyWheelGameState();
}

class _LuckyWheelGameState extends State<LuckyWheelGame>
    with TickerProviderStateMixin {
  late final AnimationController _spinController;
  late final AnimationController _confettiController;
  late final GamesController _gamesController;

  double _currentAngle = 0;
  bool _isSpinning = false;
  int _selectedBet = 10;
  final List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _gamesController = Get.find<GamesController>();

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4500),
    );

    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
  }

  @override
  void dispose() {
    _spinController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _spin() async {
    if (_isSpinning) return;
    
    setState(() => _isSpinning = true);

    // Request result from server
    final result = await _gamesController.playGameOnServer(
      gameType: 'lucky_wheel',
      betAmount: _selectedBet,
    );

    if (result == null || result['success'] == false) {
      setState(() => _isSpinning = false);
      return;
    }

    final winIndex = (result['winIndex'] as num).toInt();
    final winAmount = (result['winAmount'] as num).toInt();

    final rng = math.Random();
    final segmentAngle = (2 * math.pi) / _segments.length;

    // Calculate target angle: multiple full rotations + land on segment
    final extraSpins = 5 + rng.nextInt(3); // 5-7 full spins
    final targetAngle = _currentAngle +
        (extraSpins * 2 * math.pi) +
        (2 * math.pi - (winIndex * segmentAngle + segmentAngle / 2));

    final animation = Tween<double>(
      begin: _currentAngle,
      end: targetAngle,
    ).animate(CurvedAnimation(
      parent: _spinController,
      curve: Curves.easeOutCubic,
    ));

    _spinController.reset();
    _spinController.forward();

    animation.addListener(() {
      setState(() {
        _currentAngle = animation.value;
      });
    });

    _spinController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _currentAngle = targetAngle % (2 * math.pi);
        _onSpinComplete(winIndex, winAmount);
      }
    });
  }

  void _onSpinComplete(int winIndex, int winAmount) {
    final segment = _segments[winIndex];

    setState(() {
      _isSpinning = false;
      _history.insert(0, {
        'label': segment.label,
        'value': winAmount,
        'color': segment.color,
        'time': DateTime.now(),
      });
      if (_history.length > 5) _history.removeLast();
    });

    if (winAmount >= 1000) {
      _confettiController.forward(from: 0);
    }

    _showResultDialog(segment, winAmount);
  }

  void _showResultDialog(_Segment segment, int winAmount) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _WinDialog(
        segment: segment,
        winAmount: winAmount,
        onSpin: () {
          Navigator.of(context).pop();
          _spin();
        },
        onClose: () => Navigator.of(context).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0D0D2B),
                Color(0xFF1A0A2E),
                AppColors.background
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        _buildWheel(),
                        const SizedBox(height: 24),
                        _buildBetSelector(),
                        const SizedBox(height: 20),
                        _buildSpinButton(),
                        const SizedBox(height: 24),
                        _buildHistory(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColors.white, size: 18),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              '🎡 Lucky Wheel',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Obx(() => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🪙', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 4),
                    Text(
                      _formatNumber(_gamesController.gameBalance.value),
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildWheel() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow ring
        Container(
          width: 300,
          height: 300,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6A11CB).withValues(alpha: 0.5),
                blurRadius: 40,
                spreadRadius: 10,
              ),
            ],
          ),
        ),
        // Wheel
        Transform.rotate(
          angle: _currentAngle,
          child: const CustomPaint(
            size: Size(280, 280),
            painter: _WheelPainter(segments: _segments),
          ),
        ),
        // Center hub
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.goldGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.coinGold.withValues(alpha: 0.6),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Center(
            child: Text('🎯', style: TextStyle(fontSize: 22)),
          ),
        ),
        // Pointer
        Positioned(
          top: 0,
          child: CustomPaint(
            size: const Size(24, 36),
            painter: _PointerPainter(),
          ),
        ),
      ],
    );
  }

  Widget _buildBetSelector() {
    return Column(
      children: [
        const Text(
          'Select Bet Amount',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _betOptions.map((bet) {
            final isSelected = bet == _selectedBet;
            return GestureDetector(
              onTap:
                  _isSpinning ? null : () => setState(() => _selectedBet = bet),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.goldGradient : null,
                  color: isSelected ? null : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : AppColors.border,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.coinGold.withValues(alpha: 0.4),
                            blurRadius: 10,
                          )
                        ]
                      : null,
                ),
                child: Text(
                  '$bet 🪙',
                  style: TextStyle(
                    color: isSelected ? Colors.black : AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSpinButton() {
    return GestureDetector(
      onTap: _isSpinning ? null : _spin,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 180,
        height: 54,
        decoration: BoxDecoration(
          gradient: _isSpinning
              ? const LinearGradient(
                  colors: [Color(0xFF444444), Color(0xFF333333)])
              : AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(27),
          boxShadow: _isSpinning
              ? null
              : [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Center(
          child: _isSpinning
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : const Text(
                  '🎡  SPIN!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildHistory() {
    if (_history.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Spins',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _history.map((h) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (h['color'] as Color).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: (h['color'] as Color).withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  h['label'] as String,
                  style: TextStyle(
                    color: h['color'] as Color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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

// ── Wheel Painter ─────────────────────────────────────────────────────────────

class _WheelPainter extends CustomPainter {
  final List<_Segment> segments;

  const _WheelPainter({required this.segments});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final segmentAngle = (2 * math.pi) / segments.length;
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < segments.length; i++) {
      final startAngle = i * segmentAngle - math.pi / 2;
      paint.color = segments[i].color;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segmentAngle,
        true,
        paint,
      );

      // Segment border
      final borderPaint = Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.black.withValues(alpha: 0.3)
        ..strokeWidth = 1.5;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segmentAngle,
        true,
        borderPaint,
      );

      // Label
      final textAngle = startAngle + segmentAngle / 2;
      final textRadius = radius * 0.65;
      final textX = center.dx + textRadius * math.cos(textAngle);
      final textY = center.dy + textRadius * math.sin(textAngle);

      canvas.save();
      canvas.translate(textX, textY);
      canvas.rotate(textAngle + math.pi / 2);

      final textPainter = TextPainter(
        text: TextSpan(
          text: segments[i].label,
          style: TextStyle(
            color: segments[i].textColor,
            fontSize: segments[i].label.length > 4 ? 9 : 13,
            fontWeight: FontWeight.w800,
            shadows: const [
              Shadow(color: Colors.black54, blurRadius: 4),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );

      canvas.restore();
    }

    // Outer ring
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColors.coinGold.withValues(alpha: 0.8)
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius - 2, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) => false;
}

// ── Pointer Painter ───────────────────────────────────────────────────────────

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.coinGold
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(path, shadowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Win Dialog ────────────────────────────────────────────────────────────────

class _WinDialog extends StatelessWidget {
  final _Segment segment;
  final int winAmount;
  final VoidCallback onSpin;
  final VoidCallback onClose;

  const _WinDialog({
    required this.segment,
    required this.winAmount,
    required this.onSpin,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final isJackpot = segment.value == 0;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isJackpot
                ? [const Color(0xFF2D2000), const Color(0xFF1A1200)]
                : [const Color(0xFF1A0A2E), const Color(0xFF0D0D0D)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isJackpot
                ? AppColors.coinGold
                : segment.color.withValues(alpha: 0.6),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isJackpot ? AppColors.coinGold : segment.color)
                  .withValues(alpha: 0.4),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isJackpot ? '🎉 JACKPOT! 🎉' : '🎊 You Won!',
              style: TextStyle(
                color: isJackpot ? AppColors.coinGold : AppColors.white,
                fontSize: isJackpot ? 26 : 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: segment.color.withValues(alpha: 0.2),
                border: Border.all(color: segment.color, width: 2),
              ),
              child: Center(
                child: Text(
                  isJackpot ? '💰' : '🪙',
                  style: const TextStyle(fontSize: 36),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ShaderMask(
              shaderCallback: (bounds) =>
                  AppColors.goldGradient.createShader(bounds),
              child: Text(
                '+$winAmount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const Text(
              'SC',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onClose,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Center(
                        child: Text(
                          'Close',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: onSpin,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Spin Again',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

String _formatNumber(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return n.toString();
}
