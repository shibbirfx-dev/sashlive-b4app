import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

class AllFeaturesScreen extends StatelessWidget {
  const AllFeaturesScreen({super.key});

  static const List<Map<String, dynamic>> _features = [
    // Live
    {
      'category': 'Live Streaming',
      'icon': '📺',
      'items': [
        {
          'label': 'Go Live',
          'icon': Icons.videocam_rounded,
          'route': AppRoutes.goLive,
          'color': 0xFFFF0844,
        },
        {
          'label': 'Live List',
          'icon': Icons.live_tv_rounded,
          'route': AppRoutes.liveList,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'PK Battle',
          'icon': Icons.sports_kabaddi_rounded,
          'route': AppRoutes.pkBattle,
          'color': 0xFF6A11CB,
        },
        {
          'label': 'Audio Room',
          'icon': Icons.mic_rounded,
          'route': AppRoutes.audioRoom,
          'color': 0xFFFF8C42,
        },
        {
          'label': 'Video Room',
          'icon': Icons.video_camera_front_rounded,
          'route': AppRoutes.videoRoom,
          'color': 0xFF2575FC,
        },
        {
          'label': 'Party Room',
          'icon': Icons.celebration_rounded,
          'route': AppRoutes.partyRoom,
          'color': 0xFF9C27B0,
        },
      ],
    },
    // Social
    {
      'category': 'Social',
      'icon': '👥',
      'items': [
        {
          'label': 'Feed',
          'icon': Icons.grid_view_rounded,
          'route': AppRoutes.feed,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'Reels',
          'icon': Icons.play_circle_rounded,
          'route': AppRoutes.reels,
          'color': 0xFFFF0844,
        },
        {
          'label': 'Moments',
          'icon': Icons.auto_stories_rounded,
          'route': AppRoutes.moments,
          'color': 0xFF9C27B0,
        },
        {
          'label': 'Square',
          'icon': Icons.dashboard_rounded,
          'route': AppRoutes.square,
          'color': 0xFF2196F3,
        },
        {
          'label': 'VLOGs',
          'icon': Icons.video_library_rounded,
          'route': AppRoutes.vlog,
          'color': 0xFFFF5722,
        },
        {
          'label': 'Talents',
          'icon': Icons.star_rounded,
          'route': AppRoutes.talents,
          'color': 0xFFFFD700,
        },
      ],
    },
    // Discover
    {
      'category': 'Discover',
      'icon': '🔍',
      'items': [
        {
          'label': 'Discover',
          'icon': Icons.explore_rounded,
          'route': AppRoutes.discover,
          'color': 0xFF00BCD4,
        },
        {
          'label': 'Nearby',
          'icon': Icons.location_on_rounded,
          'route': AppRoutes.nearby,
          'color': 0xFF4CAF50,
        },
        {
          'label': 'Search',
          'icon': Icons.search_rounded,
          'route': AppRoutes.search,
          'color': 0xFF9E9E9E,
        },
        {
          'label': 'Events',
          'icon': Icons.event_rounded,
          'route': AppRoutes.events,
          'color': 0xFFFF9800,
        },
        {
          'label': 'Random Match',
          'icon': Icons.shuffle_rounded,
          'route': AppRoutes.randomMatch,
          'color': 0xFFE91E63,
        },
        {
          'label': 'Voice Chat',
          'icon': Icons.record_voice_over_rounded,
          'route': AppRoutes.voiceChatLobby,
          'color': 0xFF673AB7,
        },
      ],
    },
    // Earn
    {
      'category': 'Earn & Wallet',
      'icon': '💰',
      'items': [
        {
          'label': 'Wallet',
          'icon': Icons.account_balance_wallet_rounded,
          'route': AppRoutes.wallet,
          'color': 0xFFFFD700,
        },
        {
          'label': 'Buy Coins',
          'icon': Icons.add_circle_rounded,
          'route': AppRoutes.buyCoins,
          'color': 0xFFFF8C42,
        },
        {
          'label': 'Earn Coins',
          'icon': Icons.stars_rounded,
          'route': AppRoutes.earnCoins,
          'color': 0xFF00C853,
        },
        {
          'label': 'Withdraw',
          'icon': Icons.account_balance_rounded,
          'route': AppRoutes.withdrawal,
          'color': 0xFF4CAF50,
        },
        {
          'label': 'Earnings',
          'icon': Icons.trending_up_rounded,
          'route': AppRoutes.hostEarnings,
          'color': 0xFF6A11CB,
        },
        {
          'label': 'Invite',
          'icon': Icons.people_rounded,
          'route': AppRoutes.invite,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'Agency',
          'icon': Icons.business_center_rounded,
          'route': AppRoutes.agency,
          'color': 0xFF2575FC,
        },
      ],
    },
    // Games
    {
      'category': 'Games',
      'icon': '🎮',
      'items': [
        {
          'label': 'Games Lobby',
          'icon': Icons.games_rounded,
          'route': AppRoutes.gamesLobby,
          'color': 0xFF9C27B0,
        },
        {
          'label': 'Lucky Wheel',
          'icon': Icons.casino_rounded,
          'route': AppRoutes.luckyWheel,
          'color': 0xFFFF9800,
        },
        {
          'label': 'Lucky Draw',
          'icon': Icons.card_giftcard_rounded,
          'route': AppRoutes.luckyDraw,
          'color': 0xFFE91E63,
        },
        {
          'label': 'Daily Spin',
          'icon': Icons.rotate_right_rounded,
          'route': AppRoutes.dailySpin,
          'color': 0xFF6A11CB,
        },
        {
          'label': 'Blackjack',
          'icon': Icons.style_rounded,
          'route': AppRoutes.blackjack,
          'color': 0xFF212121,
        },
        {
          'label': 'Bingo',
          'icon': Icons.grid_on_rounded,
          'route': AppRoutes.bingo,
          'color': 0xFF2196F3,
        },
        {
          'label': 'Poker King',
          'icon': Icons.local_activity_rounded,
          'route': AppRoutes.pokerKing,
          'color': 0xFF4CAF50,
        },
      ],
    },
    // Profile & Status
    {
      'category': 'Profile & Status',
      'icon': '👤',
      'items': [
        {
          'label': 'Profile',
          'icon': Icons.person_rounded,
          'route': AppRoutes.profile,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'VIP',
          'icon': Icons.workspace_premium,
          'route': AppRoutes.nobility,
          'color': 0xFFFFD700,
        },
        {
          'label': 'Ranking',
          'icon': Icons.emoji_events_rounded,
          'route': AppRoutes.ranking,
          'color': 0xFFFF8C42,
        },
        {
          'label': 'Family',
          'icon': Icons.group_rounded,
          'route': AppRoutes.familyLeaderboard,
          'color': 0xFF9C27B0,
        },
        {
          'label': 'Missions',
          'icon': Icons.flag_rounded,
          'route': AppRoutes.missions,
          'color': 0xFF4CAF50,
        },
        {
          'label': 'Check-in',
          'icon': Icons.calendar_today_rounded,
          'route': AppRoutes.dailyCheckin,
          'color': 0xFF2196F3,
        },
        {
          'label': 'Host Level',
          'icon': Icons.military_tech_rounded,
          'route': AppRoutes.hostLevel,
          'color': 0xFFFFD700,
        },
        {
          'label': 'Nobility',
          'icon': Icons.workspace_premium_rounded,
          'route': AppRoutes.nobilityLeaderboard,
          'color': 0xFFFF0844,
        },
      ],
    },
    // Shop
    {
      'category': 'Shop',
      'icon': '🛍️',
      'items': [
        {
          'label': 'Shop',
          'icon': Icons.store_rounded,
          'route': AppRoutes.shop,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'Frames',
          'icon': Icons.photo_filter_rounded,
          'route': AppRoutes.frames,
          'color': 0xFF9C27B0,
        },
        {
          'label': 'Entry FX',
          'icon': Icons.animation_rounded,
          'route': AppRoutes.entryAnimations,
          'color': 0xFF2575FC,
        },
        {
          'label': 'Recharge',
          'icon': Icons.bolt_rounded,
          'route': AppRoutes.rechargeCenter,
          'color': 0xFFFFD700,
        },
        {
          'label': 'Coin Seller',
          'icon': Icons.swap_horiz_rounded,
          'route': AppRoutes.coinSeller,
          'color': 0xFF11998E,
        },
        {
          'label': 'Daily Rewards',
          'icon': Icons.card_giftcard_rounded,
          'route': AppRoutes.dailyRewards,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'Badges',
          'icon': Icons.military_tech_rounded,
          'route': AppRoutes.badges,
          'color': 0xFFFFD700,
        },
        {
          'label': 'Stickers',
          'icon': Icons.emoji_emotions_rounded,
          'route': AppRoutes.stickersStore,
          'color': 0xFFFF8C42,
        },
        {
          'label': 'Chat Bubbles',
          'icon': Icons.chat_bubble_rounded,
          'route': AppRoutes.chatBubbles,
          'color': 0xFF9C27B0,
        },
        {
          'label': 'Room Themes',
          'icon': Icons.palette_rounded,
          'route': AppRoutes.roomThemes,
          'color': 0xFF2575FC,
        },
      ],
    },
    // Events & Contests
    {
      'category': 'Events & Contests',
      'icon': '🎉',
      'items': [
        {
          'label': 'Weekly Star',
          'icon': Icons.star_rounded,
          'route': AppRoutes.weeklyStar,
          'color': 0xFFFFD700,
        },
        {
          'label': 'Lucky Flip',
          'icon': Icons.style_rounded,
          'route': AppRoutes.luckyFlip,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'Events',
          'icon': Icons.celebration_rounded,
          'route': AppRoutes.events,
          'color': 0xFFFF8C42,
        },
        {
          'label': 'Gift History',
          'icon': Icons.history_rounded,
          'route': AppRoutes.giftHistory,
          'color': 0xFF6A11CB,
        },
        {
          'label': 'Gift Analytics',
          'icon': Icons.bar_chart_rounded,
          'route': AppRoutes.giftAnalytics,
          'color': 0xFF2575FC,
        },
        {
          'label': 'Co-Host Mgmt',
          'icon': Icons.people_alt_rounded,
          'route': AppRoutes.liveCoHost,
          'color': 0xFF11998E,
        },
      ],
    },
    // New Features
    {
      'category': 'New Features',
      'icon': '🚀',
      'items': [
        {
          'label': 'Achievements',
          'icon': Icons.emoji_events_rounded,
          'route': AppRoutes.achievements,
          'color': 0xFFFFD700,
        },
        {
          'label': 'Battle Pass',
          'icon': Icons.military_tech_rounded,
          'route': AppRoutes.battlePass,
          'color': 0xFF6A11CB,
        },
        {
          'label': 'Trending',
          'icon': Icons.trending_up_rounded,
          'route': AppRoutes.trending,
          'color': 0xFFFF4500,
        },
        {
          'label': 'Live Shop',
          'icon': Icons.shopping_bag_rounded,
          'route': AppRoutes.liveShopping,
          'color': 0xFF11998E,
        },
        {
          'label': 'Creator Fund',
          'icon': Icons.monetization_on_rounded,
          'route': AppRoutes.creatorFund,
          'color': 0xFF4CAF50,
        },
        {
          'label': 'Subscribe',
          'icon': Icons.subscriptions_rounded,
          'route': AppRoutes.subscription,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'Scheduled',
          'icon': Icons.calendar_today_rounded,
          'route': AppRoutes.scheduledLive,
          'color': 0xFF2575FC,
        },
        {
          'label': 'Replays',
          'icon': Icons.replay_rounded,
          'route': AppRoutes.liveReplay,
          'color': 0xFFFF8C42,
        },
        {
          'label': 'Star Level',
          'icon': Icons.star_rounded,
          'route': AppRoutes.starLevel,
          'color': 0xFFFFD700,
        },
        {
          'label': 'Tournament',
          'icon': Icons.emoji_events_rounded,
          'route': AppRoutes.tournament,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'Highlights',
          'icon': Icons.auto_stories_rounded,
          'route': AppRoutes.storyHighlights,
          'color': 0xFF9C27B0,
        },
        {
          'label': 'Paid Live',
          'icon': Icons.monetization_on_rounded,
          'route': AppRoutes.paidLive,
          'color': 0xFF11998E,
        },
        {
          'label': 'Analytics',
          'icon': Icons.bar_chart_rounded,
          'route': AppRoutes.hostAnalytics,
          'color': 0xFF2575FC,
        },
        {
          'label': 'Charity',
          'icon': Icons.favorite_rounded,
          'route': AppRoutes.charityLive,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'Duet',
          'icon': Icons.people_rounded,
          'route': AppRoutes.duetReel,
          'color': 0xFFFF8C42,
        },
        {
          'label': 'Translation',
          'icon': Icons.translate_rounded,
          'route': AppRoutes.liveTranslation,
          'color': 0xFF2575FC,
        },
        {
          'label': 'Photo Album',
          'icon': Icons.photo_library_rounded,
          'route': AppRoutes.photoAlbum,
          'color': 0xFF9C27B0,
        },
        {
          'label': 'P2P Trade',
          'icon': Icons.swap_horiz_rounded,
          'route': AppRoutes.p2pTrading,
          'color': 0xFF11998E,
        },
        {
          'label': 'AI For You',
          'icon': Icons.auto_awesome_rounded,
          'route': AppRoutes.aiRecommendations,
          'color': 0xFF6A11CB,
        },
        {
          'label': 'Verification',
          'icon': Icons.verified_rounded,
          'route': AppRoutes.verification,
          'color': 0xFF1DA1F2,
        },
        {
          'label': 'Creator Pro',
          'icon': Icons.movie_creation_rounded,
          'route': AppRoutes.creatorProgram,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'LB Rewards',
          'icon': Icons.emoji_events_rounded,
          'route': AppRoutes.leaderboardRewards,
          'color': 0xFFFFD700,
        },
        {
          'label': 'Stream Quality',
          'icon': Icons.hd_rounded,
          'route': AppRoutes.liveQuality,
          'color': 0xFF11998E,
        },
        {
          'label': 'Wallet Security',
          'icon': Icons.security_rounded,
          'route': AppRoutes.walletSecurity,
          'color': 0xFF6A11CB,
        },
        {
          'label': 'Gift Ranking',
          'icon': Icons.emoji_events_rounded,
          'route': AppRoutes.giftRanking,
          'color': 0xFFFFD700,
        },
        {
          'label': 'Visitors',
          'icon': Icons.visibility_rounded,
          'route': AppRoutes.profileVisitors,
          'color': 0xFF2575FC,
        },
        {
          'label': 'VIP Compare',
          'icon': Icons.workspace_premium_rounded,
          'route': AppRoutes.vipComparison,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'Agency Apply',
          'icon': Icons.business_center_rounded,
          'route': AppRoutes.agencyApply,
          'color': 0xFF9C27B0,
        },
        {
          'label': 'Host Apply',
          'icon': Icons.mic_rounded,
          'route': AppRoutes.hostApplication,
          'color': 0xFFFF8C42,
        },
        {
          'label': 'Countdown',
          'icon': Icons.timer_rounded,
          'route': AppRoutes.liveCountdown,
          'color': 0xFFFF0844,
        },
        {
          'label': 'Coin Rate',
          'icon': Icons.currency_exchange_rounded,
          'route': AppRoutes.coinExchange,
          'color': 0xFF11998E,
        },
        {
          'label': 'Gift Catalog',
          'icon': Icons.card_giftcard_rounded,
          'route': AppRoutes.giftCatalog,
          'color': 0xFFFF69B4,
        },
        {
          'label': 'Family War',
          'icon': Icons.sports_kabaddi_rounded,
          'route': AppRoutes.familyWar,
          'color': 0xFFFF4D8D,
        },
        {
          'label': 'Login Activity',
          'icon': Icons.devices_rounded,
          'route': AppRoutes.loginActivity,
          'color': 0xFF2575FC,
        },
        {
          'label': 'Bank Accounts',
          'icon': Icons.account_balance_rounded,
          'route': AppRoutes.bankAccounts,
          'color': 0xFF4CAF50,
        },
        {
          'label': 'Coin History',
          'icon': Icons.history_rounded,
          'route': AppRoutes.coinHistory,
          'color': 0xFFFFD700,
        },
        {
          'label': 'Notif Settings',
          'icon': Icons.notifications_rounded,
          'route': AppRoutes.notificationSettings,
          'color': 0xFFFF8C42,
        },
        {
          'label': '2FA Security',
          'icon': Icons.security_rounded,
          'route': AppRoutes.twoFactorAuth,
          'color': 0xFF6A11CB,
        },
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('All Features'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Get.toNamed(AppRoutes.search),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _features.length,
        itemBuilder: (context, index) {
          final section = _features[index];
          final items = section['items'] as List<Map<String, dynamic>>;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: 12, top: index == 0 ? 0 : 20),
                child: Row(
                  children: [
                    Text(
                      section['icon'] as String,
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      section['category'] as String,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 0.9,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  final color = Color(item['color'] as int);
                  return GestureDetector(
                    onTap: () => Get.toNamed(item['route'] as String),
                    child: Container(
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: color.withValues(alpha: 0.25)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              item['icon'] as IconData,
                              color: color,
                              size: 22,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item['label'] as String,
                            style: TextStyle(
                              color: color,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
