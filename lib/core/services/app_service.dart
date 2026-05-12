import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sashlive/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppService extends GetxService {
  // Private nullable fields — initialized asynchronously in _init().
  // Always access via the safe wrapper methods (getString, setBool, etc.)
  // rather than touching _prefs directly, to avoid LateInitializationError
  // if a caller accesses this service before _init() has completed.
  SharedPreferences? _prefs;
  PackageInfo? _packageInfo;

  final RxBool isFirstLaunch = true.obs;
  final RxString appVersion = ''.obs;
  final RxBool isDarkMode = true.obs;
  final Rx<Locale> currentLocale = const Locale('en', 'US').obs;
  final RxString currentTheme = 'dark'.obs;

  /// Get the ThemeMode based on currentTheme value
  ThemeMode get themeMode {
    switch (currentTheme.value) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      case 'dark':
      case 'amoled':
      case 'midnight':
      case 'forest':
      case 'purple':
      default:
        return ThemeMode.dark;
    }
  }

  /// Get system brightness for resolving system theme
  Brightness getSystemBrightness() {
    return PlatformDispatcher.instance.platformBrightness;
  }

  @override
  void onInit() {
    super.onInit();
    // Don't await here - onInit must be synchronous
    // The initialization will complete before any UI that depends on it is built
    _init();
  }

  Future<void> _init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _packageInfo = await PackageInfo.fromPlatform();
      appVersion.value = _packageInfo!.version;
      final installKey = 'first_launch_${_packageInfo!.buildNumber}';
      isFirstLaunch.value = _prefs!.getBool(installKey) ?? true;
      if (isFirstLaunch.value) {
        await _prefs!.setBool(installKey, false);
      }

      // Load saved locale
      final localeCode = _prefs!.getString('locale');
      if (localeCode != null) {
        final parts = localeCode.split('_');
        currentLocale.value =
            Locale(parts[0], parts.length > 1 ? parts[1] : null);
        // Push the saved locale to GetX so the app rebuilds with the right language
        Get.updateLocale(currentLocale.value);
      }

      // Load saved theme
      final savedTheme = _prefs!.getString('theme') ?? 'dark';
      currentTheme.value = savedTheme;
      Get.changeTheme(AppTheme.forId(savedTheme));

      // Clean up expired moments on app resume (fire-and-forget, non-blocking)
      _cleanupExpiredMoments();
    } catch (e) {
      debugPrint('[AppService] Initialization error: $e');
      // Set safe defaults if initialization fails
      appVersion.value = '0.0.0';
      isFirstLaunch.value = false;
    }
  }

  /// Save locale preference
  Future<void> setLocale(Locale locale) async {
    currentLocale.value = locale;
    await _prefs?.setString(
        'locale', '${locale.languageCode}_${locale.countryCode ?? ''}',);
    Get.updateLocale(locale);
  }

  /// Apply and persist the selected theme
  Future<void> setTheme(String themeId) async {
    currentTheme.value = themeId;
    await _prefs?.setString('theme', themeId);
    // System theme is resolved dynamically via MediaQuery in main.dart
    if (themeId != 'system') {
      Get.changeTheme(AppTheme.forId(themeId));
    }
  }

  /// Clean up moments older than 24 hours (24h TTL)
  Future<void> _cleanupExpiredMoments() async {
    final lastCleanup = _prefs?.getInt('last_moment_cleanup') ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Only cleanup if more than 1 hour has passed since last cleanup
    if (now - lastCleanup < 3600000) return;

    // Clean up expired moment entries from Hive cache box
    try {
      if (Hive.isBoxOpen('cache')) {
        final cacheBox = Hive.box('cache');
        final expiredKeys = <dynamic>[];
        final cutoff = now - const Duration(hours: 24).inMilliseconds;
        for (final key in cacheBox.keys) {
          if (key.toString().startsWith('moment_')) {
            final entry = cacheBox.get(key);
            if (entry is Map) {
              final timestamp = entry['timestamp'] as int? ?? 0;
              if (timestamp < cutoff) {
                expiredKeys.add(key);
              }
            }
          }
        }
        for (final key in expiredKeys) {
          await cacheBox.delete(key);
        }
        if (expiredKeys.isNotEmpty) {
          debugPrint(
              '[AppService] Cleaned up ${expiredKeys.length} expired moments',);
        }
      }
    } catch (e) {
      debugPrint('[AppService] Moment cleanup error: $e');
    }
    await _prefs?.setInt('last_moment_cleanup', now);
  }

  /// Check if this is the first launch
  bool get isFirstTime => isFirstLaunch.value;

  Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  String? getString(String key) => _prefs?.getString(key);

  Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  bool? getBool(String key) => _prefs?.getBool(key);

  Future<void> setInt(String key, int value) async {
    await _prefs?.setInt(key, value);
  }

  int? getInt(String key) => _prefs?.getInt(key);

  Future<void> clear() async {
    await _prefs?.clear();
  }
}
