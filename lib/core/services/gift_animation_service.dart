import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/gift_model.dart';

/// Gift Animation Service
/// 
/// Manages gift animations during live streams
/// Supports multiple animation types
class GiftAnimationService extends GetxService {
  // Animation queue
  final RxList<GiftAnimation> animationQueue = <GiftAnimation>[].obs;
  final RxBool isAnimating = false.obs;
  
  Timer? _animationTimer;

  @override
  void onInit() {
    super.onInit();
    _startAnimationLoop();
  }

  @override
  void onClose() {
    _animationTimer?.cancel();
    super.onClose();
  }

  /// Add gift animation to queue
  void addGiftAnimation({
    required GiftModel gift,
    required String senderName,
    String? senderAvatar,
    GiftAnimationType type = GiftAnimationType.standard,
  }) {
    final animation = GiftAnimation(
      gift: gift,
      senderName: senderName,
      senderAvatar: senderAvatar,
      type: type,
      timestamp: DateTime.now(),
    );

    animationQueue.add(animation);
  }

  /// Start animation loop
  void _startAnimationLoop() {
    _animationTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (animationQueue.isNotEmpty && !isAnimating.value) {
        _playNextAnimation();
      }
    });
  }

  /// Play next animation in queue
  Future<void> _playNextAnimation() async {
    if (animationQueue.isEmpty) return;

    isAnimating.value = true;
    final animation = animationQueue.removeAt(0);

    // Show animation based on type
    switch (animation.type) {
      case GiftAnimationType.standard:
        await _showStandardAnimation(animation);
        break;
      case GiftAnimationType.combo:
        await _showComboAnimation(animation);
        break;
      case GiftAnimationType.fullscreen:
        await _showFullscreenAnimation(animation);
        break;
      case GiftAnimationType.svga:
        await _showSVGAAnimation(animation);
        break;
    }

    isAnimating.value = false;
  }

  /// Show standard gift animation
  Future<void> _showStandardAnimation(GiftAnimation animation) async {
    Get.showSnackbar(
      GetSnackBar(
        messageText: Row(
          children: [
            // Sender avatar
            if (animation.senderAvatar != null)
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(animation.senderAvatar!),
              ),
            const SizedBox(width: 12),
            
            // Gift info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    animation.senderName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'sent ${animation.gift.name}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            
            // Gift icon
            Text(
              animation.gift.icon,
              style: const TextStyle(fontSize: 40),
            ),
          ],
        ),
        backgroundColor: Colors.black87,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        animationDuration: const Duration(milliseconds: 300),
      ),
    );

    await Future.delayed(const Duration(seconds: 2));
  }

  /// Show combo animation (multiple gifts)
  Future<void> _showComboAnimation(GiftAnimation animation) async {
    // Show combo counter with animation
    Get.dialog(
      Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 500),
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.withValues(alpha: 0.9),
                      Colors.pink.withValues(alpha: 0.9),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withValues(alpha: 0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      animation.gift.icon,
                      style: const TextStyle(fontSize: 80),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      animation.senderName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'COMBO x${animation.comboCount}',
                      style: const TextStyle(
                        color: Colors.yellowAccent,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      barrierDismissible: false,
      barrierColor: Colors.transparent,
    );

    await Future.delayed(const Duration(seconds: 2));
    Get.back();
  }

  /// Show fullscreen animation (expensive gifts)
  Future<void> _showFullscreenAnimation(GiftAnimation animation) async {
    Get.dialog(
      Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            // Animated background
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(seconds: 1),
              builder: (context, value, child) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        Colors.purple.withValues(alpha: 0.3 * value),
                        Colors.transparent,
                      ],
                    ),
                  ),
                );
              },
            ),
            
            // Gift animation
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.elasticOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Gift icon with glow effect
                        Container(
                          padding: const EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Colors.yellow.withValues(alpha: 0.5),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child: Text(
                            animation.gift.icon,
                            style: const TextStyle(fontSize: 120),
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Sender info
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Column(
                            children: [
                              Text(
                                animation.senderName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'sent ${animation.gift.name}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${animation.gift.coins} coins',
                                style: const TextStyle(
                                  color: Colors.yellowAccent,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
      barrierColor: Colors.black26,
    );

    await Future.delayed(const Duration(seconds: 3));
    Get.back();
  }

  /// Show SVGA animation (for custom animations)
  Future<void> _showSVGAAnimation(GiftAnimation animation) async {
    // Placeholder for SVGA animation
    // In production, use svgaplayer_flutter package
    await _showStandardAnimation(animation);
  }

  /// Clear animation queue
  void clearQueue() {
    animationQueue.clear();
  }

  /// Get queue length
  int get queueLength => animationQueue.length;
}

/// Gift animation model
class GiftAnimation {
  final GiftModel gift;
  final String senderName;
  final String? senderAvatar;
  final GiftAnimationType type;
  final DateTime timestamp;
  final int comboCount;

  GiftAnimation({
    required this.gift,
    required this.senderName,
    this.senderAvatar,
    required this.type,
    required this.timestamp,
    this.comboCount = 1,
  });
}

/// Gift animation types
enum GiftAnimationType {
  standard,    // Simple notification
  combo,       // Combo counter
  fullscreen,  // Full screen animation
  svga,        // Custom SVGA animation
}
