import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/services/app_service.dart';

/// SettingsController — persists all user preferences via AppService
/// (which wraps SharedPreferences).
class SettingsController extends GetxController {
  final RxBool notificationsEnabled = true.obs;
  final RxBool pushLikes = true.obs;
  final RxBool pushComments = true.obs;
  final RxBool pushFollowers = true.obs;
  final RxBool pushGifts = true.obs;
  final RxBool pushLiveStart = true.obs;
  final RxBool pushMessages = true.obs;
  final RxString selectedLanguage = 'en'.obs;
  final RxBool darkMode = true.obs;
  final RxBool showOnlineStatus = true.obs;
  final RxBool allowMessages = true.obs;
  final RxBool allowGifts = true.obs;
  final RxBool locationVisible = true.obs;
  final RxBool dataCollection = true.obs;

  AppService get _appService => Get.find<AppService>();

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  void loadSettings() {
    final svc = _appService;
    notificationsEnabled.value = svc.getBool('notif_enabled') ?? true;
    pushLikes.value = svc.getBool('push_likes') ?? true;
    pushComments.value = svc.getBool('push_comments') ?? true;
    pushFollowers.value = svc.getBool('push_followers') ?? true;
    pushGifts.value = svc.getBool('push_gifts') ?? true;
    pushLiveStart.value = svc.getBool('push_live_start') ?? true;
    pushMessages.value = svc.getBool('push_messages') ?? true;
    selectedLanguage.value = svc.getString('language') ?? 'en';
    darkMode.value = svc.getBool('dark_mode') ?? true;
    showOnlineStatus.value = svc.getBool('show_online') ?? true;
    allowMessages.value = svc.getBool('allow_messages') ?? true;
    allowGifts.value = svc.getBool('allow_gifts') ?? true;
    locationVisible.value = svc.getBool('location_visible') ?? true;
    dataCollection.value = svc.getBool('data_collection') ?? true;
  }

  Future<void> toggleNotifications(bool value) async {
    notificationsEnabled.value = value;
    await _appService.setBool('notif_enabled', value);
  }

  Future<void> togglePushLikes(bool value) async {
    pushLikes.value = value;
    await _appService.setBool('push_likes', value);
  }

  Future<void> togglePushComments(bool value) async {
    pushComments.value = value;
    await _appService.setBool('push_comments', value);
  }

  Future<void> togglePushFollowers(bool value) async {
    pushFollowers.value = value;
    await _appService.setBool('push_followers', value);
  }

  Future<void> togglePushGifts(bool value) async {
    pushGifts.value = value;
    await _appService.setBool('push_gifts', value);
  }

  Future<void> togglePushLiveStart(bool value) async {
    pushLiveStart.value = value;
    await _appService.setBool('push_live_start', value);
  }

  Future<void> togglePushMessages(bool value) async {
    pushMessages.value = value;
    await _appService.setBool('push_messages', value);
  }

  Future<void> setLanguage(String lang) async {
    selectedLanguage.value = lang;
    await _appService.setString('language', lang);
    // Propagate to AppService locale
    final parts = lang.split('_');
    await _appService.setLocale(
      Locale(parts[0], parts.length > 1 ? parts[1] : null),
    );
  }

  Future<void> toggleDarkMode(bool value) async {
    darkMode.value = value;
    await _appService.setBool('dark_mode', value);
    await _appService.setTheme(value ? 'dark' : 'light');
  }

  Future<void> toggleShowOnlineStatus(bool value) async {
    showOnlineStatus.value = value;
    await _appService.setBool('show_online', value);
  }

  Future<void> toggleAllowMessages(bool value) async {
    allowMessages.value = value;
    await _appService.setBool('allow_messages', value);
  }

  Future<void> toggleAllowGifts(bool value) async {
    allowGifts.value = value;
    await _appService.setBool('allow_gifts', value);
  }

  Future<void> toggleLocationVisible(bool value) async {
    locationVisible.value = value;
    await _appService.setBool('location_visible', value);
  }

  Future<void> toggleDataCollection(bool value) async {
    dataCollection.value = value;
    await _appService.setBool('data_collection', value);
  }
}

