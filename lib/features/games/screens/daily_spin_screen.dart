import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

// --- Spin prizes --------------------------------------------------------------
const _prizes = [
  {'label': '50 Coins', 'coins': 50, 'color': Color(0xFFFF4D8D), 'emoji': '💰'},
  {
    'label': '100 Coins',
    'coins': 100,
    'color': Color(0xFF6A11CB),
    'emoji': '🎁',
  },
  {
    'label': '200 Coins',
    'coins': 200,
    'color': Color(0xFF2575FC),
    'emoji': '⭐',
  },
  {'label': 'Try Again', 'coins': 0, 'color': Color(0xFF555555), 'emoji': '😔'},
  {
    'label': '500 Coins',
    'coins': 500,
    'color': Color(0xFFFF8C42),
    'emoji': '🏅',
  },
  {
    'label': '1K Coins',
    'coins': 1000,
    'color': Color(0xFF11998E),
    'emoji': '🏆',
  },
  {'label': '50 Coins', 'coins': 50, 'color': Color(0xFFFF4D8D), 'emoji': '💰'},
  {
    'label': '5K Coins',
    'coins': 5000,
    'color': Color(0xFFFFD700),
    'emoji': '👑',
  },
];

class DailySpinScreen extends StatefulWidget {
  const DailySpinScreen({super.key});
  @override
  State<DailySpinScreen> createState() => _DailySpinScreenState();
}

class _DailySpinScreenState extends State<DailySpinScreen>
    with TickerProviderStateMixin {
  late AnimationController _spinCtrl;
  late Animation<double> _spinAnim;
  late AnimationController _resultCtrl;

  double _currentAngle = 0;
  bool _isSpinning = false;
  int _freeSpinsLeft = 3;
  final int _paidSpinCost = 50;
  Map<String, dynamic>? _lastPrize;
  bool _showResult = false;
  int _totalCoinsWon = 0;
  final List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _spinCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _resultCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    _resultCtrl.dispose();
    super.dispose();
  }

  Future<void> _spin({bool paid = false}) async {
    if (_isSpinning) return;
    
    final controller = Get.find<GamesController>();
    
    setState(() {
      _isSpinning = true;
      _showResult = false;
    });

    // Request result from server
    final result = await controller.playGameOnServer(
      gameType: paid ? 'paid_spin' : 'daily_spin',
      betAmount: paid ? _paidSpinCost : 0,
    );

    if (result == null || result['success'] == false) {
      setState(() => _isSpinning = false);
      return;
    }

    if (!paid) {
      setState(() => _freeSpinsLeft--);
    }

    HapticFeedback.mediumImpact();

    final prizeIndex = (result['winIndex'] as num).toInt();
    final winAmount = (result['winAmount'] as num).toInt();

    const segmentAngle = (2 * math.pi) / 8; // _prizes has 8 elements
    final targetAngle = _currentAngle +
        (4 * 2 * math.pi) +
        (2 * math.pi -
            (prizeIndex * segmentAngle) -
            (segmentAngle / 2) -
            _currentAngle % (2 * math.pi));

    _spinAnim = Tween<double>(begin: _currentAngle, end: targetAngle).animate(
      CurvedAnimation(parent: _spinCtrl, curve: Curves.easeInOutCubic),
    );

    _spinCtrl.reset();
    _spinCtrl.forward().then((_) {
      _currentAngle = targetAngle % (2 * math.pi);
      final prize = _prizes[prizeIndex];
      setState(() {
        _isSpinning = false;
        _lastPrize = prize;
        _showResult = true;
        if (winAmount > 0) {
          _totalCoinsWon += winAmount;
          _history.insert(0, {'prize': prize, 'time': DateTime.now()});
        }
      });
      _resultCtrl.forward(from: 0);
      HapticFeedback.heavyImpact();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0020),
      body: Stack(
        children: [
          // Background stars
          ...List.generate(30, (i) => _Star(i)),
          // Main content
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                      const Spacer(),
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.goldGradient.createShader(b),
                        child: const Text(
                          'Daily Spin',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // History button
                      GestureDetector(
                        onTap: () => _showHistory(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.history_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Stats row
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatChip(
                        label: 'Free Spins',
                        value: '$_freeSpinsLeft',
                        icon: '🎰',
                        color: AppColors.primary,
                      ),
                      _StatChip(
                        label: 'Total Won',
                        value: _pkFmt(_totalCoinsWon),
                        icon: '💰',
                        color: AppColors.coinGold,
                      ),
                      _StatChip(
                        label: 'Paid Spin',
                        value: '$_paidSpinCost 🪙',
                        icon: '⭐',
                        color: AppColors.pkBlue,
                      ),
                    ],
                  ),
                ),
                // Wheel
                Expanded(
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Glow
                        Container(
                          width: 320,
                          height: 320,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.4),
                                blurRadius: 40,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                        ),
                        // Wheel
                        AnimatedBuilder(
                          animation: _spinCtrl,
                          builder: (_, __) {
                            final angle = _spinCtrl.isAnimating
                                ? _spinAnim.value
                                : _currentAngle;
                            return Transform.rotate(
                              angle: angle,
                              child: const CustomPaint(
                                size: Size(300, 300),
                                painter: _WheelPainter(prizes: _prizes),
                              ),
                            );
                          },
                        ),
                        // Center button
                        GestureDetector(
                          onTap: _freeSpinsLeft > 0 ? () => _spin() : null,
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              gradient: _freeSpinsLeft > 0
                                  ? AppColors.primaryGradient
                                  : const LinearGradient(
                                      colors: [
                                        Color(0xFF444444),
                                        Color(0xFF333333),
                                      ],
                                    ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.6),
                                  blurRadius: 16,
                                  spreadRadius: 2,
                                ),
                              ],
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'SPIN',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                if (_freeSpinsLeft > 0)
                                  const Text(
                                    'FREE',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 8,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        // Pointer
                        Positioned(
                          top: 0,
                          child: Container(
                            width: 0,
                            height: 0,
                            decoration: const BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: Colors.transparent,
                                  width: 12,
                                ),
                                right: BorderSide(
                                  color: Colors.transparent,
                                  width: 12,
                                ),
                                bottom:
                                    BorderSide(color: Colors.white, width: 28),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Result
                if (_showResult && _lastPrize != null)
                  AnimatedBuilder(
                    animation: _resultCtrl,
                    builder: (_, __) => Transform.scale(
                      scale: Curves.elasticOut.transform(_resultCtrl.value),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              (_lastPrize!['color'] as Color)
                                  .withValues(alpha: 0.8),
                              (_lastPrize!['color'] as Color)
                                  .withValues(alpha: 0.4),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border:
                              Border.all(color: _lastPrize!['color'] as Color),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _lastPrize!['emoji'] as String,
                              style: const TextStyle(fontSize: 32),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              children: [
                                Text(
                                  (_lastPrize!['coins'] as int) > 0
                                      ? 'You Won!'
                                      : 'Better Luck!',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  _lastPrize!['label'] as String,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                // Action buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _isSpinning ? null : () => _spin(paid: true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'Paid Spin',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '$_paidSpinCost coins',
                                  style: const TextStyle(
                                    color: AppColors.coinGold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: GestureDetector(
                          onTap: (_isSpinning || _freeSpinsLeft <= 0)
                              ? null
                              : () => _spin(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              gradient: _freeSpinsLeft > 0
                                  ? AppColors.primaryGradient
                                  : const LinearGradient(
                                      colors: [
                                        Color(0xFF444444),
                                        Color(0xFF333333),
                                      ],
                                    ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Text(
                                _freeSpinsLeft > 0
                                    ? '🎰 Free Spin ($_freeSpinsLeft left)'
                                    : '🚫 No Free Spins',
                                style: const TextStyle(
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showHistory() {
    Get.bottomSheet(
      Container(
        height: 400,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Spin History',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              child: _history.isEmpty
                  ? const Center(
                      child: Text(
                        'No spins yet!',
                        style: TextStyle(color: AppColors.grey),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _history.length,
                      itemBuilder: (_, i) {
                        final h = _history[i];
                        final prize = h['prize'] as Map<String, dynamic>;
                        return ListTile(
                          leading: Text(
                            prize['emoji'] as String,
                            style: const TextStyle(fontSize: 24),
                          ),
                          title: Text(
                            prize['label'] as String,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          trailing: Text(
                            '+${prize['coins']} ??',
                            style: const TextStyle(
                              color: AppColors.coinGold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Wheel Painter ------------------------------------------------------------
class _WheelPainter extends CustomPainter {
  final List<Map<String, dynamic>> prizes;
  const _WheelPainter({required this.prizes});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final segmentAngle = (2 * math.pi) / prizes.length;

    for (int i = 0; i < prizes.length; i++) {
      final startAngle = i * segmentAngle - math.pi / 2;
      final paint = Paint()
        ..color = prizes[i]['color'] as Color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segmentAngle,
        true,
        paint,
      );

      // Divider lines
      final linePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      final lineEnd = Offset(
        center.dx + radius * math.cos(startAngle),
        center.dy + radius * math.sin(startAngle),
      );
      canvas.drawLine(center, lineEnd, linePaint);

      // Text
      final textAngle = startAngle + segmentAngle / 2;
      final textRadius = radius * 0.65;
      final textCenter = Offset(
        center.dx + textRadius * math.cos(textAngle),
        center.dy + textRadius * math.sin(textAngle),
      );

      canvas.save();
      canvas.translate(textCenter.dx, textCenter.dy);
      canvas.rotate(textAngle + math.pi / 2);

      // Emoji
      final emojiPainter = TextPainter(
        text: TextSpan(
          text: prizes[i]['emoji'] as String,
          style: const TextStyle(fontSize: 18),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      emojiPainter.paint(
        canvas,
        Offset(-emojiPainter.width / 2, -emojiPainter.height - 2),
      );

      // Label
      final labelPainter = TextPainter(
        text: TextSpan(
          text: prizes[i]['label'] as String,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      labelPainter.paint(canvas, Offset(-labelPainter.width / 2, 2));

      canvas.restore();
    }

    // Outer ring
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, ringPaint);

    // Inner circle
    final innerPaint = Paint()
      ..color = const Color(0xFF1A1A2E)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 36, innerPaint);
    canvas.drawCircle(center, 36, ringPaint);
  }

  @override
  bool shouldRepaint(_WheelPainter old) => false;
}

// --- Star background ----------------------------------------------------------
class _Star extends StatelessWidget {
  final int seed;
  const _Star(this.seed);

  @override
  Widget build(BuildContext context) {
    final rng = math.Random(seed);
    final x = rng.nextDouble();
    final y = rng.nextDouble();
    final size = rng.nextDouble() * 3 + 1;
    return Positioned(
      left: x * MediaQuery.of(context).size.width,
      top: y * MediaQuery.of(context).size.height,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: rng.nextDouble() * 0.6 + 0.2),
          shape: BoxShape.circle,
        ),
      )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .fadeIn(duration: Duration(milliseconds: 800 + rng.nextInt(1200)))
          .then()
          .fadeOut(duration: Duration(milliseconds: 800 + rng.nextInt(1200))),
    );
  }
}

// --- Stat chip ----------------------------------------------------------------
class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final String icon;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.grey, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

String _pkFmt(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return n.toString();
}
