# SashLive - Live Streaming, Reels, Games and Social Platform

> **Version 3.0.0** - Flutter - Dart SDK >= 3.5.0 - Android and iOS

SashLive is a production-ready live streaming and social platform built with Flutter. It combines real-time video broadcasting, short-form content (Reels, VLOGs, Moments), social networking, virtual gifting, 18 mini-games, and a multi-gateway monetization stack, all in a single app.

---

## Table of Contents

- [Features](#features)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Data Models](#data-models)
- [Core Services](#core-services)
- [Cloud Functions](#cloud-functions)
- [Routing](#routing)
- [Localization](#localization)
- [Environment Variables](#environment-variables)
- [Getting Started](#getting-started)
- [Running the App](#running-the-app)
- [Build and Deploy](#build-and-deploy)
- [Testing](#testing)
- [Platform Configuration](#platform-configuration)
- [Dependencies](#dependencies)
- [Performance](#performance)
- [Security](#security)
- [Roadmap](#roadmap)
- [License](#license)

---

## Features

### Live Streaming

| Feature | Status |
|---|---|
| Agora RTC low-latency engine | Done |
| WebRTC fallback for restricted regions | Done |
| RTMP professional ingest | Done |
| Screen sharing | Done |
| Network quality monitoring | Done |
| PK Battle (1v1 live battles with timer and scoring) | Done |
| Audio rooms | Done |
| Video rooms | Done |
| Party rooms (multi-guest) | Done |
| Co-hosting (guest invitation) | Done |
| Live shopping integration | Done |
| Paid and ticketed live streams | Done |
| Charity live streams | Done |
| Scheduled live streams | Done |
| Live replay and VOD | Done |
| Real-time beauty filters | Done |
| Live translation | Done |
| Recording and auto-clipping | Done |

### Monetization

| Feature | Status |
|---|---|
| 14 virtual gifts with Lottie and SVGA animations | Done |
| Coin wallet (in-app currency) | Done |
| RevenueCat unified IAP (iOS and Android) | Done |
| 10-tier VIP subscriptions | Done |
| Stripe card payments | Done |
| Google Pay and Apple Pay | Done |
| Withdrawal via USDT TRC20 (0% fee, ~15 min) | Done |
| Withdrawal via EPay (Bangladesh, 2% fee) | Done |
| Withdrawal via Bank Transfer (3-7 days, 3% fee) | Done |
| Withdrawal via PayPal, Payoneer, Binance BEP20 | Done |
| Commission system (30% platform / 20% agency / 50% host) | Done |
| Agency dashboard and commissions | Done |
| Creator fund | Done |
| P2P coin trading | Done |
| Gift analytics and revenue tracking | Done |
| Daily check-in rewards | Done |

### Social

| Feature | Status |
|---|---|
| Follow / unfollow with Firestore persistence | Done |
| Social feed (posts, likes, comments, reactions) | Done |
| Reels (short-form video with record, upload, music, filters, speed, duet) | Done |
| Moments / Stories (24-hour content with viewer, creator, highlights) | Done |
| VLOG creation (compression, editing, filters, music, transitions, upload) | Done |
| Square content discovery (5 tabs, hashtags, trending, top creators) | Done |
| Private messaging (reactions, GIFs, stickers, voice, gifts, coin transfer) | Done |
| User progression (20 XP levels across user, host, and star tracks) | Done |
| Achievement badges (17 achievements, 5 categories, 4 rarity tiers) | Done |
| Host level progression | Done |
| Nobility system (7 ranks: Baron to Emperor, leaderboard, tier view) | Done |
| Family / clan system (create, join, leave, leaderboard, war, tasks, chat) | Done |
| Talent showcase (8 categories, submission, approval workflow) | Done |
| Nearby users (location-based, radius filter, permission handling) | Done |
| Random match (video/voice via Agora RTC, match dialog, in-call UI) | Done |
| Invite and referral system (QR code, deep link, milestones, history, rewards) | Done |
| Post sharing via native share sheet | Done |
| Comment reactions (6 emoji reactions with long-press picker) | Done |

### Game Center

18 mini-games with real-time Firestore multiplayer:

Bingo, Blackjack, Domino, Fishing Era, Fruit Manor, Golden Flower, Jungle Hunt, Lucky Number, Lucky Riches, Lucky Wheel, Ludo, Ocean Hunt, Paw Match, Poker King, Teen Patti, Tongits, Treasure Adventure, Uno

Additional: Game leaderboards, daily spin wheel, lucky draw, lucky bag, lucky flip, tournament brackets

### Moderation

| Feature | Status |
|---|---|
| Sightengine AI content filtering (text and image) | Done |
| Admin and moderator role management | Done |
| Mute, kick, ban functionality | Done |
| Block list and mute list management | Done |
| User report system (8 reason categories + evidence upload) | Done |
| Manual review queue with filter tabs | Done |
| Age verification KYC (3-step identity + creator tab) | Done |
| Face and biometric verification (Face ID, fingerprint, PIN fallback) | Done |
| Admin dashboard with live stats | Done |
| Moderation queue (pending/resolved tabs, type filters, inline actions) | Done |
| User management (search, warn, suspend, ban, unban) | Done |
| Content review (flagged posts, lives, vlogs with remove/warn actions) | Done |
| Moderation audit log (full action history with metadata) | Done |

### Analytics and Monitoring

- Firebase Analytics: user journey tracking
- Firebase Crashlytics: crash reporting
- Firebase Performance: 7 custom traces
- Sentry: error tracking with full context
- Mixpanel: funnel and retention analytics

### Localization

21 languages with full RTL support. See the [Localization](#localization) section.

---
## Architecture

```
Pattern:    Feature-first with GetX (MVC)
State:      GetX reactive observables (Rx<T>)
DI:         GetX service locator + InitialBinding
Navigation: GetX named routes (200+ routes)
Backend:    Firebase (Auth, Firestore, Storage, Messaging)
Streaming:  Agora RTC Engine 6.x + WebRTC fallback
Payments:   Stripe + RevenueCat + Google/Apple Pay
Storage:    Hive (offline cache) + SharedPreferences + SQLite
```

**Initialization order** (`main.dart`):

1. Firebase (production only)
2. Notifications (FCM + local)
3. Deep links
4. SharedPreferences
5. Hive boxes (with corruption recovery)
6. System UI chrome
7. Stripe
8. Google Mobile Ads
9. Orientation lock (portrait)

**Mock mode** — run without any Firebase or third-party credentials:

```bash
flutter run                              # mock mode (default)
flutter run --dart-define=USE_MOCK=false # production mode
```

---

## Project Structure

```
sashlive/
├── lib/
│   ├── core/
│   │   ├── bindings/          # InitialBinding — registers all 22 services
│   │   ├── constants/         # AgoraConfig (channel helpers, token expiry)
│   │   ├── localization/      # AppTranslations — 21 languages
│   │   ├── mock/              # MockService + MockData (dev without Firebase)
│   │   ├── models/            # 9 Firestore data models
│   │   ├── routes/            # AppRoutes — 200+ named routes + GetPages
│   │   ├── services/          # 22 singleton services
│   │   ├── theme/             # AppTheme, AppColors, AppTextStyles
│   │   ├── utils/             # Responsive helpers
│   │   └── widgets/           # 20+ shared UI components
│   ├── features/              # 35 feature modules
│   │   ├── achievements/      # XP badges and achievement tracking
│   │   ├── agency/            # Agency dashboard and host management
│   │   ├── auth/              # Firebase Auth + Google/Facebook/Apple/Phone
│   │   ├── battlepass/        # Season pass and battle pass rewards
│   │   ├── chat/              # Real-time private messaging
│   │   ├── checkin/           # Daily check-in and streak rewards
│   │   ├── discover/          # Content and user discovery, nearby, AI recs
│   │   ├── earnings/          # Host earnings dashboard and creator fund
│   │   ├── events/            # Live events and event detail
│   │   ├── family/            # Family/clan creation and management
│   │   ├── feed/              # Social feed, post detail, post creation
│   │   ├── games/             # 18 mini-games + lobby + leaderboard
│   │   ├── invite/            # Referral codes and invite tracking
│   │   ├── level/             # User level, XP progression, star level
│   │   ├── live/              # Live streaming (22 screens)
│   │   ├── lucky_draw/        # Lucky draw and daily spin
│   │   ├── main/              # Root scaffold + bottom navigation
│   │   ├── missions/          # Daily and weekly missions
│   │   ├── moderation/        # Admin dashboard, report queue, audit log
│   │   ├── moments/           # 24-hour stories
│   │   ├── nobility/          # Nobility ranks and leaderboard
│   │   ├── notifications/     # Notification centre
│   │   ├── profile/           # User profile, edit, followers, backpack
│   │   ├── random_match/      # Random user matching
│   │   ├── ranking/           # Global leaderboards and tournaments
│   │   ├── reels/             # Short-form video feed and creation
│   │   ├── settings/          # App, privacy, push, theme, language settings
│   │   ├── shop/              # Gift shop, frames, entry animations, stickers
│   │   ├── square/            # Content square and discovery
│   │   ├── talents/           # Talent showcase
│   │   ├── tasks/             # Task system with rewards
│   │   ├── vip/               # VIP tiers, privileges, subscription management
│   │   ├── vlog/              # VLOG creation and playback
│   │   ├── voice_chat/        # Voice chat lobby and rooms
│   │   └── wallet/            # Wallet, buy coins, withdrawal, transactions
│   ├── firebase_options.dart  # Generated Firebase config
│   └── main.dart              # Entry point
├── functions/
│   └── index.js               # 10 Cloud Functions (Node.js 20)
├── assets/
│   ├── images/                # Onboarding x4, banners x4, placeholders, splash
│   ├── icons/                 # App icon + 14 gift icons
│   ├── fonts/                 # Poppins 400/500/600/700/800
│   ├── animations/            # Lottie JSON files
│   ├── svga/                  # SVGA vector animations
│   └── sounds/                # Sound effects
├── android/app/               # compileSdk 36, google-services.json
├── ios/Runner/                # Info.plist, permissions, background modes
├── firestore.rules            # Firestore security rules
├── firestore.indexes.json     # Composite indexes
├── firebase.json              # Firebase project config
├── .env                       # Local secrets (never commit real values)
└── pubspec.yaml               # v3.0.0, 100+ dependencies
```

---

## Data Models

| Model | Firestore Path | Key Fields |
|---|---|---|
| `UserModel` | `users/{uid}` | uid, username, displayName, avatar, coins, diamonds, level, exp, vipLevel, nobilityRank, familyId, isHost, isLive, followers, following |
| `GiftModel` | `gifts/{giftId}` | id, name, imageUrl, svgaUrl, coins, category (basic/premium/luxury/epic/legendary), isAnimated, isFullscreen |
| `PostModel` | `posts/{postId}` | id, userId, authorName, authorAvatar, caption, mediaUrls, type (image/video/reel/text), likes, comments, shares, tags, isPublic |
| `MessageModel` | `chats/{chatId}/messages/{msgId}` | id, senderId, type (text/image/voice/gift/sticker/video), status (sending/sent/delivered/seen), content, giftId, replyToId |
| `LiveModel` | `lives/{liveId}` | id, hostId, agoraChannel, type (public/private/audioRoom/videoRoom/pkBattle), status, viewerCount, coHosts, pkOpponentId, seats |
| `TaskModel` | `tasks/{taskId}` | id, title, type (daily/weekly), progress, target, reward, isCompleted |
| `VipModel` | `vip_tiers/{tierId}` | id, level (1–10), name, price, privileges, badgeUrl |
| `FamilyModel` | `families/{familyId}` | id, name, ownerId, members, weeklyRank, totalCoins |
| `ReportModel` | `reports/{reportId}` | id, reporterId, targetId, reason, status, reviewedBy |

---

## Core Services

| Service | Responsibility |
|---|---|
| `AppService` | App lifecycle, theme switching (7 themes), locale persistence, version info |
| `AuthController` | Firebase Auth, user session, sign-in with Google/Facebook/Apple/Phone |
| `ConnectivityService` | Network status monitoring, offline queue management |
| `AnalyticsService` | Firebase Analytics, Crashlytics, custom event tracking |
| `MonitoringService` | Sentry error tracking + Mixpanel performance tracing |
| `AgoraTokenService` | Agora RTC token generation and refresh (1-hour expiry) |
| `NotificationService` | FCM push notifications, local notifications, deep-link routing |
| `DeepLinkService` | `sashlive://` URI scheme + HTTPS link routing |
| `WebRTCService` | WebRTC fallback for regions where Agora is blocked |
| `VideoProcessingService` | FFmpeg compression, trimming, thumbnail generation |
| `RevenueCatService` | IAP subscriptions, entitlements, purchase restoration |
| `ProgressionService` | User XP, level-up events, badge unlocks |
| `CommissionService` | Commission calculations (30% platform / 20% agency / 50% host) |
| `BeautyFilterService` | Real-time camera beauty and colour filters for live streams |
| `GiftAnimationService` | Gift animation queue and playback (Lottie + SVGA) |
| `ContentFilterService` | Sightengine API — text and image moderation |
| `GameMultiplayerService` | Real-time game state sync via Firestore |
| `WithdrawalGatewayService` | Multi-gateway payout processing |
| `GdprService` | Data export, account deletion, consent management |
| `ModerationService` | Report management, ban/suspend/warn/unban, content removal, audit log |
| `SocialService` | Follow/unfollow/block/mute/share/hashtag follow/referral rewards |
| `NotificationController` | Reactive notification state, mark-read, badge count |

---

## Cloud Functions

10 Cloud Functions deployed on Node.js 20 (`functions/index.js`):

| Function | Trigger | Description |
|---|---|---|
| `processGiftTransaction` | HTTPS callable | Atomic gift send — debit sender coins, credit host diamonds, log commission split |
| `processWithdrawal` | HTTPS callable | Validate and queue withdrawal requests, debit diamonds |
| `deleteUserData` | HTTPS callable | GDPR: delete all user data across Firestore collections |
| `onUserDeleted` | Auth trigger | Clean up family memberships and live streams on account deletion |
| `generateAgoraToken` | HTTPS callable | Secure Agora RTC token generation (1-hour expiry) |
| `processCommission` | Firestore trigger | Distribute agency commission on each gift transaction |
| `updateWeeklyLeaderboards` | Scheduled (Sun 00:00 UTC) | Reset weekly gift and coin stats for all users and families |
| `sendPushNotification` | HTTPS callable | Send FCM push notification and store in Firestore |
| `moderateContent` | HTTPS callable | Sightengine AI check for nudity and violence (image + text) |
| `processTournamentResult` | HTTPS callable | Record match result, advance bracket, award prize pool |

---

## Routing

200+ named routes managed by GetX. Key categories:

| Category | Example Routes |
|---|---|
| Auth and Onboarding | `/splash` `/onboarding` `/login` `/register` `/phone-auth` `/forgot-password` `/profile-setup` |
| Live Streaming | `/live-list` `/go-live` `/watch-live` `/pk-battle` `/audio-room` `/video-room` `/party-room` `/voice-chat-lobby` `/random-match` `/scheduled-live` `/paid-live` `/charity-live` `/live-shopping` `/live-replay` |
| Social | `/feed` `/reels` `/square` `/vlog` `/moments` `/create-post` `/create-reel` `/create-vlog` `/post-detail` `/duet-reel` `/trending` `/hashtag-feed` `/location-feed` `/ai-recommendations` |
| Chat | `/chat-list` `/chat` |
| Profile | `/profile` `/edit-profile` `/followers` `/user-profile` `/discover` `/nearby` `/search` `/backpack` `/fans-club` `/profile-qr` `/profile-visitors` `/photo-album` |
| Games | `/games-lobby` + 18 game routes under `/game/*` + `/daily-spin` `/lucky-draw` `/lucky-bag` `/lucky-flip` `/tournament` `/tournament-bracket` |
| Monetization | `/wallet` `/buy-coins` `/coin-trading` `/withdrawal` `/transactions` `/shop` `/frames` `/entry-animations` `/recharge-center` `/earn-coins` `/coin-seller` `/p2p-trading` `/gift-catalog` `/gift-analytics` `/gift-history` `/gift-ranking` `/gift-streak` |
| Progression | `/ranking` `/vip` `/nobility` `/nobility-leaderboard` `/achievements` `/family` `/missions` `/tasks` `/battle-pass` `/daily-checkin` `/host-earnings` `/host-level` `/star-level` `/level-rewards` `/weekly-star` `/leaderboard-rewards` |
| Moderation | `/admin-dashboard` `/moderation-queue` `/user-management` `/content-review` `/moderation-log` `/report-user` `/verification` `/face-auth` `/blocked-users` `/content-filter` |
| Settings | `/settings` `/account-settings` `/privacy-settings` `/push-settings` `/notification-settings` `/language-settings` `/theme-settings` `/two-factor-auth` `/login-activity` `/connected-apps` `/data-privacy` `/help-support` `/feedback-center` `/about` |

---

## Localization

21 languages with reactive GetX locale switching and full RTL support:

| Code | Language | Code | Language |
|---|---|---|---|
| `en_US` | English | `ko_KR` | Korean |
| `bn_BN` | Bangla | `th_TH` | Thai |
| `ar_SA` | Arabic (RTL) | `vi_VN` | Vietnamese |
| `zh_CN` | Chinese Simplified | `id_ID` | Indonesian |
| `zh_TW` | Chinese Traditional | `ms_MY` | Malay |
| `es_ES` | Spanish | `tl_PH` | Filipino |
| `pt_BR` | Portuguese (Brazil) | `hi_IN` | Hindi |
| `fr_FR` | French | `tr_TR` | Turkish |
| `de_DE` | German | `ru_RU` | Russian |
| `ja_JP` | Japanese | `it_IT` | Italian |
| | | `nl_NL` | Dutch |

Locale is persisted via `SharedPreferences` and restored on next launch via `AppService.onInit()`.

---

## Environment Variables

Copy `.env` and fill in your credentials. **Never commit real secrets.**

```dotenv
# Agora Live Streaming
AGORA_APP_ID=your_agora_app_id
AGORA_APP_CERTIFICATE=your_agora_certificate
AGORA_TOKEN_SERVER_URL=https://your-token-server.com

# Firebase
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_STORAGE_BUCKET=your_project.firebasestorage.app
FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com
FIREBASE_MESSAGING_SENDER_ID=your_sender_id
FIREBASE_ANDROID_API_KEY=your_android_api_key
FIREBASE_ANDROID_APP_ID=1:xxx:android:xxx
FIREBASE_IOS_API_KEY=your_ios_api_key
FIREBASE_IOS_APP_ID=1:xxx:ios:xxx

# Stripe Payments
STRIPE_PUBLISHABLE_KEY=pk_live_...

# RevenueCat In-App Purchases
REVENUECAT_IOS_KEY=appl_...
REVENUECAT_ANDROID_KEY=goog_...

# Error Tracking and Analytics (optional)
SENTRY_DSN=https://...@sentry.io/...
MIXPANEL_TOKEN=your_mixpanel_token

# Maps
GOOGLE_MAPS_API_KEY=your_maps_api_key
```

In CI/CD, inject secrets via `--dart-define` flags:

```bash
flutter build appbundle --release \
  --dart-define=USE_MOCK=false \
  --dart-define=STRIPE_PK=pk_live_... \
  --dart-define=AGORA_APP_ID=... \
  --dart-define=SENTRY_DSN=...
```

---

## Getting Started

### Prerequisites

- Flutter SDK >= 3.3.0
- Dart SDK >= 3.5.0
- Android Studio or Xcode for platform builds
- Firebase project with Authentication, Firestore, Storage, Messaging, Analytics, Crashlytics, Remote Config, Performance, and App Check enabled
- Agora account — App ID and Certificate
- (Optional) RevenueCat, Stripe, Sightengine, Sentry, Mixpanel, Google Maps API keys

### Installation

```bash
# 1. Clone
git clone https://github.com/yourusername/sashlive.git
cd sashlive

# 2. Install dependencies
flutter pub get

# 3. Add Firebase config files
#    Android: android/app/google-services.json
#    iOS:     ios/Runner/GoogleService-Info.plist
#    Dart:    lib/firebase_options.dart (generated by FlutterFire CLI)

# 4. Copy and fill in environment variables
cp .env .env.local

# 5. Generate launcher icons and splash screen
flutter pub run flutter_launcher_icons
flutter pub run flutter_native_splash:create
```

---

## Running the App

```bash
# Development — mock mode (no Firebase required)
flutter run

# Development — real Firebase
flutter run --dart-define=USE_MOCK=false

# Production — all services
flutter run --dart-define=USE_MOCK=false \
  --dart-define=AGORA_APP_ID=your_id \
  --dart-define=STRIPE_PK=pk_live_... \
  --dart-define=REVENUECAT_IOS_KEY=appl_... \
  --dart-define=REVENUECAT_ANDROID_KEY=goog_... \
  --dart-define=SENTRY_DSN=https://...@sentry.io/... \
  --dart-define=MIXPANEL_TOKEN=your_token
```

---

## Build and Deploy

### Android

```bash
# APK (direct install / testing)
flutter build apk --release --dart-define=USE_MOCK=false

# App Bundle (Play Store)
flutter build appbundle --release --dart-define=USE_MOCK=false
```

Configure release signing via environment variables in your CI/CD pipeline or `gradle.properties`:

```
KEY_STORE_PATH=/path/to/keystore.jks
KEY_STORE_PASSWORD=...
KEY_ALIAS=...
KEY_PASSWORD=...
```

### iOS

```bash
flutter build ios --release --dart-define=USE_MOCK=false
# Then archive and upload via Xcode or Fastlane
```

---

## Testing

```bash
# All unit tests
flutter test test/unit/

# All widget tests
flutter test test/widget/

# Integration tests
flutter test integration_test/

# Single test file
flutter test test/unit/wallet_test.dart
```

Test tooling: `flutter_test` (built-in) + `mocktail` for mocking.

---

## Platform Configuration

### Android

| Setting | Value |
|---|---|
| Package name | `com.sashtech.sashlive` |
| Compile SDK | 36 |
| Target SDK | 36 |
| Min SDK | 21 |
| Java / Kotlin target | 17 |
| MultiDex | enabled |

Required permissions: INTERNET, CAMERA, RECORD_AUDIO, READ_MEDIA_IMAGES, READ_MEDIA_VIDEO, READ_MEDIA_AUDIO, ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION, VIBRATE, WAKE_LOCK, FOREGROUND_SERVICE, FOREGROUND_SERVICE_MICROPHONE, FOREGROUND_SERVICE_CAMERA, USE_BIOMETRIC, USE_FINGERPRINT, FLASHLIGHT, MODIFY_AUDIO_SETTINGS, POST_NOTIFICATIONS

### iOS

| Setting | Value |
|---|---|
| Bundle ID | `com.sashtech.sashlive` |
| Orientation | Portrait only (iPhone), All (iPad) |
| Background modes | `voip`, `fetch`, `remote-notification`, `audio` |

Privacy usage descriptions required: Camera, Microphone, Photo Library, Photo Library Add, Location When In Use, Contacts, Face ID, Bluetooth

---

## Dependencies

### Key Runtime Packages

| Category | Package | Version |
|---|---|---|
| State / DI | `get` | ^4.6.6 |
| Local storage | `get_storage`, `hive_flutter`, `shared_preferences`, `sqflite`, `flutter_secure_storage` | various |
| Firebase | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `firebase_messaging`, `firebase_analytics`, `firebase_crashlytics`, `firebase_remote_config`, `firebase_performance`, `firebase_app_check` | ^4–^16 |
| Live streaming | `agora_rtc_engine`, `agora_uikit`, `flutter_webrtc` | ^6.5.3 / ^1.3.10 / ^1.4.1 |
| Video processing | `ffmpeg_kit_flutter_new`, `video_compress` | ^4.1.0 / ^3.1.3 |
| Media | `image_picker`, `video_player`, `camera`, `photo_view`, `image_cropper`, `chewie`, `audioplayers`, `just_audio`, `record` | various |
| Payments | `flutter_stripe`, `purchases_flutter`, `pay` | ^12.6.0 / ^10.0.1 / ^3.3.0 |
| Auth | `google_sign_in`, `flutter_facebook_auth`, `sign_in_with_apple`, `local_auth` | various |
| UI | `cached_network_image`, `shimmer`, `lottie`, `flutter_animate`, `rive`, `glassmorphism`, `fl_chart`, `carousel_slider`, `animated_bottom_navigation_bar` | various |
| Analytics | `sentry_flutter`, `mixpanel_flutter` | ^8.14.2 / ^2.3.1 |
| Networking | `dio`, `connectivity_plus` | ^5.8.0 / ^7.1.1 |
| Maps | `google_maps_flutter`, `geolocator` | ^2.10.0 / ^14.0.2 |
| Ads | `google_mobile_ads` | ^8.0.0 |
| i18n | `flutter_localizations`, `intl` | sdk / ^0.20.2 |
| Utilities | `permission_handler`, `url_launcher`, `share_plus`, `qr_flutter`, `app_links`, `flutter_dotenv`, `uuid`, `crypto`, `logger`, `rxdart` | various |

### Dev Dependencies

| Package | Purpose |
|---|---|
| `flutter_lints` ^3.0.2 | Lint rules |
| `build_runner` ^2.4.13 | Code generation |
| `json_serializable` ^6.8.0 | JSON serialization |
| `hive_generator` ^2.0.1 | Hive type adapters |
| `flutter_launcher_icons` ^0.14.3 | App icon generation |
| `flutter_native_splash` ^2.4.7 | Splash screen generation |
| `mocktail` ^1.0.4 | Test mocking |

---

## Performance

### Firebase Performance Traces

| Trace | Measures |
|---|---|
| `live_stream_start` | Time to start broadcasting |
| `live_stream_join` | Time to join a live stream |
| `live_stream_end` | Stream teardown time |
| `wallet_purchase_coins` | Coin purchase flow |
| `wallet_withdrawal` | Withdrawal request flow |
| `wallet_send_gift` | Gift sending latency |
| `chat_send_text` | Message delivery time |

### Other Optimizations

- Image cache: max 100 images in memory, 50 MB limit
- Shimmer loading placeholders on all list views
- Lazy loading of feature controllers (fenix: true for WalletController)
- Full pagination on all list views
- Text scale clamped to 0.85–1.3 to prevent layout overflow on accessibility settings
- All StreamSubscription instances cancelled in onClose()
- Hive boxes opened with corruption recovery (delete and recreate on error)

---

## Security

- SHA-256 PIN hashing for wallet operations
- `flutter_secure_storage` for sensitive credentials
- API keys injected at compile time via `--dart-define` (never in source)
- Sightengine AI content moderation on all user-generated content
- Firebase App Check to prevent API abuse
- ProGuard / R8 minification for Android release builds
- Release signing via environment variables (no keystore in source)
- Firestore Security Rules: deny by default, sensitive fields (coins, diamonds, role, isBanned) writable only by Cloud Functions or admins
- GDPR compliance via `GdprService`: data export, account deletion, consent management

---

## Roadmap

| Item | Status |
|---|---|
| Live Streaming Engine | Done |
| Monetization Stack | Done |
| Social Layer | Done |
| Game Center (18 games) | Done |
| Admin and Moderation | Done |
| Analytics and Monitoring | Done |
| Localization (21 languages) | Done |
| Firestore Security Rules | Done |
| Firestore Indexes | Done |
| Cloud Functions (10 functions) | Done |
| GDPR / Privacy compliance | Done |
| Tournament bracket logic | Done |
| Full pagination on all list views | Done |
| 60 FPS verification on mid-tier devices | Requires device testing |

---

## License

This project is proprietary software. All rights reserved © SashTech.

## Support

Email: contact@sashlive.com
