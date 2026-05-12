import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:sashlive/core/bindings/initial_binding.dart';
import 'package:sashlive/core/localization/app_translations.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/services/app_service.dart';
import 'package:sashlive/core/services/deep_link_service.dart';
import 'package:sashlive/core/services/notification_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/theme/app_theme.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'parse_config.dart' as app_config;
import 'core/services/monitoring_service.dart';

// --- Entry Point --------------------------------------------------------------
void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // -- Mock / Parse toggle -----------------------------------------------
    MockService.enabled =
        const bool.fromEnvironment('USE_MOCK', defaultValue: false);

    // 1. Parse (only when not in mock mode)
    if (!MockService.enabled) {
      await _initParseSafe();
    }

    // 2. Firebase Auth/App (optional in mock mode)
    if (!MockService.enabled) {
      await _initFirebaseSafe();
    }

    // 3. Notifications
    final notificationService = NotificationService();
    await notificationService.initialize();
    Get.put(notificationService, permanent: true);

    // 4. Deep Links
    final deepLinkService = DeepLinkService();
    await deepLinkService.initialize();
    Get.put(deepLinkService, permanent: true);

    // 5. SharedPreferences
    await SharedPreferences.getInstance();

    // 6. Hive (structured local storage for offline cache)
    await Hive.initFlutter();
    await _openHiveBoxes();

    // 7. Pre-register AppService so _resolveLocale() and theme resolution
    //    work correctly before InitialBinding.dependencies() runs.
    final appService = AppService();
    Get.put(appService, permanent: true);

    // 8. System UI chrome
    _configureSystemUI();

    // 9. Initialize Stripe (skip in mock mode — no key is available)
    if (!MockService.enabled) {
      const stripeKey = String.fromEnvironment('STRIPE_PK', defaultValue: '');
      if (stripeKey.isEmpty) {
        if (kReleaseMode) {
          throw StateError(
            'STRIPE_PK must be set via --dart-define=STRIPE_PK=... '
            'in production builds.',
          );
        } else {
          debugPrint(
            '[Stripe] WARNING: STRIPE_PK is not set. '
            'Stripe payments will be unavailable.',
          );
        }
      } else {
        Stripe.publishableKey = stripeKey;
        await Stripe.instance.applySettings();
      }
    }

    // 10. Lock orientation to portrait
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // 11. Sentry (non-mock, DSN set)
    const sentryDsn = String.fromEnvironment('SENTRY_DSN', defaultValue: '');
    final sentryEnabled = !MockService.enabled && sentryDsn.isNotEmpty;
    if (sentryEnabled) {
      await SentryFlutter.init(
        (options) {
          options.dsn = sentryDsn;
          options.tracesSampleRate = kDebugMode ? 1.0 : 0.2;
          options.environment = kDebugMode ? 'development' : 'production';
          options.attachScreenshot = true;
        },
      );
    }

    runApp(SashLiveApp(sentryEnabled: sentryEnabled));
  }, (error, stack) {
    debugPrint('[UNCAUGHT ERROR] $error\n$stack');

    // Report to monitoring service (best-effort — may not be registered yet)
    try {
      Get.find<MonitoringService>()
          .reportError(error, stack, fatal: true, hint: 'uncaught_error');
    } catch (_) {}

    // Show fatal error overlay only after the navigator is ready.
    // Using addPostFrameCallback guards against errors thrown before
    // the widget tree is fully mounted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isDialogOpen == true) return; // avoid stacking dialogs
      Get.dialog(
        Material(
          color: Colors.transparent,
          child: Center(
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.red,
                    size: 56,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Something went wrong',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'An unexpected error occurred. Our team has been notified.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  GradientButton(
                    text: 'Restart App',
                    onPressed: () => Get.offAllNamed(AppRoutes.splash),
                  ),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );
    });
  });
}

// --- Parse Initialisation --------------------------------------------------
Future<void> _initParseSafe() async {
  try {
    // Validate Parse configuration before initializing
    // In debug mode, we warn but continue; in release mode, this will throw
    try {
      app_config.ParseConfig.validate();
    } catch (e) {
      if (kReleaseMode) {
        rethrow;
      } else {
        debugPrint('[Parse] WARNING: $e');
        debugPrint('[Parse] Running with placeholder credentials - Parse operations will fail.');
      }
    }

    await Parse().initialize(
      app_config.ParseConfig.applicationId,
      app_config.ParseConfig.serverUrl,
      clientKey: app_config.ParseConfig.clientKey,
      autoSendSessionId: true,
      liveQueryUrl: app_config.ParseConfig.liveQueryUrl,
      debug: kDebugMode,
    );

    debugPrint('[Parse] Initialized successfully');
  } catch (e, s) {
    debugPrint('[Parse] Init error: $e\n$s');
    // Non-fatal in debug - app continues in degraded mode when Parse is unavailable
  }
}

// --- Firebase Initialisation -----------------------------------------------
Future<void> _initFirebaseSafe() async {
  try {
    await Firebase.initializeApp();
    debugPrint('[Firebase] Initialized successfully');
  } catch (e, s) {
    debugPrint('[Firebase] Init error: $e\n$s');
    // Non-fatal - app continues using Parse-only auth when Firebase is unavailable
  }
}

// --- Hive Boxes ---------------------------------------------------------------
Future<void> _openHiveBoxes() async {
  const boxes = [
    'settings',
    'cache',
    'drafts',
    'recent_searches',
    'offline_queue',
  ];
  for (final name in boxes) {
    try {
      await Hive.openBox<dynamic>(name);
    } catch (e) {
      debugPrint('[Hive] Corrupted box "$name", deleting and recreating: $e');
      try {
        await Hive.deleteBoxFromDisk(name);
        await Hive.openBox<dynamic>(name);
      } catch (e2) {
        debugPrint('[Hive] Failed to recover box "$name": $e2');
      }
    }
  }
}

// --- System UI Chrome ---------------------------------------------------------
void _configureSystemUI() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      // Transparent status bar so content bleeds under it
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark, // iOS
      // Navigation bar matches app dark background
      systemNavigationBarColor: Color(0xFF111111),
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );
}

// --- Root Widget --------------------------------------------------------------
class SashLiveApp extends StatelessWidget {
  /// Whether Sentry was successfully initialised. When true, the
  /// [SentryNavigatorObserver] is added to the navigator observers list.
  final bool sentryEnabled;

  const SashLiveApp({super.key, this.sentryEnabled = false});

  @override
  Widget build(BuildContext context) {
    // Reactively resolve theme so user theme-preference changes (dark / light /
    // amoled / etc.) are applied immediately without a hot-restart.
    final appService = _safeAppService();

    return OverlaySupport.global(
      toastTheme: ToastThemeData(
        background: const Color(0xFF1E1E1E),
        textColor: Colors.white,
        alignment: Alignment.bottomCenter,
      ),
      child: appService != null
          ? Obx(() => _buildMaterialApp(appService))
          : _buildMaterialApp(null),
    );
  }

  Widget _buildMaterialApp(AppService? appService) {
    final themeId = appService?.currentTheme.value ?? 'dark';
    final locale = appService?.currentLocale.value ?? const Locale('en', 'US');

    // Resolve ThemeMode: 'system' defers to the OS; all others are explicit.
    final themeMode = appService?.themeMode ?? ThemeMode.dark;

    return GetMaterialApp(
      // -- App Identity ------------------------------------------------------
      title: 'SashLive',
      debugShowCheckedModeBanner: false,

      // -- Theme -------------------------------------------------------------
      // Provide all three slots so Material can switch correctly.
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.forId(themeId),
      themeMode: themeMode,

      // -- Dependency Injection ----------------------------------------------
      initialBinding: InitialBinding(),

      // -- Navigation --------------------------------------------------------
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.pages,
      navigatorObservers: [
        if (sentryEnabled) SentryNavigatorObserver(),
      ],
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 220),

      // -- Localisation ------------------------------------------------------
      locale: locale,
      fallbackLocale: const Locale('en', 'US'),
      supportedLocales: AppLocales.supported,
      translations: AppTranslations(),

      // -- Scroll Behaviour --------------------------------------------------
      scrollBehavior: _SashScrollBehavior(),

      // -- Global Builder ----------------------------------------------------
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        // Clamp system font-scale to prevent layout overflow on accessibility
        // settings while still respecting user preferences within a safe range.
        final clampedScale = mq.textScaler.scale(1.0).clamp(0.85, 1.3);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(clampedScale),
          ),
          child: child!,
        );
      },

      // -- 404 Fallback ------------------------------------------------------
      unknownRoute: GetPage(
        name: '/not-found',
        page: () => const _NotFoundScreen(),
      ),

      // -- GetX Log Level ----------------------------------------------------
      logWriterCallback: (text, {isError = false}) {
        if (isError) {
          debugPrint('[GetX ERROR] $text');
          return;
        }
        // Verbose GetX logs are only emitted in debug builds.
        assert(() {
          debugPrint('[GetX] $text');
          return true;
        }());
      },
    );
  }

  /// Safely retrieves [AppService] from GetX. Returns null if not yet
  /// registered (e.g. during very early startup).
  AppService? _safeAppService() {
    try {
      return Get.find<AppService>();
    } catch (_) {
      return null;
    }
  }
}

// --- Custom Scroll Behaviour (enables mouse drag on web/desktop) --------------
class _SashScrollBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // Remove the default blue glow on Android
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

// --- Supported Locales --------------------------------------------------------
class AppLocales {
  static const List<Locale> supported = [
    Locale('en', 'US'), // English
    Locale('bn', 'BD'), // Bangla
    Locale('ar', 'SA'), // Arabic
    Locale('zh', 'CN'), // Chinese Simplified
    Locale('zh', 'TW'), // Chinese Traditional
    Locale('es', 'ES'), // Spanish
    Locale('pt', 'BR'), // Portuguese (Brazil)
    Locale('fr', 'FR'), // French
    Locale('de', 'DE'), // German
    Locale('ja', 'JP'), // Japanese
    Locale('ko', 'KR'), // Korean
    Locale('th', 'TH'), // Thai
    Locale('vi', 'VN'), // Vietnamese
    Locale('id', 'ID'), // Indonesian
    Locale('ms', 'MY'), // Malay
    Locale('tl', 'PH'), // Filipino
    Locale('hi', 'IN'), // Hindi
    Locale('tr', 'TR'), // Turkish
    Locale('ru', 'RU'), // Russian
    Locale('it', 'IT'), // Italian
    Locale('nl', 'NL'), // Dutch
  ];
}

// --- 404 Screen ---------------------------------------------------------------
class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated 404 icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.search_off_rounded,
                  color: Colors.white,
                  size: 56,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                '404',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 72,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Page not found',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "The screen you're looking for doesn't exist.",
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
              // Go Home button
              GradientButton(
                text: 'Go Home',
                width: 180,
                onPressed: () => Get.offAllNamed(AppRoutes.main),
              ),
              const SizedBox(height: 16),
              // Back button
              TextButton(
                onPressed: () {
                  if (Get.previousRoute.isNotEmpty) {
                    Get.back();
                  } else {
                    Get.offAllNamed(AppRoutes.main);
                  }
                },
                child: const Text(
                  'Go Back',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
