import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Live Countdown Screen ----------------------------------------------------
// Pre-stream countdown with hype building features
class LiveCountdownScreen extends StatefulWidget {
  const LiveCountdownScreen({super.key});
  @override
  State<LiveCountdownScreen> createState() => _LiveCountdownScreenState();
}

class _LiveCountdownScreenState extends State<LiveCountdownScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late AnimationController _countCtrl;
  late Animation<double> _scaleAnim;

  int _countdown = 5;
  bool _started = false;
  bool _autoStart = false;
  int _autoStartSeconds = 30;
  Timer? _countdownTimer;
  Timer? _autoTimer;

  final RxInt _waitingViewers = 234.obs;
  final RxList<String> _hypeMessages = <String>[
    '?? Luna Star is about to go live!',
    '?? Get ready for an amazing stream!',
    '?? Stream starts in a few seconds!',
  ].obs;

  @override
  void initState() {
    super.initState();
    _pulseCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);
    _countCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.3)
        .animate(CurvedAnimation(parent: _countCtrl, curve: Curves.elasticOut));

    // Simulate viewers joining
    Timer.periodic(const Duration(seconds: 2), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      _waitingViewers.value += (5 + (DateTime.now().second % 10));
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _countCtrl.dispose();
    _countdownTimer?.cancel();
    _autoTimer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    HapticFeedback.heavyImpact();
    setState(() => _started = true);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown > 1) {
        setState(() => _countdown--);
        _countCtrl.forward(from: 0);
        HapticFeedback.lightImpact();
      } else {
        t.cancel();
        _goLive();
      }
    });
  }

  void _goLive() {
    Get.offNamed(AppRoutes.watchLive, arguments: {'isHost': true});
  }

  void _toggleAutoStart() {
    setState(() => _autoStart = !_autoStart);
    if (_autoStart) {
      _autoTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_autoStartSeconds > 0) {
          setState(() => _autoStartSeconds--);
        } else {
          t.cancel();
          _startCountdown();
        }
      });
    } else {
      _autoTimer?.cancel();
      setState(() => _autoStartSeconds = 30);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A0533), Color(0xFF0D0D1A)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Animated particles
          ...List.generate(
            20,
            (i) => Positioned(
              top: (i * 47.0) % MediaQuery.of(context).size.height,
              left: (i * 73.0) % MediaQuery.of(context).size.width,
              child: AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, __) => Opacity(
                  opacity: 0.1 + _pulseCtrl.value * 0.2,
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Main content
          SafeArea(
            child: Column(
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Colors.white12,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Obx(
                        () => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.people_rounded,
                                color: Colors.white70,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${_waitingViewers.value} waiting',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Countdown display
                if (_started) ...[
                  AnimatedBuilder(
                    animation: _scaleAnim,
                    builder: (_, __) => Transform.scale(
                      scale: _scaleAnim.value,
                      child: Text(
                        '$_countdown',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 120,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
                  const Text(
                    'Going Live...',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ] else ...[
                  // Pre-countdown UI
                  AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (_, child) => Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.liveGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(
                              alpha: 0.3 + _pulseCtrl.value * 0.3,
                            ),
                            blurRadius: 30 + _pulseCtrl.value * 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.videocam_rounded,
                        color: Colors.white,
                        size: 52,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Ready to Go Live?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your audience is waiting!',
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 24),
                  // Auto-start toggle
                  GestureDetector(
                    onTap: _toggleAutoStart,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _autoStart
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : Colors.white12,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _autoStart
                              ? AppColors.primary.withValues(alpha: 0.4)
                              : Colors.white24,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer_rounded,
                            color:
                                _autoStart ? AppColors.primary : Colors.white70,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _autoStart
                                ? 'Auto-start in ${_autoStartSeconds}s'
                                : 'Auto-start in 30s',
                            style: TextStyle(
                              color: _autoStart
                                  ? AppColors.primary
                                  : Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                // Hype messages
                Obx(
                  () => Column(
                    children: _hypeMessages
                        .take(2)
                        .map(
                          (msg) => Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              msg,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 20),
                // Start button
                if (!_started)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                    child: GestureDetector(
                      onTap: _startCountdown,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          gradient: AppColors.liveGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.5),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.videocam_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Start Live Now',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
