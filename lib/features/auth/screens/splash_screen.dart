import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/services/app_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500),);
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0, 0.6, curve: Curves.easeIn),),
    );
    _scaleAnim = Tween<double>(begin: 0.5, end: 1).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0, 0.6, curve: Curves.elasticOut),),
    );
    _controller.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    // Wait for animations + minimum splash time
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    try {
      final appService = Get.find<AppService>();

      // Wait for AppService._init() to complete.
      // Poll with 50ms intervals, max 5 seconds.
      // _init() sets appVersion once PackageInfo is loaded — use that as
      // the completion signal. isFirstLaunch is only reliable after that.
      int waited = 0;
      while (appService.appVersion.value.isEmpty && waited < 5000) {
        await Future.delayed(const Duration(milliseconds: 50));
        waited += 50;
      }

      if (!mounted) return;

      // First launch → show onboarding
      if (appService.isFirstLaunch.value) {
        Get.offAllNamed(AppRoutes.onboarding);
        return;
      }

      // Wait for auth to be determined
      final auth = Get.find<AuthController>();
      int authWaited = 0;
      while (!auth.isInitialAuthChecked.value && authWaited < 5000) {
        await Future.delayed(const Duration(milliseconds: 100));
        authWaited += 100;
      }

      if (!mounted) return;

      // Mock mode → check if user is already "logged in"
      if (MockService.enabled) {
        final mock = Get.find<MockService>();
        if (mock.currentUser.value != null) {
          Get.offAllNamed(AppRoutes.main);
        } else {
          Get.offAllNamed(AppRoutes.login);
        }
        return;
      }

      // Production mode → decide based on current state
      // If we are still on splash, it means AuthController didn't navigate yet
      if (Get.currentRoute == AppRoutes.splash) {
        if (auth.currentUser.value != null) {
          Get.offAllNamed(AppRoutes.main);
        } else {
          Get.offAllNamed(AppRoutes.login);
        }
      }
    } catch (e) {
      // Fallback: always go to login if anything fails
      debugPrint('[SplashScreen] Navigation error: $e');
      if (mounted) Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D0D0D), Color(0xFF1A0A1A), Color(0xFF0D0D0D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnim,
                child: ScaleTransition(
                  scale: _scaleAnim,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.5),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.live_tv_rounded,
                          color: AppColors.white,
                          size: 60,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // App name
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppColors.primaryGradient.createShader(bounds),
                        child: const Text(
                          'SashLive',
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Go Live. Connect. Earn.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 60),
                      // Loading indicator
                      const SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppColors.primary),
                          strokeWidth: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

