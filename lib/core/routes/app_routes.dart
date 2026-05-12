import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
// Achievements
import 'package:sashlive/features/achievements/bindings/achievements_binding.dart';
import 'package:sashlive/features/achievements/screens/achievements_screen.dart';
// Moderation
import 'package:sashlive/features/moderation/bindings/moderation_binding.dart';
import 'package:sashlive/features/moderation/screens/admin_dashboard_screen.dart';
import 'package:sashlive/features/moderation/screens/moderation_queue_screen.dart';
import 'package:sashlive/features/moderation/screens/user_management_screen.dart';
import 'package:sashlive/features/moderation/screens/content_review_screen.dart';
import 'package:sashlive/features/moderation/screens/moderation_log_screen.dart';
import 'package:sashlive/features/agency/bindings/agency_binding.dart';
import 'package:sashlive/features/agency/screens/agency_apply_screen.dart';
import 'package:sashlive/features/agency/screens/agency_commission_screen.dart';
import 'package:sashlive/features/agency/screens/agency_dashboard_screen.dart';
import 'package:sashlive/features/agency/screens/agency_hosts_screen.dart';
// Agency
import 'package:sashlive/features/agency/screens/agency_screen.dart';
// Bindings
import 'package:sashlive/features/auth/bindings/auth_binding.dart';
import 'package:sashlive/features/auth/screens/forgot_password_screen.dart';
import 'package:sashlive/features/auth/screens/login_screen.dart';
import 'package:sashlive/features/auth/screens/onboarding_screen.dart';
import 'package:sashlive/features/auth/screens/phone_auth_screen.dart';
import 'package:sashlive/features/auth/screens/profile_setup_screen.dart';
import 'package:sashlive/features/auth/screens/register_screen.dart';
// Auth
import 'package:sashlive/features/auth/screens/splash_screen.dart';
// Battle Pass
import 'package:sashlive/features/battlepass/bindings/battlepass_binding.dart';
import 'package:sashlive/features/battlepass/screens/battle_pass_screen.dart';
import 'package:sashlive/features/chat/bindings/chat_binding.dart';
// Chat
import 'package:sashlive/features/chat/screens/chat_list_screen.dart';
import 'package:sashlive/features/chat/screens/chat_screen.dart';
import 'package:sashlive/features/checkin/bindings/checkin_binding.dart';
// Check-in
import 'package:sashlive/features/checkin/screens/daily_checkin_screen.dart';
import 'package:sashlive/features/discover/bindings/discover_binding.dart';
import 'package:sashlive/features/discover/screens/ai_recommendations_screen.dart';
// Discover
import 'package:sashlive/features/discover/screens/discover_screen.dart';
import 'package:sashlive/features/discover/screens/hashtag_feed_screen.dart';
// Discover extras
import 'package:sashlive/features/discover/screens/location_feed_screen.dart';
import 'package:sashlive/features/discover/screens/nearby_screen.dart';
import 'package:sashlive/features/discover/screens/search_screen.dart';
// Trending
import 'package:sashlive/features/discover/screens/trending_screen.dart';
import 'package:sashlive/features/earnings/bindings/earnings_binding.dart';
// Creator Fund
import 'package:sashlive/features/earnings/screens/creator_fund_screen.dart';
import 'package:sashlive/features/earnings/screens/creator_program_screen.dart';
import 'package:sashlive/features/earnings/screens/earning_history_screen.dart';
import 'package:sashlive/features/earnings/screens/host_analytics_screen.dart';
// Earnings
import 'package:sashlive/features/earnings/screens/host_earnings_screen.dart';
import 'package:sashlive/features/events/bindings/events_binding.dart';
import 'package:sashlive/features/events/screens/create_event_screen.dart';
import 'package:sashlive/features/events/screens/event_detail_screen.dart';
import 'package:sashlive/features/events/screens/event_leaderboard_screen.dart';
// Events
import 'package:sashlive/features/events/screens/events_screen.dart';
import 'package:sashlive/features/family/bindings/family_binding.dart';
import 'package:sashlive/features/family/screens/family_chat_screen.dart';
import 'package:sashlive/features/family/screens/family_leaderboard_screen.dart';
// Family
import 'package:sashlive/features/family/screens/family_screen.dart';
import 'package:sashlive/features/family/screens/family_tasks_screen.dart';
import 'package:sashlive/features/family/screens/family_war_screen.dart';
import 'package:sashlive/features/feed/bindings/feed_binding.dart';
import 'package:sashlive/features/feed/screens/create_post_screen.dart';
// Feed / Reels
import 'package:sashlive/features/feed/screens/feed_screen.dart';
import 'package:sashlive/features/feed/screens/post_detail_screen.dart';
import 'package:sashlive/features/games/bindings/games_binding.dart';
import 'package:sashlive/features/games/screens/bingo_game.dart';
import 'package:sashlive/features/games/screens/blackjack_game.dart';
import 'package:sashlive/features/games/screens/daily_spin_screen.dart';
import 'package:sashlive/features/games/screens/domino_game.dart';
import 'package:sashlive/features/games/screens/fishing_era_game.dart';
import 'package:sashlive/features/games/screens/fruit_manor_game.dart';
import 'package:sashlive/features/games/screens/game_leaderboard_screen.dart';
// Games
import 'package:sashlive/features/games/screens/games_lobby_screen.dart';
import 'package:sashlive/features/games/screens/golden_flower_game.dart';
import 'package:sashlive/features/games/screens/jungle_hunt_game.dart';
import 'package:sashlive/features/games/screens/lucky_bag_screen.dart';
// Lucky Flip / Events
import 'package:sashlive/features/games/screens/lucky_flip_screen.dart';
import 'package:sashlive/features/games/screens/lucky_number_game.dart';
import 'package:sashlive/features/games/screens/lucky_riches_game.dart';
import 'package:sashlive/features/games/screens/lucky_wheel_game.dart';
import 'package:sashlive/features/games/screens/ludo_game.dart';
import 'package:sashlive/features/games/screens/ocean_hunt_game.dart';
import 'package:sashlive/features/games/screens/paw_match_game.dart';
import 'package:sashlive/features/games/screens/poker_king_game.dart';
import 'package:sashlive/features/games/screens/teen_patti_game.dart';
import 'package:sashlive/features/games/screens/tongits_game.dart';
import 'package:sashlive/features/games/screens/treasure_adventure_game.dart';
import 'package:sashlive/features/games/screens/uno_game.dart';
import 'package:sashlive/features/invite/bindings/invite_binding.dart';
import 'package:sashlive/features/invite/screens/earnings_screen.dart';
// Invite
import 'package:sashlive/features/invite/screens/invite_screen.dart';
import 'package:sashlive/features/invite/screens/referral_dashboard_screen.dart';
// Level
import 'package:sashlive/features/level/bindings/level_binding.dart';
import 'package:sashlive/features/level/screens/host_level_screen.dart';
// Star Level
import 'package:sashlive/features/level/screens/star_level_screen.dart';
import 'package:sashlive/features/live/bindings/live_binding.dart';
import 'package:sashlive/features/live/screens/audio_room_screen.dart';
import 'package:sashlive/features/live/screens/charity_live_screen.dart';
import 'package:sashlive/features/live/screens/go_live_screen.dart';
// Live Co-Host
import 'package:sashlive/features/live/screens/live_co_host_screen.dart';
import 'package:sashlive/features/live/screens/live_countdown_screen.dart';
// Live
import 'package:sashlive/features/live/screens/live_list_screen.dart';
import 'package:sashlive/features/live/screens/live_quality_screen.dart';
import 'package:sashlive/features/live/screens/live_recap_screen.dart';
// Live Replay / VOD
import 'package:sashlive/features/live/screens/live_replay_screen.dart';
// Live Shopping
import 'package:sashlive/features/live/screens/live_shopping_screen.dart';
// Live Summary
import 'package:sashlive/features/live/screens/live_summary_screen.dart';
import 'package:sashlive/features/live/screens/live_translation_screen.dart';
import 'package:sashlive/features/live/screens/multi_guest_screen.dart';
import 'package:sashlive/features/live/screens/paid_live_screen.dart';
// Party Room
import 'package:sashlive/features/live/screens/party_room_screen.dart';
import 'package:sashlive/features/live/screens/pk_battle_screen.dart';
// Scheduled Live
import 'package:sashlive/features/live/screens/scheduled_live_screen.dart';
import 'package:sashlive/features/live/screens/video_room_screen.dart';
import 'package:sashlive/features/live/screens/viewer_list_screen.dart';
import 'package:sashlive/features/live/screens/watch_live_screen.dart';
import 'package:sashlive/features/lucky_draw/bindings/lucky_draw_binding.dart';
import 'package:sashlive/features/lucky_draw/screens/lucky_draw_screen.dart';
import 'package:sashlive/features/main/bindings/main_binding.dart';
import 'package:sashlive/features/main/screens/all_features_screen.dart';
// Main
import 'package:sashlive/features/main/screens/main_screen.dart';
import 'package:sashlive/features/missions/bindings/missions_binding.dart';
// Missions
import 'package:sashlive/features/missions/screens/missions_screen.dart';
import 'package:sashlive/features/moments/bindings/moments_binding.dart';
import 'package:sashlive/features/moments/screens/create_moment_screen.dart';
// Moments
import 'package:sashlive/features/moments/screens/moments_screen.dart';
import 'package:sashlive/features/moments/screens/story_highlights_screen.dart';
import 'package:sashlive/features/moments/screens/view_moment_screen.dart';
import 'package:sashlive/features/nobility/bindings/nobility_binding.dart';
import 'package:sashlive/features/nobility/screens/nobility_leaderboard_screen.dart';
// Nobility
import 'package:sashlive/features/nobility/screens/nobility_screen.dart';
import 'package:sashlive/features/notifications/bindings/notifications_binding.dart';
// Notifications
import 'package:sashlive/features/notifications/screens/notifications_screen.dart';
import 'package:sashlive/features/profile/bindings/profile_binding.dart';
import 'package:sashlive/features/profile/screens/backpack_screen.dart';
import 'package:sashlive/features/profile/screens/edit_profile_screen.dart';
import 'package:sashlive/features/profile/screens/face_auth_screen.dart';
// Fans Club
import 'package:sashlive/features/profile/screens/fans_club_screen.dart';
import 'package:sashlive/features/profile/screens/followers_screen.dart';
import 'package:sashlive/features/profile/screens/guardian_screen.dart';
import 'package:sashlive/features/profile/screens/host_application_screen.dart';
import 'package:sashlive/features/profile/screens/level_rewards_screen.dart';
import 'package:sashlive/features/profile/screens/photo_album_screen.dart';
// Profile extras
import 'package:sashlive/features/profile/screens/profile_qr_code_screen.dart';
// Profile
import 'package:sashlive/features/profile/screens/profile_screen.dart';
import 'package:sashlive/features/profile/screens/profile_visitors_screen.dart';
import 'package:sashlive/features/profile/screens/report_screen.dart';
import 'package:sashlive/features/profile/screens/user_profile_screen.dart';
import 'package:sashlive/features/profile/screens/verification_screen.dart';
import 'package:sashlive/features/random_match/bindings/random_match_binding.dart';
// Random Match
import 'package:sashlive/features/random_match/screens/random_match_screen.dart';
import 'package:sashlive/features/ranking/bindings/ranking_binding.dart';
import 'package:sashlive/features/ranking/screens/leaderboard_rewards_screen.dart';
// Ranking
import 'package:sashlive/features/ranking/screens/ranking_screen.dart';
// Extended features
import 'package:sashlive/features/ranking/screens/tournament_screen.dart';
import 'package:sashlive/features/ranking/screens/tournament_bracket_screen.dart';
import 'package:sashlive/features/ranking/controllers/tournament_controller.dart';
// Leaderboard extras
import 'package:sashlive/features/ranking/screens/weekly_star_screen.dart';
import 'package:sashlive/features/reels/bindings/reels_binding.dart';
import 'package:sashlive/features/reels/screens/create_reel_screen.dart';
import 'package:sashlive/features/reels/screens/duet_reel_screen.dart';
import 'package:sashlive/features/reels/screens/reels_screen.dart';
import 'package:sashlive/features/settings/bindings/settings_binding.dart';
import 'package:sashlive/features/settings/screens/about_screen.dart';
// Settings extras
import 'package:sashlive/features/settings/screens/account_settings_screen.dart';
import 'package:sashlive/features/settings/screens/blocked_users_screen.dart';
import 'package:sashlive/features/settings/screens/connected_apps_screen.dart';
import 'package:sashlive/features/settings/screens/content_filter_screen.dart';
import 'package:sashlive/features/settings/screens/content_guidelines_screen.dart';
import 'package:sashlive/features/settings/screens/data_privacy_screen.dart';
import 'package:sashlive/features/settings/screens/feedback_center_screen.dart';
import 'package:sashlive/features/settings/screens/help_support_screen.dart';
import 'package:sashlive/features/settings/screens/language_settings_screen.dart';
import 'package:sashlive/features/settings/screens/login_activity_screen.dart';
import 'package:sashlive/features/settings/screens/notification_settings_screen.dart';
import 'package:sashlive/features/settings/screens/privacy_settings_screen.dart';
import 'package:sashlive/features/settings/screens/push_settings_screen.dart';
// Settings
import 'package:sashlive/features/settings/screens/settings_screen.dart';
import 'package:sashlive/features/settings/screens/theme_settings_screen.dart';
import 'package:sashlive/features/settings/screens/two_factor_auth_screen.dart';
import 'package:sashlive/features/shop/bindings/shop_binding.dart';
import 'package:sashlive/features/shop/screens/badges_screen.dart';
// Shop extras
import 'package:sashlive/features/shop/screens/chat_bubbles_screen.dart';
import 'package:sashlive/features/shop/screens/entry_animations_screen.dart';
import 'package:sashlive/features/shop/screens/frames_screen.dart';
import 'package:sashlive/features/shop/screens/room_themes_screen.dart';
// Shop
import 'package:sashlive/features/shop/screens/shop_screen.dart';
import 'package:sashlive/features/shop/screens/stickers_store_screen.dart';
import 'package:sashlive/features/square/bindings/square_binding.dart';
// Square
import 'package:sashlive/features/square/screens/square_screen.dart';
import 'package:sashlive/features/talents/bindings/talents_binding.dart';
import 'package:sashlive/features/talents/screens/showcase_talent_screen.dart';
// Talents
import 'package:sashlive/features/talents/screens/talents_screen.dart';
import 'package:sashlive/features/tasks/bindings/tasks_binding.dart';
// Tasks
import 'package:sashlive/features/tasks/screens/tasks_screen.dart';
import 'package:sashlive/features/vip/screens/subscription_management_screen.dart';
// Subscription Tiers
import 'package:sashlive/features/vip/screens/subscription_screen.dart';
import 'package:sashlive/features/vip/screens/vip_comparison_screen.dart';
// VIP
import 'package:sashlive/features/vip/bindings/vip_binding.dart';
import 'package:sashlive/features/vip/screens/vip_screen.dart';
import 'package:sashlive/features/vlog/bindings/vlog_binding.dart';
// Additional screens
import 'package:sashlive/features/vlog/screens/create_vlog_screen.dart';
// VLOG
import 'package:sashlive/features/vlog/screens/vlog_screen.dart';
import 'package:sashlive/features/voice_chat/bindings/voice_chat_binding.dart';
import 'package:sashlive/features/voice_chat/screens/create_voice_room_screen.dart';
// Voice Chat
import 'package:sashlive/features/voice_chat/screens/voice_chat_lobby_screen.dart';
import 'package:sashlive/features/voice_chat/screens/voice_chat_room_screen.dart';
import 'package:sashlive/features/wallet/bindings/wallet_binding.dart';
import 'package:sashlive/features/wallet/screens/bank_accounts_screen.dart';
import 'package:sashlive/features/wallet/screens/buy_coins_screen.dart';
import 'package:sashlive/features/wallet/screens/coin_exchange_screen.dart';
import 'package:sashlive/features/wallet/screens/coin_history_screen.dart';
import 'package:sashlive/features/wallet/screens/coin_seller_screen.dart';
import 'package:sashlive/features/wallet/screens/coin_trading_screen.dart';
import 'package:sashlive/features/wallet/screens/daily_rewards_screen.dart';
import 'package:sashlive/features/wallet/screens/diamond_history_screen.dart';
import 'package:sashlive/features/wallet/screens/earn_coins_screen.dart';
import 'package:sashlive/features/wallet/screens/gift_analytics_screen.dart';
import 'package:sashlive/features/wallet/screens/gift_catalog_screen.dart';
import 'package:sashlive/features/wallet/screens/gift_history_screen.dart';
import 'package:sashlive/features/wallet/screens/gift_ranking_screen.dart';
import 'package:sashlive/features/wallet/screens/gift_streak_screen.dart';
import 'package:sashlive/features/wallet/screens/p2p_trading_screen.dart';
// Recharge Center
import 'package:sashlive/features/wallet/screens/recharge_center_screen.dart';
// Recharge
import 'package:sashlive/features/wallet/screens/recharge_screen.dart';
import 'package:sashlive/features/wallet/screens/tax_info_screen.dart';
import 'package:sashlive/features/wallet/screens/transactions_screen.dart';
// Wallet & Coins
import 'package:sashlive/features/wallet/screens/wallet_screen.dart';
import 'package:sashlive/features/wallet/screens/wallet_security_screen.dart';
// Wallet extras
import 'package:sashlive/features/wallet/screens/wallet_topup_packages_screen.dart';
import 'package:sashlive/features/wallet/screens/withdrawal_history_screen.dart';
import 'package:sashlive/features/wallet/screens/withdrawal_screen.dart';

// ── Placeholder screen for routes under development ──────────────────────────

class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String phoneAuth = '/phone-auth';
  static const String forgotPassword = '/forgot-password';
  static const String profileSetup = '/profile-setup';
  static const String main = '/main';
  static const String allFeatures = '/all-features';
  static const String liveList = '/live-list';
  static const String goLive = '/go-live';
  static const String watchLive = '/watch-live';
  static const String pkBattle = '/pk-battle';
  static const String audioRoom = '/audio-room';
  static const String videoRoom = '/video-room';
  static const String feed = '/feed';
  static const String reels = '/reels';
  static const String createPost = '/create-post';
  static const String createReel = '/create-reel';
  static const String postDetail = '/post-detail';
  static const String chatList = '/chat-list';
  static const String chat = '/chat';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String followers = '/followers';
  static const String userProfile = '/user-profile';
  static const String discover = '/discover';
  static const String nearby = '/nearby';
  static const String search = '/search';
  static const String gamesLobby = '/games-lobby';
  static const String jungleHunt = '/game/jungle-hunt';
  static const String luckyWheel = '/game/lucky-wheel';
  static const String goldenFlower = '/game/golden-flower';
  static const String fishingEra = '/game/fishing-era';
  static const String oceanHunt = '/game/ocean-hunt';
  static const String fruitManor = '/game/fruit-manor';
  static const String luckyNumber = '/game/lucky-number';
  static const String pokerKing = '/game/poker-king';
  static const String tongits = '/game/tongits';
  static const String treasureAdventure = '/game/treasure-adventure';
  static const String luckyRiches = '/game/lucky-riches';
  static const String blackjack = '/game/blackjack';
  static const String bingo = '/game/bingo';
  static const String ludo = '/game/ludo';
  static const String uno = '/game/uno';
  static const String domino = '/game/domino';
  static const String pawMatch = '/game/paw-match';
  static const String teenPatti = '/game/teen-patti';
  static const String events = '/events';
  static const String eventDetail = '/event-detail';
  static const String createEvent = '/create-event';
  static const String agency = '/agency';
  static const String agencyDashboard = '/agency-dashboard';
  static const String agencyHosts = '/agency-hosts';
  static const String wallet = '/wallet';
  static const String buyCoins = '/buy-coins';
  static const String coinTrading = '/coin-trading';
  static const String withdrawal = '/withdrawal';
  static const String transactions = '/transactions';
  static const String shop = '/shop';
  static const String frames = '/frames';
  static const String entryAnimations = '/entry-animations';
  static const String ranking = '/ranking';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String privacySettings = '/privacy-settings';
  static const String pushSettings = '/push-settings';
  static const String invite = '/invite';
  static const String earnings = '/earnings';
  static const String moments = '/moments';
  static const String viewMoment = '/moments/view';
  static const String fansClub = '/fans-club';
  static const String dailyCheckin = '/daily-checkin';
  static const String partyRoom = '/party-room';
  static const String nobility = '/nobility';
  static const String nobilityLeaderboard = '/nobility-leaderboard';
  static const String rechargeCenter = '/recharge-center';
  static const String earnCoins = '/earn-coins';
  static const String dailyRewards = '/daily-rewards';
  static const String coinSeller = '/coin-seller';
  static const String hostEarnings = '/host-earnings';
  static const String missions = '/missions';
  static const String vlog = '/vlog';
  static const String talents = '/talents';
  static const String square = '/square';
  static const String voiceChatLobby = '/voice-chat-lobby';
  static const String randomMatch = '/random-match';
  static const String createVlog = '/create-vlog';
  static const String showcaseTalent = '/showcase-talent';
  static const String createVoiceRoom = '/create-voice-room';
  static const String voiceChatRoom = '/voice-chat-room';
  static const String viewerList = '/viewer-list';
  static const String giftHistory = '/gift-history';
  static const String levelRewards = '/level-rewards';
  static const String familyLeaderboard = '/family-leaderboard';
  static const String family = '/family';
  static const String vip = '/vip';
  static const String hostLevel = '/host-level';
  static const String tasks = '/tasks';
  static const String recharge = '/recharge';
  static const String guardian = '/guardian';
  static const String luckyDraw = '/lucky-draw';
  static const String dailySpin = '/daily-spin';
  static const String gameLeaderboard = '/game-leaderboard';
  static const String liveSummary = '/live-summary';
  static const String backpack = '/backpack';
  static const String faceAuth = '/face-auth';
  static const String giftAnalytics = '/gift-analytics';
  static const String liveCoHost = '/live-co-host';
  static const String luckyFlip = '/lucky-flip';
  static const String chatBubbles = '/chat-bubbles';
  static const String badges = '/badges';
  static const String roomThemes = '/room-themes';
  static const String stickersStore = '/stickers-store';
  static const String weeklyStar = '/weekly-star';
  static const String accountSettings = '/account-settings';
  static const String blockedUsers = '/blocked-users';
  static const String achievements = '/achievements';
  static const String starLevel = '/star-level';
  static const String scheduledLive = '/scheduled-live';
  static const String liveReplay = '/live-replay';
  static const String battlePass = '/battle-pass';
  static const String trending = '/trending';
  static const String creatorFund = '/creator-fund';
  static const String subscription = '/subscription';
  static const String liveShopping = '/live-shopping';
  static const String tournament = '/tournament';
  static const String tournamentBracket = '/tournament-bracket';
  static const String storyHighlights = '/story-highlights';
  static const String paidLive = '/paid-live';
  static const String hostAnalytics = '/host-analytics';
  static const String charityLive = '/charity-live';
  static const String duetReel = '/duet-reel';
  static const String liveTranslation = '/live-translation';
  static const String photoAlbum = '/photo-album';
  static const String p2pTrading = '/p2p-trading';
  static const String aiRecommendations = '/ai-recommendations';
  static const String languageSettings = '/language-settings';
  static const String helpSupport = '/help-support';
  static const String verification = '/verification';
  static const String walletSecurity = '/wallet-security';
  static const String liveQuality = '/live-quality';
  static const String reportUser = '/report-user';
  static const String leaderboardRewards = '/leaderboard-rewards';
  static const String creatorProgram = '/creator-program';
  static const String multiGuest = '/multi-guest';
  static const String giftStreak = '/gift-streak';
  static const String liveRecap = '/live-recap';
  static const String coinExchange = '/coin-exchange';
  static const String familyChat = '/family-chat';
  static const String themeSettings = '/theme-settings';
  static const String dataPrivacy = '/data-privacy';
  static const String liveCountdown = '/live-countdown';
  static const String hostApplication = '/host-application';
  static const String giftRanking = '/gift-ranking';
  static const String profileVisitors = '/profile-visitors';
  static const String createMoment = '/create-moment';
  static const String agencyApply = '/agency-apply';
  static const String agencyCommission = '/agency-commission';
  static const String vipComparison = '/vip-comparison';
  static const String subscriptionManagement = '/subscription-management';
  static const String contentGuidelines = '/content-guidelines';
  static const String referralDashboard = '/referral-dashboard';
  static const String aboutApp = '/about';
  static const String coinHistory = '/coin-history';
  static const String notificationSettings = '/notification-settings';
  static const String twoFactorAuth = '/two-factor-auth';
  static const String giftCatalog = '/gift-catalog';
  static const String familyWar = '/family-war';
  static const String loginActivity = '/login-activity';
  static const String bankAccounts = '/bank-accounts';
  static const String diamondHistory = '/diamond-history';
  static const String earningHistory = '/earning-history';
  static const String hashtagFeed = '/hashtag-feed';
  static const String contentFilter = '/content-filter';
  static const String connectedApps = '/connected-apps';
  static const String feedbackCenter = '/feedback-center';
  static const String withdrawalHistory = '/withdrawal-history';
  static const String luckyBag = '/lucky-bag';
  static const String familyTasks = '/family-tasks';
  static const String eventLeaderboard = '/event-leaderboard';
  static const String profileQr = '/profile-qr';
  static const String walletTopup = '/wallet-topup';
  static const String taxInfo = '/tax-info';
  static const String locationFeed = '/location-feed';

  // ── Phase 5: Admin & Moderation ──────────────────────────────────────────
  static const String adminDashboard = '/admin-dashboard';
  static const String moderationQueue = '/moderation-queue';
  static const String userManagement = '/user-management';
  static const String contentReview = '/content-review';
  static const String moderationLog = '/moderation-log';

  static List<GetPage<dynamic>> get pages => [
        GetPage(
          name: splash,
          page: () => const SplashScreen(),
          binding: AuthBinding(),
        ),
        GetPage(name: onboarding, page: () => const OnboardingScreen()),
        GetPage(
          name: login,
          page: () => const LoginScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: register,
          page: () => const RegisterScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: phoneAuth,
          page: () => const PhoneAuthScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: forgotPassword,
          page: () => const ForgotPasswordScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: profileSetup,
          page: () => const ProfileSetupScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: main,
          page: () => const MainScreen(),
          binding: MainBinding(),
        ),
        if (kDebugMode)
          GetPage(name: allFeatures, page: () => const AllFeaturesScreen()),
        GetPage(
          name: liveList,
          page: () => const LiveListScreen(),
          binding: LiveBinding(),
        ),
        GetPage(
          name: goLive,
          page: () => const GoLiveScreen(),
          binding: LiveBinding(),
        ),
        GetPage(
          name: watchLive,
          page: () => const WatchLiveScreen(),
          binding: LiveBinding(),
        ),
        GetPage(
          name: pkBattle,
          page: () => const PkBattleScreen(),
          binding: LiveBinding(),
        ),
        GetPage(
          name: audioRoom,
          page: () => const AudioRoomScreen(),
          binding: LiveBinding(),
        ),
        GetPage(
          name: videoRoom,
          page: () => const VideoRoomScreen(),
          binding: LiveBinding(),
        ),
        GetPage(
          name: feed,
          page: () => const FeedScreen(),
          binding: FeedBinding(),
        ),
        GetPage(
          name: reels,
          page: () => const ReelsScreen(),
          binding: ReelsBinding(),
        ),
        GetPage(
          name: createPost,
          page: () => const CreatePostScreen(),
          binding: FeedBinding(),
        ),
        GetPage(
          name: createReel,
          page: () => const CreateReelScreen(),
          binding: ReelsBinding(),
        ),
        GetPage(
          name: postDetail,
          page: () => const PostDetailScreen(),
          binding: FeedBinding(),
        ),
        GetPage(
          name: chatList,
          page: () => const ChatListScreen(),
          binding: ChatBinding(),
        ),
        GetPage(
          name: chat,
          page: () => const ChatScreen(),
          binding: ChatBinding(),
        ),
        GetPage(
          name: profile,
          page: () => const ProfileScreen(),
          binding: ProfileBinding(),
        ),
        GetPage(
          name: editProfile,
          page: () => const EditProfileScreen(),
          binding: ProfileBinding(),
        ),
        GetPage(
          name: followers,
          page: () => const FollowersScreen(),
          binding: ProfileBinding(),
        ),
        GetPage(
          name: userProfile,
          page: () => const UserProfileScreen(),
          binding: ProfileBinding(),
        ),
        GetPage(
          name: discover,
          page: () => const DiscoverScreen(),
          binding: DiscoverBinding(),
        ),
        GetPage(
          name: nearby,
          page: () => const NearbyScreen(),
          binding: DiscoverBinding(),
        ),
        GetPage(
          name: search,
          page: () => const SearchScreen(),
          binding: DiscoverBinding(),
        ),
        GetPage(
          name: gamesLobby,
          page: () => const GamesLobbyScreen(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: jungleHunt,
          page: () => const JungleHuntGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: luckyWheel,
          page: () => const LuckyWheelGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: goldenFlower,
          page: () => const GoldenFlowerGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: fishingEra,
          page: () => const FishingEraGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: oceanHunt,
          page: () => const OceanHuntGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: fruitManor,
          page: () => const FruitManorGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: luckyNumber,
          page: () => const LuckyNumberGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: pokerKing,
          page: () => const PokerKingGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: tongits,
          page: () => const TongitsGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: treasureAdventure,
          page: () => const TreasureAdventureGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: luckyRiches,
          page: () => const LuckyRichesGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: blackjack,
          page: () => const BlackJackGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: bingo,
          page: () => const BingoGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: ludo,
          page: () => const LudoGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: uno,
          page: () => const UnoGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: domino,
          page: () => const DominoGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: pawMatch,
          page: () => const PawMatchGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: teenPatti,
          page: () => const TeenPattiGame(),
          binding: GamesBinding(),
        ),
        GetPage(
          name: events,
          page: () => const EventsScreen(),
          binding: EventsBinding(),
        ),
        GetPage(
          name: eventDetail,
          page: () => const EventDetailScreen(),
          binding: EventsBinding(),
        ),
        GetPage(
          name: createEvent,
          page: () => const CreateEventScreen(),
          binding: EventsBinding(),
        ),
        GetPage(
          name: agency,
          page: () => const AgencyScreen(),
          binding: AgencyBinding(),
        ),
        GetPage(
          name: agencyDashboard,
          page: () => const AgencyDashboardScreen(),
          binding: AgencyBinding(),
        ),
        GetPage(
          name: agencyHosts,
          page: () => const AgencyHostsScreen(),
          binding: AgencyBinding(),
        ),
        GetPage(
          name: wallet,
          page: () => const WalletScreen(),
          binding: WalletBinding(),
        ),
        GetPage(
          name: buyCoins,
          page: () => const BuyCoinsScreen(),
          binding: WalletBinding(),
        ),
        GetPage(
          name: coinTrading,
          page: () => const CoinTradingScreen(),
          binding: WalletBinding(),
        ),
        GetPage(
          name: withdrawal,
          page: () => const WithdrawalScreen(),
          binding: WalletBinding(),
        ),
        GetPage(
          name: transactions,
          page: () => const TransactionsScreen(),
          binding: WalletBinding(),
        ),
        GetPage(
          name: shop,
          page: () => const ShopScreen(),
          binding: ShopBinding(),
        ),
        GetPage(
          name: frames,
          page: () => const FramesScreen(),
          binding: ShopBinding(),
        ),
        GetPage(
          name: entryAnimations,
          page: () => const EntryAnimationsScreen(),
          binding: ShopBinding(),
        ),
        GetPage(
          name: ranking,
          page: () => const RankingScreen(),
          binding: RankingBinding(),
        ),
        GetPage(
          name: notifications,
          page: () => const NotificationsScreen(),
          binding: NotificationsBinding(),
        ),
        GetPage(
          name: settings,
          page: () => const SettingsScreen(),
          binding: SettingsBinding(),
        ),
        GetPage(
          name: privacySettings,
          page: () => const PrivacySettingsScreen(),
        ),
        GetPage(name: pushSettings, page: () => const PushSettingsScreen()),
        GetPage(
          name: invite,
          page: () => const InviteScreen(),
          binding: InviteBinding(),
        ),
        GetPage(name: earnings, page: () => const EarningsScreen()),
        GetPage(
          name: moments,
          page: () => const MomentsScreen(),
          binding: MomentsBinding(),
        ),
        GetPage(
          name: viewMoment,
          page: () => const ViewMomentScreen(),
          binding: MomentsBinding(),
        ),
        GetPage(
          name: fansClub,
          page: () => const FansClubScreen(),
          binding: ProfileBinding(),
        ),
        GetPage(
          name: dailyCheckin,
          page: () => const DailyCheckinScreen(),
          binding: CheckinBinding(),
        ),
        GetPage(
          name: partyRoom,
          page: () => const PartyRoomScreen(),
          binding: LiveBinding(),
        ),
        GetPage(
          name: nobility,
          page: () => const NobilityScreen(),
          binding: NobilityBinding(),
        ),
        GetPage(
          name: nobilityLeaderboard,
          page: () => const NobilityLeaderboardScreen(),
        ),
        GetPage(
          name: rechargeCenter,
          page: () => const RechargeCenterScreen(),
          binding: WalletBinding(),
        ),
        GetPage(name: earnCoins, page: () => const EarnCoinsScreen()),
        GetPage(
          name: dailyRewards,
          page: () => const DailyRewardsScreen(),
          binding: WalletBinding(),
        ),
        GetPage(name: coinSeller, page: () => const CoinSellerScreen()),
        GetPage(
          name: hostEarnings,
          page: () => const HostEarningsScreen(),
          binding: EarningsBinding(),
        ),
        GetPage(
          name: missions,
          page: () => const MissionsScreen(),
          binding: MissionsBinding(),
        ),
        GetPage(
          name: vlog,
          page: () => const VlogScreen(),
          binding: VlogBinding(),
        ),
        GetPage(
          name: talents,
          page: () => const TalentsScreen(),
          binding: TalentsBinding(),
        ),
        GetPage(
          name: square,
          page: () => const SquareScreen(),
          binding: SquareBinding(),
        ),
        GetPage(
          name: voiceChatLobby,
          page: () => const VoiceChatLobbyScreen(),
          binding: VoiceChatBinding(),
        ),
        GetPage(
          name: randomMatch,
          page: () => const RandomMatchScreen(),
          binding: RandomMatchBinding(),
        ),
        GetPage(
          name: createVlog,
          page: () => const CreateVlogScreen(),
          binding: VlogBinding(),
        ),
        GetPage(name: showcaseTalent, page: () => const ShowcaseTalentScreen()),
        GetPage(
          name: createVoiceRoom,
          page: () => const CreateVoiceRoomScreen(),
          binding: VoiceChatBinding(),
        ),
        GetPage(
          name: voiceChatRoom,
          page: () => const VoiceChatRoomScreen(),
          binding: VoiceChatBinding(),
        ),
        GetPage(name: viewerList, page: () => const ViewerListScreen()),
        GetPage(name: giftHistory, page: () => const GiftHistoryScreen()),
        GetPage(name: levelRewards, page: () => const LevelRewardsScreen()),
        GetPage(
          name: familyLeaderboard,
          page: () => const FamilyLeaderboardScreen(),
          binding: FamilyBinding(),
        ),
        GetPage(
          name: family,
          page: () => const FamilyScreen(),
          binding: FamilyBinding(),
        ),
        GetPage(
          name: vip,
          page: () => const VipScreen(),
          binding: VipBinding(),
        ),
        GetPage(
          name: hostLevel,
          page: () => const HostLevelScreen(),
          binding: LevelBinding(),
        ),
        GetPage(
          name: tasks,
          page: () => const TasksScreen(),
          binding: TasksBinding(),
        ),
        GetPage(
          name: recharge,
          page: () => const RechargeScreen(),
          binding: WalletBinding(),
        ),
        GetPage(name: guardian, page: () => const GuardianScreen()),
        GetPage(
          name: luckyDraw,
          page: () => const LuckyDrawScreen(),
          binding: LuckyDrawBinding(),
        ),
        GetPage(name: dailySpin, page: () => const DailySpinScreen()),
        GetPage(
          name: gameLeaderboard,
          page: () => const GameLeaderboardScreen(),
        ),
        GetPage(name: backpack, page: () => const BackpackScreen()),
        GetPage(name: faceAuth, page: () => const FaceAuthScreen()),
        GetPage(
          name: liveSummary,
          page: () => const LiveSummaryScreen(),
          binding: LiveBinding(),
        ),
        GetPage(name: giftAnalytics, page: () => const GiftAnalyticsScreen()),
        GetPage(name: liveCoHost, page: () => const LiveCoHostScreen()),
        GetPage(name: luckyFlip, page: () => const LuckyFlipScreen()),
        GetPage(name: chatBubbles, page: () => const ChatBubblesScreen()),
        GetPage(name: badges, page: () => const BadgesScreen()),
        GetPage(name: roomThemes, page: () => const RoomThemesScreen()),
        GetPage(name: stickersStore, page: () => const StickersStoreScreen()),
        GetPage(name: weeklyStar, page: () => const WeeklyStarScreen()),
        GetPage(
          name: accountSettings,
          page: () => const AccountSettingsScreen(),
        ),
        GetPage(name: blockedUsers, page: () => const BlockedUsersScreen()),
        GetPage(
          name: achievements,
          page: () => const AchievementsScreen(),
          binding: AchievementsBinding(),
        ),
        GetPage(
          name: starLevel,
          page: () => const StarLevelScreen(),
          binding: LevelBinding(),
        ),
        GetPage(name: scheduledLive, page: () => const ScheduledLiveScreen()),
        GetPage(name: liveReplay, page: () => const LiveReplayScreen()),
        GetPage(
          name: battlePass,
          page: () => const BattlePassScreen(),
          binding: BattlePassBinding(),
        ),
        GetPage(name: trending, page: () => const TrendingScreen()),
        GetPage(name: creatorFund, page: () => const CreatorFundScreen()),
        GetPage(name: subscription, page: () => const SubscriptionScreen()),
        GetPage(name: liveShopping, page: () => const LiveShoppingScreen()),
        GetPage(name: tournament, page: () => const TournamentScreen()),
        GetPage(
          name: tournamentBracket,
          page: () => const TournamentBracketScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<TournamentController>()) {
              Get.put(TournamentController());
            }
          }),
        ),
        GetPage(
          name: storyHighlights,
          page: () => const StoryHighlightsScreen(),
        ),
        GetPage(name: paidLive, page: () => const PaidLiveScreen()),
        GetPage(name: hostAnalytics, page: () => const HostAnalyticsScreen()),
        GetPage(name: charityLive, page: () => const CharityLiveScreen()),
        GetPage(
          name: duetReel,
          page: () => const DuetReelScreen(),
          binding: ReelsBinding(),
        ),
        GetPage(
          name: liveTranslation,
          page: () => const LiveTranslationScreen(),
        ),
        GetPage(name: photoAlbum, page: () => const PhotoAlbumScreen()),
        GetPage(name: p2pTrading, page: () => const P2PTradingScreen()),
        GetPage(
          name: aiRecommendations,
          page: () => const AIRecommendationsScreen(),
        ),
        GetPage(
          name: languageSettings,
          page: () => const LanguageSettingsScreen(),
        ),
        GetPage(name: helpSupport, page: () => const HelpSupportScreen()),
        GetPage(name: verification, page: () => const VerificationScreen()),
        GetPage(name: walletSecurity, page: () => const WalletSecurityScreen()),
        GetPage(name: liveQuality, page: () => const LiveQualityScreen()),
        GetPage(name: reportUser, page: () => const ReportScreen()),
        GetPage(
          name: leaderboardRewards,
          page: () => const LeaderboardRewardsScreen(),
        ),
        GetPage(name: creatorProgram, page: () => const CreatorProgramScreen()),
        GetPage(name: multiGuest, page: () => const MultiGuestScreen()),
        GetPage(name: giftStreak, page: () => const GiftStreakScreen()),
        GetPage(name: liveRecap, page: () => const LiveRecapScreen()),
        GetPage(name: coinExchange, page: () => const CoinExchangeScreen()),
        GetPage(name: familyChat, page: () => const FamilyChatScreen()),
        GetPage(name: themeSettings, page: () => const ThemeSettingsScreen()),
        GetPage(name: dataPrivacy, page: () => const DataPrivacyScreen()),
        GetPage(name: liveCountdown, page: () => const LiveCountdownScreen()),
        GetPage(
          name: hostApplication,
          page: () => const HostApplicationScreen(),
        ),
        GetPage(name: giftRanking, page: () => const GiftRankingScreen()),
        GetPage(
          name: profileVisitors,
          page: () => const ProfileVisitorsScreen(),
        ),
        GetPage(name: createMoment, page: () => const CreateMomentScreen()),
        GetPage(name: agencyApply, page: () => const AgencyApplyScreen()),
        GetPage(
          name: agencyCommission,
          page: () => const AgencyCommissionScreen(),
          binding: AgencyBinding(),
        ),
        GetPage(name: vipComparison, page: () => const VipComparisonScreen()),
        GetPage(
          name: subscriptionManagement,
          page: () => const SubscriptionManagementScreen(),
        ),
        GetPage(
          name: contentGuidelines,
          page: () => const ContentGuidelinesScreen(),
        ),
        GetPage(
          name: referralDashboard,
          page: () => const ReferralDashboardScreen(),
        ),
        GetPage(name: aboutApp, page: () => const AboutScreen()),
        GetPage(name: coinHistory, page: () => const CoinHistoryScreen()),
        GetPage(
          name: notificationSettings,
          page: () => const NotificationSettingsScreen(),
        ),
        GetPage(name: twoFactorAuth, page: () => const TwoFactorAuthScreen()),
        GetPage(name: giftCatalog, page: () => const GiftCatalogScreen()),
        GetPage(name: familyWar, page: () => const FamilyWarScreen()),
        GetPage(name: loginActivity, page: () => const LoginActivityScreen()),
        GetPage(name: bankAccounts, page: () => const BankAccountsScreen()),
        GetPage(name: diamondHistory, page: () => const DiamondHistoryScreen()),
        GetPage(name: earningHistory, page: () => const EarningHistoryScreen()),
        GetPage(name: hashtagFeed, page: () => const HashtagFeedScreen()),
        GetPage(name: contentFilter, page: () => const ContentFilterScreen()),
        GetPage(name: connectedApps, page: () => const ConnectedAppsScreen()),
        GetPage(name: feedbackCenter, page: () => const FeedbackCenterScreen()),
        GetPage(
          name: withdrawalHistory,
          page: () => const WithdrawalHistoryScreen(),
        ),
        GetPage(name: luckyBag, page: () => const LuckyBagScreen()),
        GetPage(name: familyTasks, page: () => const FamilyTasksScreen()),
        GetPage(
          name: eventLeaderboard,
          page: () => const EventLeaderboardScreen(),
        ),
        GetPage(
          name: profileQr,
          page: () => const ProfileQrCodeScreen(),
          binding: ProfileBinding(),
        ),
        GetPage(
          name: walletTopup,
          page: () => const WalletTopupPackagesScreen(),
          binding: WalletBinding(),
        ),
        GetPage(
          name: taxInfo,
          page: () => const TaxInfoScreen(),
          binding: WalletBinding(),
        ),
        GetPage(name: locationFeed, page: () => const LocationFeedScreen()),

        // ── Phase 5: Admin & Moderation ──────────────────────────────────
        GetPage(
          name: adminDashboard,
          page: () => const AdminDashboardScreen(),
          binding: ModerationBinding(),
        ),
        GetPage(
          name: moderationQueue,
          page: () => const ModerationQueueScreen(),
          binding: ModerationBinding(),
        ),
        GetPage(
          name: userManagement,
          page: () => const UserManagementScreen(),
          binding: ModerationBinding(),
        ),
        GetPage(
          name: contentReview,
          page: () => const ContentReviewScreen(),
          binding: ModerationBinding(),
        ),
        GetPage(
          name: moderationLog,
          page: () => const ModerationLogScreen(),
          binding: ModerationBinding(),
        ),
      ];
}
