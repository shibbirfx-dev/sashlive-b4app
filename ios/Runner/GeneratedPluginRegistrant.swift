import Flutter
import FirebaseCore
import FirebaseMessaging
import firebase_auth
import FirebaseCrashlytics
import FirebasePerformance
import FirebaseAnalytics
import FirebaseRemoteConfig
import FirebaseDynamicLinks
import GoogleSignIn
import FacebookAuth
import SignInWithApple
import flutter_facebook_auth
import flutter_local_notifications
import awesome_notifications
import shared_preferences
import path_provider
import url_launcher
import image_picker
import video_player
import firebase_storage
import cloud_firestore
import connectivity_plus
import package_info_plus
import device_info_plus
import geolocator
import flutter_image_compress
import flutter_localizations
import intl
import crypto
import dio
import permission_handler
import hive_flutter
import flutter_secure_storage
import qr_flutter
import app_links
import sentry_flutter
import mixpanel_flutter
import google_maps_flutter
import flutter_emoji
import file_picker
import open_file
import webview_flutter
import google_mobile_ads
import flutter_stripe
import revenue_cat_flutter
import pay
import flutter_contacts
import haptic_feedback
import flutter_dotenv
import logger
import flutter_webrtc
import ffmpeg_kit_flutter_min
import video_compress
import agora_rtc_engine
import cached_network_image
import shimmer
import flutter_animate
import confetti
import percent_indicator
import smooth_page_indicator
import fl_chart
import extended_image

func registerPlugins(with registry: FlutterPluginRegistry) {
  FirebaeCorePlugin.register(with: registry.registrar(forPlugin: "FirebaseCorePlugin"))
  FirebaseAuthPlugin.register(with: registry.registrar(forPlugin: "FirebaseAuthPlugin"))
  FirebaseCrashlyticsPlugin.register(with: registry.registrar(forPlugin: "FirebaseCrashlyticsPlugin"))
  FirebasePerformancePlugin.register(with: registry.registrar(forPlugin: "FirebasePerformancePlugin"))
  FirebaseAnalyticsPlugin.register(with: registry.registrar(forPlugin: "FirebaseAnalyticsPlugin"))
  FirebaseRemoteConfigPlugin.register(with: registry.registrar(forPlugin: "FirebaseRemoteConfigPlugin"))
  FirebaseDynamicLinksPlugin.register(with: registry.registrar(forPlugin: "FirebaseDynamicLinksPlugin"))
  GoogleSignInPlugin.register(with: registry.registrar(forPlugin: "GoogleSignInPlugin"))
  FacebookAuthPlugin.register(with: registry.registrar(forPlugin: "FacebookAuthPlugin"))
  SignInWithApplePlugin.register(with: registry.registrar(forPlugin: "SignInWithApplePlugin"))
  FlutterFacebookAuthPlugin.register(with: registry.registrar(forPlugin: "FlutterFacebookAuthPlugin"))
  FlutterLocalNotificationsPlugin.register(with: registry.registrar(forPlugin: "FlutterLocalNotificationsPlugin"))
  AwesomeNotificationsPlugin.register(with: registry.registrar(forPlugin: "AwesomeNotificationsPlugin"))
  SharedPreferencesPlugin.register(with: registry.registrar(forPlugin: "SharedPreferencesPlugin"))
  PathProviderPlugin.register(with: registry.registrar(forPlugin: "PathProviderPlugin"))
  URLLauncherPlugin.register(with: registry.registrar(forPlugin: "URLLauncherPlugin"))
  ImagePickerPlugin.register(with: registry.registrar(forPlugin: "ImagePickerPlugin"))
  VideoPlayerPlugin.register(with: registry.registrar(forPlugin: "VideoPlayerPlugin"))
  FirebaseStoragePlugin.register(with: registry.registrar(forPlugin: "FirebaseStoragePlugin"))
  CloudFirestorePlugin.register(with: registry.registrar(forPlugin: "CloudFirestorePlugin"))
  ConnectivityPlusPlugin.register(with: registry.registrar(forPlugin: "ConnectivityPlusPlugin"))
  PackageInfoPlusPlugin.register(with: registry.registrar(forPlugin: "PackageInfoPlusPlugin"))
  DeviceInfoPlusPlugin.register(with: registry.registrar(forPlugin: "DeviceInfoPlusPlugin"))
  GeolocatorPlugin.register(with: registry.registrar(forPlugin: "GeolocatorPlugin"))
  FlutterImageCompressPlugin.register(with: registry.registrar(forPlugin: "FlutterImageCompressPlugin"))
  FlutterLocalizationsPlugin.register(with: registry.registrar(forPlugin: "FlutterLocalizationsPlugin"))
  IntlPlugin.register(with: registry.registrar(forPlugin: "IntlPlugin"))
  CryptoPlugin.register(with: registry.registrar(forPlugin: "CryptoPlugin"))
  DioPlugin.register(with: registry.registrar(forPlugin: "DioPlugin"))
  PermissionHandlerPlugin.register(with: registry.registrar(forPlugin: "PermissionHandlerPlugin"))
  HiveFlutterPlugin.register(with: registry.registrar(forPlugin: "HiveFlutterPlugin"))
  FlutterSecureStoragePlugin.register(with: registry.registrar(forPlugin: "FlutterSecureStoragePlugin"))
  QrFlutterPlugin.register(with: registry.registrar(forPlugin: "QrFlutterPlugin"))
  AppLinksPlugin.register(with: registry.registrar(forPlugin: "AppLinksPlugin"))
  SentryFlutterPlugin.register(with: registry.registrar(forPlugin: "SentryFlutterPlugin"))
  MixpanelFlutterPlugin.register(with: registry.registrar(forPlugin: "MixpanelFlutterPlugin"))
  GoogleMapsFlutterPlugin.register(with: registry.registrar(forPlugin: "GoogleMapsFlutterPlugin"))
  FlutterEmojiPlugin.register(with: registry.registrar(forPlugin: "FlutterEmojiPlugin"))
  FilePickerPlugin.register(with: registry.registrar(forPlugin: "FilePickerPlugin"))
  OpenFilePlugin.register(with: registry.registrar(forPlugin: "OpenFilePlugin"))
  WebviewFlutterPlugin.register(with: registry.registrar(forPlugin: "WebviewFlutterPlugin"))
  GoogleMobileAdsPlugin.register(with: registry.registrar(forPlugin: "GoogleMobileAdsPlugin"))
  FlutterStripePlugin.register(with: registry.registrar(forPlugin: "FlutterStripePlugin"))
  RevenueCatFlutterPlugin.register(with: registry.registrar(forPlugin: "RevenueCatFlutterPlugin"))
  PayPlugin.register(with: registry.registrar(forPlugin: "PayPlugin"))
  FlutterContactsPlugin.register(with: registry.registrar(forPlugin: "FlutterContactsPlugin"))
  HapticFeedbackPlugin.register(with: registry.registrar(forPlugin: "HapticFeedbackPlugin"))
  FlutterDotenvPlugin.register(with: registry.registrar(forPlugin: "FlutterDotenvPlugin"))
  LoggerPlugin.register(with: registry.registrar(forPlugin: "LoggerPlugin"))
  FlutterWebrtcPlugin.register(with: registry.registrar(forPlugin: "FlutterWebrtcPlugin"))
  FfmpegKitFlutterMinPlugin.register(with: registry.registrar(forPlugin: "FfmpegKitFlutterMinPlugin"))
  VideoCompressPlugin.register(with: registry.registrar(forPlugin: "VideoCompressPlugin"))
  AgoraRtcEnginePlugin.register(with: registry.registrar(forPlugin: "AgoraRtcEnginePlugin"))
  CachedNetworkImagePlugin.register(with: registry.registrar(forPlugin: "CachedNetworkImagePlugin"))
  ShimmerPlugin.register(with: registry.registrar(forPlugin: "ShimmerPlugin"))
  FlutterAnimatePlugin.register(with: registry.registrar(forPlugin: "FlutterAnimatePlugin"))
  ConfettiPlugin.register(with: registry.registrar(forPlugin: "ConfettiPlugin"))
  PercentIndicatorPlugin.register(with: registry.registrar(forPlugin: "PercentIndicatorPlugin"))
  SmoothPageIndicatorPlugin.register(with: registry.registrar(forPlugin: "SmoothPageIndicatorPlugin"))
  FlChartPlugin.register(with: registry.registrar(forPlugin: "FlChartPlugin"))
  ExtendedImagePlugin.register(with: registry.registrar(forPlugin: "ExtendedImagePlugin"))
}
