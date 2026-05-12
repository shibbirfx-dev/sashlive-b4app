import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/models/live_model.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gift_animation_overlay.dart';
import 'package:sashlive/core/widgets/gift_panel.dart';
import 'package:sashlive/core/widgets/live_badge.dart';
import 'package:sashlive/core/widgets/live_comment_item.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import '../controllers/live_controller.dart';
import '../widgets/contribution_board.dart';
import '../widgets/entry_banner.dart';
import '../widgets/gift_combo_overlay.dart';
import '../widgets/live_earning_overlay.dart';
import '../widgets/live_host_dashboard.dart';
import '../widgets/live_treasure_box.dart';
import '../widgets/lucky_bag_widget.dart';
import 'live_admin_panel.dart';

// --- Helpers ------------------------------------------------------------------
String _fmt(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return n.toString();
}

// --- Main Screen --------------------------------------------------------------
class WatchLiveScreen extends StatefulWidget {
  const WatchLiveScreen({super.key});
  @override
  State<WatchLiveScreen> createState() => _WatchLiveScreenState();
}

class _WatchLiveScreenState extends State<WatchLiveScreen>
    with TickerProviderStateMixin {
  final _commentCtrl = TextEditingController();
  final _commentFocus = FocusNode();
  final _scrollCtrl = ScrollController();

  // Panel visibility
  bool _showGiftPanel = false;
  bool _showTopFans = false;
  bool _showMusicPanel = false;
  bool _showBeautyPanel = false;
  bool _showSharePanel = false;
  bool _showTaskPanel = false;
  bool _showSeatPanel = false;
  bool _showGamePanel = false;
  bool _showStickerPanel = false;
  bool _showLuckyBagPanel = false;
  bool _showTreasureBoxPanel = false;
  bool _showHostDashboard = false;
  bool _isFollowing = false;
  bool _isHost = false;

  // Active stickers on stream
  final List<String> _activeStickers = [];

  // Lucky draw
  bool _luckyDrawActive = false;
  int _luckyDrawCountdown = 0;
  Timer? _luckyDrawTimer;
  Timer? _luckyDrawSpawnTimer;

  // Like float animation
  final List<_FloatingHeart> _hearts = [];
  late AnimationController _heartCtrl;

  // PK timer
  Timer? _pkTimer;
  int _pkSeconds = 300; // 5 min

  // Music
  bool _musicPlaying = false;
  double _musicVolume = 0.7;
  final String _currentSong = 'Blinding Lights';

  // Beauty
  bool _beautyOn = false;
  double _beautyLevel = 0.5;

  // Sound effects
  final _soundEffects = [
    '👏 Clap',
    '😂 Laugh',
    '🎉 Cheer',
    '👎 Boo',
    '🔥 Fire',
  ];

  // Top contributors are now fetched from LiveController

  // Seat requests mock
  final _seatRequests = [
    {'name': 'User123', 'avatar': 'https://i.pravatar.cc/150?img=15'},
    {'name': 'StarFan', 'avatar': 'https://i.pravatar.cc/150?img=20'},
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _heartCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat();
    final live = Get.arguments as LiveModel?;
    final ctrl = Get.find<LiveController>();
    if (live != null) {
      _isHost = ctrl.isHost.value;
      if (!_isHost) ctrl.watchLive(live);
      if (live.pkActive) _startPkTimer();
    }
    _scheduleLuckyDraw();
  }

  void _startPkTimer() {
    _pkTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_pkSeconds > 0) {
        _pkSeconds--;
        final m = _pkSeconds ~/ 60;
        final s = _pkSeconds % 60;
        Get.find<LiveController>().pkTimeLeft.value =
            '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
      } else {
        _pkTimer?.cancel();
      }
    });
  }

  void _scheduleLuckyDraw() {
    _luckyDrawSpawnTimer = Timer(
      Duration(seconds: 20 + math.Random().nextInt(40)),
      () {
        if (mounted) {
          setState(() {
            _luckyDrawActive = true;
            _luckyDrawCountdown = 15;
          });
          _luckyDrawTimer = Timer.periodic(const Duration(seconds: 1), (t) {
            if (!mounted) {
              t.cancel();
              return;
            }
            setState(() => _luckyDrawCountdown--);
            if (_luckyDrawCountdown <= 0) {
              t.cancel();
              setState(() => _luckyDrawActive = false);
            }
          });
        }
      },
    );
  }

  void _claimLuckyDraw() {
    _luckyDrawTimer?.cancel();
    setState(() => _luckyDrawActive = false);
    final reward = (math.Random().nextInt(50) + 10);
    Get.snackbar(
      '🍀 Lucky Draw!',
      'You won $reward SC!',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.coinGold.withValues(alpha: 0.9),
      colorText: Colors.black,
      duration: const Duration(seconds: 3),
    );
  }

  void _addHeart() {
    if (!mounted) return;
    setState(() {
      // Cap at 30 hearts to prevent unbounded memory growth
      if (_hearts.length >= 30) _hearts.removeAt(0);
      _hearts.add(
        _FloatingHeart(
          x: 0.3 + math.Random().nextDouble() * 0.4,
          color: [
            AppColors.primary,
            AppColors.error,
            AppColors.giftPink,
            AppColors.accent,
            Colors.orange,
          ][math.Random().nextInt(5)],
        ),
      );
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _hearts.isNotEmpty) setState(() => _hearts.removeAt(0));
    });
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _heartCtrl.dispose();
    _commentCtrl.dispose();
    _commentFocus.dispose();
    _scrollCtrl.dispose();
    _pkTimer?.cancel();
    _luckyDrawTimer?.cancel();
    _luckyDrawSpawnTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<LiveController>();
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onTap: () {
          _commentFocus.unfocus();
          setState(() {
            _showGiftPanel = false;
            _showMusicPanel = false;
            _showBeautyPanel = false;
            _showSharePanel = false;
            _showTaskPanel = false;
            _showSeatPanel = false;
            _showGamePanel = false;
            _showStickerPanel = false;
          });
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Background / camera feed
            _Background(ctrl: ctrl),
            // 2. Gradient overlays
            _Gradients(),
            // 3. PK overlay
            Obx(
              () => ctrl.pkActive.value
                  ? _PkOverlay(ctrl: ctrl)
                  : const SizedBox(),
            ),
            // 4. Top bar
            _TopBar(
              ctrl: ctrl,
              isHost: _isHost,
              isFollowing: _isFollowing,
              onFollowTap: () => setState(() => _isFollowing = !_isFollowing),
              onTopFansTap: () => setState(() => _showTopFans = !_showTopFans),
              onCloseTap: () => _handleClose(ctrl),
            ),
            // 5. Top fans panel
            if (_showTopFans)
              _TopFansPanel(
                ctrl: ctrl,
                onClose: () => setState(() => _showTopFans = false),
              ),
            // 6. Floating hearts
            ..._hearts.map((h) => _FloatingHeartWidget(heart: h)),
            // 7. Comment feed
            _CommentFeed(ctrl: ctrl, scrollCtrl: _scrollCtrl),
            // 8. Right action column
            _RightActions(
              ctrl: ctrl,
              isHost: _isHost,
              onTopFans: () => setState(() => _showTopFans = !_showTopFans),
              onLike: () {
                ctrl.sendLike();
                _addHeart();
              },
              onShare: () => setState(() => _showSharePanel = !_showSharePanel),
              onSeats: () => setState(() => _showSeatPanel = !_showSeatPanel),
            ),
            // 9. Lucky draw widget
            if (_luckyDrawActive)
              _LuckyDrawWidget(
                countdown: _luckyDrawCountdown,
                onTap: _claimLuckyDraw,
              ),
            // 10. Gift animations
            Obx(
              () => GiftAnimationOverlay(
                animations: ctrl.giftAnimations
                    .map<Map<String, dynamic>>(
                        (g) => {'gift': g, 'userName': 'Viewer'})
                    .toList(),
              ),
            ),
            // 11. Bottom bar
            _BottomBar(
              ctrl: ctrl,
              isHost: _isHost,
              commentCtrl: _commentCtrl,
              commentFocus: _commentFocus,
              showGiftPanel: _showGiftPanel,
              onGiftTap: () => setState(() {
                _showGiftPanel = !_showGiftPanel;
                _showMusicPanel = false;
                _showBeautyPanel = false;
                _showGamePanel = false;
                _showStickerPanel = false;
              }),
              onMusicTap: () => setState(() {
                _showMusicPanel = !_showMusicPanel;
                _showGiftPanel = false;
                _showGamePanel = false;
                _showStickerPanel = false;
              }),
              onBeautyTap: () => setState(() {
                _showBeautyPanel = !_showBeautyPanel;
                _showGiftPanel = false;
                _showGamePanel = false;
              }),
              onGameTap: () => setState(() {
                _showGamePanel = !_showGamePanel;
                _showGiftPanel = false;
                _showMusicPanel = false;
                _showBeautyPanel = false;
                _showStickerPanel = false;
              }),
              onStickerTap: () => setState(() {
                _showStickerPanel = !_showStickerPanel;
                _showBeautyPanel = false;
                _showGiftPanel = false;
                _showGamePanel = false;
              }),
              onMoreTap: () => _showHostOptions(ctrl),
              onSendComment: (text) {
                ctrl.sendComment(text);
                _commentCtrl.clear();
                Future.delayed(const Duration(milliseconds: 100), () {
                  if (_scrollCtrl.hasClients) {
                    _scrollCtrl.animateTo(
                      _scrollCtrl.position.maxScrollExtent,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                });
              },
            ),
            // 12. Gift panel
            if (_showGiftPanel)
              Positioned(
                bottom: 70,
                left: 0,
                right: 0,
                child: GiftPanel(
                  onGiftSelected: (gift) {
                    ctrl.sendGift(gift);
                    setState(() => _showGiftPanel = false);
                  },
                  onClose: () => setState(() => _showGiftPanel = false),
                ),
              ),
            // 13. Music panel
            if (_showMusicPanel)
              _MusicPanel(
                isPlaying: _musicPlaying,
                volume: _musicVolume,
                currentSong: _currentSong,
                soundEffects: _soundEffects,
                onPlayToggle: () =>
                    setState(() => _musicPlaying = !_musicPlaying),
                onVolumeChange: (v) => setState(() => _musicVolume = v),
                onClose: () => setState(() => _showMusicPanel = false),
              ),
            // 14. Beauty panel
            if (_showBeautyPanel)
              _BeautyPanel(
                beautyOn: _beautyOn,
                beautyLevel: _beautyLevel,
                onToggle: (v) => setState(() => _beautyOn = v),
                onLevelChange: (v) => setState(() => _beautyLevel = v),
                onClose: () => setState(() => _showBeautyPanel = false),
              ),
            // 15. Share panel
            if (_showSharePanel)
              _SharePanel(
                ctrl: ctrl,
                onClose: () => setState(() => _showSharePanel = false),
              ),
            // 16. Task panel
            if (_showTaskPanel)
              _TaskPanel(
                isHost: _isHost,
                onClose: () => setState(() => _showTaskPanel = false),
              ),
            // 17. Seat panel (party room)
            if (_showSeatPanel)
              _SeatPanel(
                requests: _seatRequests,
                onClose: () => setState(() => _showSeatPanel = false),
              ),
            // 18. Game panel
            if (_showGamePanel)
              _GamePanel(
                onClose: () => setState(() => _showGamePanel = false),
              ),
            // 19. Sticker panel
            if (_showStickerPanel)
              _StickerPanel(
                activeStickers: _activeStickers,
                onAdd: (s) => setState(() {
                  if (!_activeStickers.contains(s)) _activeStickers.add(s);
                }),
                onRemove: (s) => setState(() => _activeStickers.remove(s)),
                onClose: () => setState(() => _showStickerPanel = false),
              ),
            // 20. Active stickers overlay on stream
            if (_activeStickers.isNotEmpty)
              Positioned(
                top: 200,
                right: 70,
                child: Column(
                  children: _activeStickers
                      .take(5)
                      .map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(s, style: const TextStyle(fontSize: 32)),
                        ),
                      )
                      .toList(),
                ),
              ),
            // 21. Host earning overlay (top-left, below top bar)
            if (_isHost)
              const Positioned(
                top: 100,
                left: 12,
                child: LiveEarningOverlay(),
              ),
            // 22. Admin panel button (host only, right side)
            if (_isHost)
              Positioned(
                right: 10,
                top: 100,
                child: GestureDetector(
                  onTap: () => _showAdminPanel(),
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppColors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            // 23. Entry banners (viewer joins)
            Positioned(
              left: 12,
              top: _isHost ? 160 : 100,
              child: const EntryBannerQueue(),
            ),
            // 24. Gift combo overlay
            const GiftComboOverlay(),
            // 25. Lucky bag notification (host drops bag)
            if (_isHost)
              Obx(() {
                final ctrl2 = Get.find<LiveController>();
                if (!ctrl2.luckyBagActive.value) return const SizedBox();
                return Positioned(
                  top: 200,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: GestureDetector(
                      onTap: () => setState(() => _showLuckyBagPanel = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.5),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('🎁', style: TextStyle(fontSize: 20)),
                            SizedBox(width: 8),
                            Text(
                              'Lucky Bag! Tap to grab',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            // 26. Lucky bag panel (viewer grabs)
            if (_showLuckyBagPanel)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => setState(() => _showLuckyBagPanel = false),
                  child: Container(
                    color: Colors.black54,
                    child: Center(
                      child: Obx(() {
                        final c = Get.find<LiveController>();
                        return LuckyBagWidget(
                          totalCoins: c.luckyBagTotalCoins.value,
                          totalBags: c.luckyBagTotal.value,
                          claimedBags: c.luckyBagClaimed.value,
                          onGrab: () {
                            c.grabLuckyBag();
                            setState(() => _showLuckyBagPanel = false);
                          },
                          onExpire: () =>
                              setState(() => _showLuckyBagPanel = false),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            // 27. Treasure box notification
            Obx(() {
              final c = Get.find<LiveController>();
              if (!c.treasureBoxActive.value) return const SizedBox();
              return Positioned(
                bottom: 160,
                right: 70,
                child: GestureDetector(
                  onTap: () => setState(() => _showTreasureBoxPanel = true),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.coinGold.withValues(alpha: 0.5),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_open_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Treasure Box!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            // 28. Treasure box panel
            if (_showTreasureBoxPanel)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => setState(() => _showTreasureBoxPanel = false),
                  child: Container(
                    color: Colors.black54,
                    child: Center(
                      child: Obx(() {
                        final c = Get.find<LiveController>();
                        return LiveTreasureBox(
                          keysRequired: c.treasureBoxKeysRequired.value,
                          currentKeys: c.treasureBoxKeys.value,
                          rewards: const [
                            {'name': '50 SC'},
                            {'name': '100 SC'},
                            {'name': '500 SC'},
                            {'name': 'Rose Gift'},
                            {'name': '1000 SC'},
                          ],
                          onOpen: () {
                            c.openTreasureBox();
                            setState(() => _showTreasureBoxPanel = false);
                          },
                          onEarnKeys: () {
                            setState(() {
                              _showTreasureBoxPanel = false;
                              _showGiftPanel = true;
                            });
                          },
                        );
                      }),
                    ),
                  ),
                ),
              ),
            // 29. Host dashboard panel
            if (_showHostDashboard)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => setState(() => _showHostDashboard = false),
                  child: Container(
                    color: Colors.black54,
                    alignment: Alignment.bottomCenter,
                    child: Obx(() {
                      final c = Get.find<LiveController>();
                      return LiveHostDashboard(
                        viewers: c.viewerCount.value,
                        likes: c.likeCount.value,
                        gifts: c.sessionGiftsReceived.value,
                        duration: c.sessionDurationSeconds.value,
                        recentGifts: c.giftAnimations
                            .map(
                              (g) => {
                                'name': g.name,
                                'coins': g.coins,
                                'imageUrl': g.imageUrl,
                              },
                            )
                            .toList(),
                        topGifters: c.topContributors,
                      );
                    }),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _handleClose(LiveController ctrl) {
    if (_isHost) {
      _showEndDialog(ctrl);
    } else {
      ctrl.leaveLive();
      Get.back();
    }
  }

  void _showHostOptions(LiveController ctrl) {
    Get.bottomSheet(
      _HostOptionsSheet(
        ctrl: ctrl,
        isBeautyOn: _beautyOn,
        isMusicOn: _musicPlaying,
        onBeauty: () {
          Get.back();
          setState(() => _showBeautyPanel = true);
        },
        onMusic: () {
          Get.back();
          setState(() => _showMusicPanel = true);
        },
        onShare: () {
          Get.back();
          setState(() => _showSharePanel = true);
        },
        onTasks: () {
          Get.back();
          setState(() => _showTaskPanel = true);
        },
        onPk: () {
          Get.back();
          Get.toNamed(AppRoutes.pkBattle);
        },
        onViewers: () {
          Get.back();
          Get.toNamed(AppRoutes.viewerList);
        },
        onDashboard: () {
          Get.back();
          setState(() => _showHostDashboard = true);
        },
        onLuckyBag: () {
          Get.back();
          _showDropLuckyBagSheet(ctrl);
        },
        onEnd: () {
          Get.back();
          _showEndDialog(ctrl);
        },
      ),
      isScrollControlled: true,
    );
  }

  void _showDropLuckyBagSheet(LiveController ctrl) {
    int totalCoins = 500;
    int count = 10;
    Get.bottomSheet(
      StatefulBuilder(
        builder: (ctx, setS) => Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '🎁 Drop Lucky Bag',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Text(
                    'Total Coins:',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  ...([200, 500, 1000, 2000].map(
                    (v) => GestureDetector(
                      onTap: () => setS(() => totalCoins = v),
                      child: Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: totalCoins == v
                              ? AppColors.primaryGradient
                              : null,
                          color: totalCoins == v ? null : AppColors.inputFill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$v',
                          style: TextStyle(
                            color:
                                totalCoins == v ? Colors.white : AppColors.grey,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  )),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'Bags:',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  ...([5, 10, 20].map(
                    (v) => GestureDetector(
                      onTap: () => setS(() => count = v),
                      child: Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient:
                              count == v ? AppColors.primaryGradient : null,
                          color: count == v ? null : AppColors.inputFill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$v',
                          style: TextStyle(
                            color: count == v ? Colors.white : AppColors.grey,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  )),
                ],
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Get.back();
                  ctrl.dropLuckyBag(totalCoins: totalCoins, count: count);
                  Get.snackbar(
                    '🎁 Lucky Bag Dropped!',
                    'Viewers can grab $count bags worth $totalCoins coins!',
                    backgroundColor: AppColors.coinGold.withValues(alpha: 0.9),
                    colorText: Colors.black,
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text(
                      'Drop Bag 🎁',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showEndDialog(LiveController ctrl) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'End Stream?',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
        ),
        content: Obx(() => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Are you sure you want to end your live stream?',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                if (ctrl.isRecording.value) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.liveRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppColors.liveRed.withValues(alpha: 0.3)),
                    ),
                    child: const Row(children: [
                      Icon(Icons.fiber_manual_record_rounded,
                          color: AppColors.liveRed, size: 14),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Recording is active — it will be saved automatically.',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 11),
                        ),
                      ),
                    ]),
                  ),
                ],
              ],
            )),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child:
                const Text('Cancel', style: TextStyle(color: AppColors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              // Stop recording before ending
              if (ctrl.isRecording.value) {
                await ctrl.stopRecording();
              }
              await ctrl.endLive();
              Get.offNamed(AppRoutes.liveSummary);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('End Live'),
          ),
        ],
      ),
    );
  }

  void _showAdminPanel() {
    Get.bottomSheet(
      const LiveAdminPanel(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

// --- Background ---------------------------------------------------------------
class _Background extends StatelessWidget {
  final LiveController ctrl;
  const _Background({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final live = ctrl.currentLive.value;
      if (live == null) return Container(color: Colors.black);

      if (!MockService.enabled && ctrl.engine != null) {
        if (ctrl.isHost.value) {
          return AgoraVideoView(
            controller: VideoViewController(
              rtcEngine: ctrl.engine!,
              canvas: const VideoCanvas(uid: 0),
            ),
          );
        } else if (ctrl.remoteUids.isNotEmpty) {
          return AgoraVideoView(
            controller: VideoViewController.remote(
              rtcEngine: ctrl.engine!,
              canvas: VideoCanvas(uid: ctrl.remoteUids.first),
              connection: RtcConnection(channelId: live.agoraChannel),
            ),
          );
        }
      }

      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A0A2E), Color(0xFF0D0D1A), Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              UserAvatar(url: live.hostAvatar, size: 120),
              const SizedBox(height: 16),
              Text(
                live.hostName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const LiveBadge(),
            ],
          ),
        ),
      );
    });
  }
}

// --- Gradients ----------------------------------------------------------------
class _Gradients extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 220,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xBB000000), Colors.transparent],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        const Spacer(),
        Container(
          height: 380,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, Color(0xEE000000)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }
}

// --- PK Overlay ---------------------------------------------------------------
class _PkOverlay extends StatelessWidget {
  final LiveController ctrl;
  const _PkOverlay({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 90,
      left: 12,
      right: 12,
      child: Obx(() {
        final live = ctrl.currentLive.value;
        if (live == null) return const SizedBox();
        final total = live.pkHostScore + live.pkOpponentScore;
        final hostRatio = total == 0 ? 0.5 : live.pkHostScore / total;
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(14),
            border:
                Border.all(color: AppColors.pkPurple.withValues(alpha: 0.4)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        UserAvatar(url: live.hostAvatar, size: 28),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            live.hostName,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: AppColors.pkGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🎵', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 4),
                        Obx(
                          () => Text(
                            ctrl.pkTimeLeft.value.isEmpty
                                ? '5:00'
                                : ctrl.pkTimeLeft.value,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            live.pkOpponentName ?? 'Opponent',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const UserAvatar(
                          url: 'https://i.pravatar.cc/150?img=8',
                          size: 28,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Score bar
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Row(
                  children: [
                    Flexible(
                      flex: (hostRatio * 100).round().clamp(1, 99),
                      child: Container(
                        height: 10,
                        decoration: const BoxDecoration(
                          gradient: AppColors.primaryGradient,
                        ),
                      ),
                    ),
                    Flexible(
                      flex: ((1 - hostRatio) * 100).round().clamp(1, 99),
                      child: Container(
                        height: 10,
                        decoration: const BoxDecoration(
                          gradient: AppColors.pkGradient,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.card_giftcard_rounded,
                        color: AppColors.primary,
                        size: 13,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        _fmt(live.pkHostScore),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'VS',
                    style: TextStyle(
                      color: AppColors.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        _fmt(live.pkOpponentScore),
                        style: const TextStyle(
                          color: AppColors.pkBlue,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(
                        Icons.card_giftcard_rounded,
                        color: AppColors.pkBlue,
                        size: 13,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}

// --- Top Bar ------------------------------------------------------------------
class _TopBar extends StatelessWidget {
  final LiveController ctrl;
  final bool isHost, isFollowing;
  final VoidCallback onFollowTap, onTopFansTap, onCloseTap;

  const _TopBar({
    required this.ctrl,
    required this.isHost,
    required this.isFollowing,
    required this.onFollowTap,
    required this.onTopFansTap,
    required this.onCloseTap,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Obx(() {
            final live = ctrl.currentLive.value;
            if (live == null) return const SizedBox();
            return Row(
              children: [
                // Host info pill
                Flexible(
                  child: GestureDetector(
                    onTap: () => Get.toNamed(
                      AppRoutes.userProfile,
                      arguments: {'userId': live.hostId},
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          UserAvatar(
                            url: live.hostAvatar,
                            size: 34,
                            isOnline: true,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  live.hostName,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Row(
                                  children: [
                                    const LiveBadge(),
                                    const SizedBox(width: 4),
                                    // Recording indicator
                                    Obx(() => ctrl.isRecording.value
                                        ? Container(
                                            margin:
                                                const EdgeInsets.only(right: 4),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 5, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.liveRed,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                    Icons
                                                        .fiber_manual_record_rounded,
                                                    color: Colors.white,
                                                    size: 8),
                                                SizedBox(width: 2),
                                                Text('REC',
                                                    style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 8,
                                                        fontWeight:
                                                            FontWeight.w900)),
                                              ],
                                            ),
                                          )
                                        : const SizedBox()),
                                    const Icon(
                                      Icons.remove_red_eye_rounded,
                                      color: AppColors.grey,
                                      size: 10,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      _fmt(ctrl.viewerCount.value),
                                      style: const TextStyle(
                                        color: AppColors.grey,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (!isHost) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: onFollowTap,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  gradient: isFollowing
                                      ? null
                                      : AppColors.primaryGradient,
                                  color: isFollowing ? Colors.white24 : null,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  isFollowing ? '? Following' : '+ Follow',
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                // Top 3 contributor avatars
                ...ctrl.topContributors.take(3).map(
                      (fan) => Padding(
                        padding: const EdgeInsets.only(right: 3),
                        child: GestureDetector(
                          onTap: onTopFansTap,
                          child: Stack(
                            children: [
                              UserAvatar(
                                  url: fan['avatar'] as String, size: 28),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: fan['rank'] == 1
                                        ? AppColors.rankGold
                                        : fan['rank'] == 2
                                            ? AppColors.rankSilver
                                            : AppColors.rankBronze,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.black, width: 1),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${fan['rank']}',
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 7,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                const Spacer(),
                // Network quality indicator (host only)
                if (isHost)
                  Obx(() {
                    final q = ctrl.currentNetworkQuality.value;
                    Color qColor;
                    IconData qIcon;
                    if (q <= 1) {
                      qColor = AppColors.success;
                      qIcon = Icons.signal_wifi_4_bar_rounded;
                    } else if (q <= 3) {
                      qColor = AppColors.warning;
                      qIcon = Icons
                          .signal_wifi_statusbar_connected_no_internet_4_rounded;
                    } else {
                      qColor = AppColors.error;
                      qIcon = Icons.signal_wifi_off_rounded;
                    }
                    return Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.black45,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(qIcon, color: qColor, size: 16),
                    );
                  }),
                // Close button
                _TBtn(icon: Icons.close_rounded, onTap: onCloseTap),
              ],
            );
          }),
        ),
      ),
    );
  }
}

// --- Top Fans Panel -----------------------------------------------------------
class _TopFansPanel extends StatelessWidget {
  final LiveController ctrl;
  final VoidCallback onClose;
  const _TopFansPanel({required this.ctrl, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 100,
      left: 12,
      right: 12,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '🏆 Top Contributors',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.grey,
                    size: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...ctrl.topContributors.map(
              (fan) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: fan['rank'] == 1
                            ? AppColors.rankGold
                            : fan['rank'] == 2
                                ? AppColors.rankSilver
                                : AppColors.rankBronze,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${fan['rank']}',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    UserAvatar(url: fan['avatar'] as String, size: 32),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fan['name'] as String,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          color: AppColors.coinGold,
                          size: 13,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          _fmt(fan['coins'] as int),
                          style: const TextStyle(
                            color: AppColors.coinGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        )),
      ),
    );
  }
}

// --- Floating Hearts ----------------------------------------------------------
class _FloatingHeart {
  final double x;
  final Color color;
  _FloatingHeart({required this.x, required this.color});
}

class _FloatingHeartWidget extends StatefulWidget {
  final _FloatingHeart heart;
  const _FloatingHeartWidget({required this.heart});
  @override
  State<_FloatingHeartWidget> createState() => _FloatingHeartWidgetState();
}

class _FloatingHeartWidgetState extends State<_FloatingHeartWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _y, _opacity, _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();
    _y = Tween<double>(begin: 0, end: -200)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _opacity = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.6, 1.0)),
    );
    _scale = Tween<double>(begin: 0.5, end: 1.2)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Positioned(
        left: widget.heart.x * size.width,
        bottom: 160 + _y.value,
        child: Opacity(
          opacity: _opacity.value,
          child: Transform.scale(
            scale: _scale.value,
            child: Icon(
              Icons.favorite_rounded,
              color: widget.heart.color,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}

// --- Comment Feed -------------------------------------------------------------
class _CommentFeed extends StatelessWidget {
  final LiveController ctrl;
  final ScrollController scrollCtrl;
  const _CommentFeed({required this.ctrl, required this.scrollCtrl});

  void _showViewerActions(BuildContext context, Map<String, dynamic> comment) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundImage:
                      NetworkImage(comment['userAvatar'] as String),
                  radius: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  comment['userName'] as String,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.border),
            _ActionTile(
              icon: Icons.person_rounded,
              label: 'View Profile',
              onTap: () {
                Get.back();
                Get.toNamed(
                  AppRoutes.userProfile,
                  arguments: {'userId': comment['userId']},
                );
              },
            ),
            _ActionTile(
              icon: Icons.person_add_rounded,
              label: 'Follow',
              color: AppColors.primary,
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Followed',
                  'You followed ${comment['userName']}',
                  backgroundColor: AppColors.success,
                  colorText: AppColors.white,
                );
              },
            ),
            _ActionTile(
              icon: Icons.card_giftcard_rounded,
              label: 'Send Gift',
              color: AppColors.giftPink,
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Gift',
                  'Opening gift panel...',
                  backgroundColor: AppColors.surface,
                  colorText: AppColors.white,
                );
              },
            ),
            _ActionTile(
              icon: Icons.volume_off_rounded,
              label: 'Mute in Room',
              color: AppColors.warning,
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Muted',
                  '${comment['userName']} has been muted',
                  backgroundColor: AppColors.warning,
                  colorText: Colors.black,
                );
              },
            ),
            _ActionTile(
              icon: Icons.block_rounded,
              label: 'Block from Room',
              color: AppColors.error,
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Blocked',
                  '${comment['userName']} has been blocked',
                  backgroundColor: AppColors.error,
                  colorText: AppColors.white,
                );
              },
            ),
            _ActionTile(
              icon: Icons.flag_rounded,
              label: 'Report',
              color: AppColors.grey,
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Reported',
                  'Report submitted',
                  backgroundColor: AppColors.surface,
                  colorText: AppColors.white,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 130,
      left: 12,
      right: 72,
      child: Obx(
        () => SizedBox(
          height: 200,
          child: ListView.builder(
            controller: scrollCtrl,
            itemCount: ctrl.liveComments.length,
            itemBuilder: (_, i) {
              final comment = ctrl.liveComments[i];
              final commentMap = {
                'userName': comment.senderName,
                'userAvatar': comment.senderAvatar,
                'text': comment.content,
                'isVip': false,
              };
              return GestureDetector(
                onLongPress: () => _showViewerActions(context, commentMap),
                child: LiveCommentItem(comment: commentMap),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionTile({
    required this.icon,
    required this.label,
    this.color = AppColors.white,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }
}

// --- Right Action Column ------------------------------------------------------
class _RightActions extends StatelessWidget {
  final LiveController ctrl;
  final bool isHost;
  final VoidCallback onTopFans, onLike, onShare, onSeats;

  const _RightActions({
    required this.ctrl,
    required this.isHost,
    required this.onTopFans,
    required this.onLike,
    required this.onShare,
    required this.onSeats,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 10,
      bottom: 140,
      child: Column(
        children: [
          // Leaderboard / top fans
          _SideBtn(
            icon: Icons.emoji_events_rounded,
            color: AppColors.rankGold,
            label: 'Top',
            onTap: () {
              Get.bottomSheet(
                const ContributionBoard(),
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
              );
            },
          ),
          const SizedBox(height: 18),
          // Viewer count
          _SideBtn(
            icon: Icons.people_rounded,
            color: AppColors.info,
            label: Obx(
              () => Text(
                _fmt(ctrl.viewerCount.value),
                style: const TextStyle(color: AppColors.white, fontSize: 10),
              ),
            ),
            onTap: () => Get.toNamed(AppRoutes.viewerList),
          ),
          const SizedBox(height: 18),
          // Like / heart
          _SideBtn(
            icon: Icons.favorite_rounded,
            color: AppColors.error,
            label: Obx(
              () => Text(
                _fmt(ctrl.likeCount.value),
                style: const TextStyle(color: AppColors.white, fontSize: 10),
              ),
            ),
            onTap: onLike,
          ),
          const SizedBox(height: 18),
          // Share
          _SideBtn(
            icon: Icons.share_rounded,
            color: AppColors.white,
            label: 'Share',
            onTap: onShare,
          ),
          const SizedBox(height: 18),
          // Seat request (party room)
          _SideBtn(
            icon: Icons.chair_rounded,
            color: AppColors.secondary,
            label: 'Seats',
            onTap: onSeats,
          ),
        ],
      ),
    );
  }
}

class _SideBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final dynamic label;
  final VoidCallback onTap;
  const _SideBtn({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 3),
            (label is Widget
                ? label
                : Text(
                    label.toString(),
                    style:
                        const TextStyle(color: AppColors.white, fontSize: 10),
                  )) as Widget,
          ],
        ),
      );
}

// --- Lucky Draw Widget --------------------------------------------------------
class _LuckyDrawWidget extends StatefulWidget {
  final int countdown;
  final VoidCallback onTap;
  const _LuckyDrawWidget({required this.countdown, required this.onTap});
  @override
  State<_LuckyDrawWidget> createState() => _LuckyDrawWidgetState();
}

class _LuckyDrawWidgetState extends State<_LuckyDrawWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.95, end: 1.05)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      top: 160,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, child) =>
              Transform.scale(scale: _scale.value, child: child),
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.coinGold.withValues(alpha: 0.6),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🍀', style: TextStyle(fontSize: 22)),
                Text(
                  '${widget.countdown}s',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- Bottom Bar ---------------------------------------------------------------
class _BottomBar extends StatelessWidget {
  final LiveController ctrl;
  final bool isHost, showGiftPanel;
  final TextEditingController commentCtrl;
  final FocusNode commentFocus;
  final VoidCallback onGiftTap, onMusicTap, onBeautyTap, onMoreTap;
  final VoidCallback onGameTap, onStickerTap;
  final Function(String) onSendComment;

  const _BottomBar({
    required this.ctrl,
    required this.isHost,
    required this.showGiftPanel,
    required this.commentCtrl,
    required this.commentFocus,
    required this.onGiftTap,
    required this.onMusicTap,
    required this.onBeautyTap,
    required this.onMoreTap,
    required this.onGameTap,
    required this.onStickerTap,
    required this.onSendComment,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: Row(
            children: [
              // Chat input
              Expanded(
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: TextField(
                    controller: commentCtrl,
                    focusNode: commentFocus,
                    style:
                        const TextStyle(color: AppColors.white, fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: 'Say something...',
                      hintStyle: TextStyle(color: Colors.white38),
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      prefixIcon: Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: Colors.white38,
                        size: 16,
                      ),
                    ),
                    onSubmitted: (text) {
                      if (text.trim().isNotEmpty) onSendComment(text.trim());
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Gift button (always visible)
              _BottomBtn(
                icon: Icons.card_giftcard_rounded,
                color: AppColors.giftPink,
                active: showGiftPanel,
                onTap: onGiftTap,
              ),
              const SizedBox(width: 6),
              // Game button (always visible)
              _BottomBtn(
                icon: Icons.sports_esports_rounded,
                color: AppColors.secondary,
                onTap: onGameTap,
              ),
              const SizedBox(width: 6),
              if (isHost) ...[
                // Sticker icon (host only)
                _BottomBtn(
                  icon: Icons.auto_awesome_rounded,
                  color: AppColors.accent,
                  onTap: onStickerTap,
                ),
                const SizedBox(width: 6),
                // Clip button (host only — creates a 30s manual clip)
                Obx(() => ctrl.isRecording.value
                    ? _BottomBtn(
                        icon: Icons.content_cut_rounded,
                        color: AppColors.liveRed,
                        onTap: () => ctrl.createManualClip(durationSeconds: 30),
                      )
                    : const SizedBox()),
                Obx(() => ctrl.isRecording.value
                    ? const SizedBox(width: 6)
                    : const SizedBox()),
                // Flip camera
                Obx(
                  () => _BottomBtn(
                    icon: Icons.flip_camera_ios_rounded,
                    color: AppColors.white,
                    onTap: () => ctrl.switchCamera(),
                  ),
                ),
                const SizedBox(width: 6),
                // Mute
                Obx(
                  () => _BottomBtn(
                    icon: ctrl.isMuted.value
                        ? Icons.mic_off_rounded
                        : Icons.mic_rounded,
                    color:
                        ctrl.isMuted.value ? AppColors.error : AppColors.white,
                    onTap: () => ctrl.toggleMute(),
                  ),
                ),
                const SizedBox(width: 6),
                // Music
                _BottomBtn(
                  icon: Icons.music_note_rounded,
                  color: AppColors.info,
                  onTap: onMusicTap,
                ),
                const SizedBox(width: 6),
                // Beauty
                _BottomBtn(
                  icon: Icons.face_retouching_natural,
                  color: AppColors.primary,
                  onTap: onBeautyTap,
                ),
                const SizedBox(width: 6),
                // More (PK, viewers, end)
                _BottomBtn(
                  icon: Icons.more_horiz_rounded,
                  color: AppColors.white,
                  onTap: onMoreTap,
                ),
              ] else ...[
                // PK challenge button for viewers
                _BottomBtn(
                  icon: Icons.sports_kabaddi_rounded,
                  color: AppColors.pkPurple,
                  onTap: () => Get.toNamed(AppRoutes.pkBattle),
                ),
                const SizedBox(width: 6),
                // Share
                _BottomBtn(
                  icon: Icons.share_rounded,
                  color: AppColors.white,
                  onTap: () => Get.snackbar(
                    'Share',
                    'Link copied!',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.surface,
                    colorText: AppColors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool active;
  const _BottomBtn({
    required this.icon,
    required this.color,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: active ? color.withValues(alpha: 0.25) : Colors.black54,
            shape: BoxShape.circle,
            border: Border.all(color: active ? color : Colors.white12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
      );
}

// --- Small top button ---------------------------------------------------------
class _TBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _TBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: Colors.black54,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.white, size: 18),
        ),
      );
}

// --- Music Panel --------------------------------------------------------------
class _MusicPanel extends StatelessWidget {
  final bool isPlaying;
  final double volume;
  final String currentSong;
  final List<String> soundEffects;
  final VoidCallback onPlayToggle, onClose;
  final ValueChanged<double> onVolumeChange;

  const _MusicPanel({
    required this.isPlaying,
    required this.volume,
    required this.currentSong,
    required this.soundEffects,
    required this.onPlayToggle,
    required this.onVolumeChange,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 70,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xF01A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PanelHandle(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '🎵 Background Music',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.grey,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Now playing
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.music_note_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentSong,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const Text(
                          'Now Playing',
                          style: TextStyle(color: AppColors.grey, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: onPlayToggle,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Volume
            Row(
              children: [
                const Icon(
                  Icons.volume_down_rounded,
                  color: AppColors.grey,
                  size: 18,
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.border,
                      thumbColor: AppColors.primary,
                      trackHeight: 3,
                    ),
                    child: Slider(value: volume, onChanged: onVolumeChange),
                  ),
                ),
                const Icon(
                  Icons.volume_up_rounded,
                  color: AppColors.white,
                  size: 18,
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Sound effects
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Sound Effects',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: soundEffects
                  .map(
                    (e) => GestureDetector(
                      onTap: () => Get.snackbar(
                        'Effect',
                        '$e played!',
                        snackPosition: SnackPosition.TOP,
                        backgroundColor: AppColors.surface,
                        colorText: AppColors.white,
                        duration: const Duration(seconds: 1),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          e,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// --- Beauty Panel -------------------------------------------------------------
class _BeautyPanel extends StatelessWidget {
  final bool beautyOn;
  final double beautyLevel;
  final ValueChanged<bool> onToggle;
  final ValueChanged<double> onLevelChange;
  final VoidCallback onClose;

  const _BeautyPanel({
    required this.beautyOn,
    required this.beautyLevel,
    required this.onToggle,
    required this.onLevelChange,
    required this.onClose,
  });

  static const _filters = [
    {'label': 'Smooth', 'icon': Icons.face_retouching_natural},
    {'label': 'Whiten', 'icon': Icons.brightness_high_rounded},
    {'label': 'Rosy', 'icon': Icons.favorite_rounded},
    {'label': 'Sharpen', 'icon': Icons.auto_fix_high_rounded},
    {'label': 'Big Eyes', 'icon': Icons.remove_red_eye_rounded},
    {'label': 'Slim Face', 'icon': Icons.face_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 70,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xF01A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PanelHandle(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '? Beauty & Filters',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Row(
                  children: [
                    Switch(
                      value: beautyOn,
                      onChanged: onToggle,
                      activeThumbColor: AppColors.primary,
                    ),
                    GestureDetector(
                      onTap: onClose,
                      child: const Icon(
                        Icons.close_rounded,
                        color: AppColors.grey,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (beautyOn) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'Intensity',
                    style: TextStyle(color: AppColors.grey, fontSize: 12),
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor: AppColors.border,
                        thumbColor: AppColors.primary,
                        trackHeight: 3,
                      ),
                      child:
                          Slider(value: beautyLevel, onChanged: onLevelChange),
                    ),
                  ),
                  Text(
                    '${(beautyLevel * 100).round()}%',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 2.2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _filters.length,
                itemBuilder: (_, i) {
                  final f = _filters[i];
                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          f['icon'] as IconData,
                          color: AppColors.primary,
                          size: 16,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          f['label'] as String,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// --- Share Panel --------------------------------------------------------------
class _SharePanel extends StatelessWidget {
  final LiveController ctrl;
  final VoidCallback onClose;
  const _SharePanel({required this.ctrl, required this.onClose});

  static const _platforms = [
    {
      'label': 'WhatsApp',
      'icon': Icons.chat_rounded,
      'color': Color(0xFF25D366),
    },
    {
      'label': 'Facebook',
      'icon': Icons.facebook_rounded,
      'color': Color(0xFF1877F2),
    },
    {
      'label': 'Twitter',
      'icon': Icons.alternate_email_rounded,
      'color': Color(0xFF1DA1F2),
    },
    {'label': 'Copy Link', 'icon': Icons.link_rounded, 'color': AppColors.grey},
    {'label': 'More', 'icon': Icons.share_rounded, 'color': AppColors.primary},
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 70,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xF01A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PanelHandle(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '📤 Share Live Room',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.grey,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _platforms
                  .map(
                    (p) => GestureDetector(
                      onTap: () {
                        Clipboard.setData(
                          const ClipboardData(
                            text: 'https://sashlive.app/live/room',
                          ),
                        );
                        Get.snackbar(
                          'Shared',
                          'Link copied to clipboard!',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.surface,
                          colorText: AppColors.white,
                        );
                        onClose();
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color:
                                  (p['color'] as Color).withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: (p['color'] as Color)
                                    .withValues(alpha: 0.3),
                              ),
                            ),
                            child: Icon(
                              p['icon'] as IconData,
                              color: p['color'] as Color,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            p['label'] as String,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// --- Task Panel ---------------------------------------------------------------
class _TaskPanel extends StatelessWidget {
  final bool isHost;
  final VoidCallback onClose;
  const _TaskPanel({required this.isHost, required this.onClose});

  static const _viewerTasks = [
    {'title': 'Send 3 gifts', 'reward': 100, 'progress': 0.33, 'done': false},
    {'title': 'Comment 5 times', 'reward': 50, 'progress': 1.0, 'done': true},
    {
      'title': 'Watch for 10 minutes',
      'reward': 80,
      'progress': 0.5,
      'done': false,
    },
    {'title': 'Follow the host', 'reward': 30, 'progress': 0.0, 'done': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 70,
      left: 0,
      right: 0,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 400),
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xF01A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PanelHandle(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '📋 Live Tasks',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.grey,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(
              child: isHost
                  ? Obx(() {
                      final ctrl = Get.find<LiveController>();
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: ctrl.liveTasks.length,
                        itemBuilder: (_, i) {
                          final t = ctrl.liveTasks[i];
                          final current = t['current'] as int;
                          final target = t['target'] as int;
                          final progress = (current / target).clamp(0.0, 1.0);
                          final isDone = current >= target;
                          final claimed = t['claimed'] as bool;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDone
                                    ? AppColors.success.withValues(alpha: 0.3)
                                    : AppColors.border,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t['title'] as String,
                                        style: TextStyle(
                                          color: claimed
                                              ? AppColors.grey
                                              : AppColors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          decoration: claimed
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                              child: LinearProgressIndicator(
                                                value: progress,
                                                minHeight: 4,
                                                backgroundColor:
                                                    AppColors.border,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(
                                                  isDone
                                                      ? AppColors.success
                                                      : AppColors.primary,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            '$current/$target',
                                            style: const TextStyle(
                                              color: AppColors.grey,
                                              fontSize: 9,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.monetization_on_rounded,
                                          color: AppColors.coinGold,
                                          size: 13,
                                        ),
                                        Text(
                                          '+${t['reward']}',
                                          style: const TextStyle(
                                            color: AppColors.coinGold,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    claimed
                                        ? const Icon(
                                            Icons.check_circle_rounded,
                                            color: AppColors.success,
                                            size: 20,
                                          )
                                        : isDone
                                            ? GestureDetector(
                                                onTap: () => ctrl.claimTask(i),
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    gradient:
                                                        AppColors.goldGradient,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      8,
                                                    ),
                                                  ),
                                                  child: const Text(
                                                    'Claim',
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  gradient:
                                                      AppColors.primaryGradient,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: const Text(
                                                  'Go',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    })
                  : ListView(
                      shrinkWrap: true,
                      children: _viewerTasks
                          .map(
                            (t) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: (t['done'] as bool)
                                      ? AppColors.success.withValues(alpha: 0.3)
                                      : AppColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t['title'] as String,
                                          style: TextStyle(
                                            color: (t['done'] as bool)
                                                ? AppColors.grey
                                                : AppColors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            decoration: (t['done'] as bool)
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(3),
                                          child: LinearProgressIndicator(
                                            value: t['progress'] as double,
                                            minHeight: 4,
                                            backgroundColor: AppColors.border,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              (t['done'] as bool)
                                                  ? AppColors.success
                                                  : AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.monetization_on_rounded,
                                            color: AppColors.coinGold,
                                            size: 13,
                                          ),
                                          Text(
                                            '+${t['reward']}',
                                            style: const TextStyle(
                                              color: AppColors.coinGold,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      (t['done'] as bool)
                                          ? const Icon(
                                              Icons.check_circle_rounded,
                                              color: AppColors.success,
                                              size: 20,
                                            )
                                          : Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                gradient:
                                                    AppColors.primaryGradient,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                'Go',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

// --- Seat Panel ---------------------------------------------------------------
class _SeatPanel extends StatelessWidget {
  final List<Map<String, dynamic>> requests;
  final VoidCallback onClose;
  const _SeatPanel({required this.requests, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 70,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xF01A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PanelHandle(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '🪑 Seat Requests',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.grey,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (requests.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No pending seat requests',
                  style: TextStyle(color: AppColors.grey),
                ),
              )
            else
              ...requests.map(
                (r) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      UserAvatar(url: r['avatar'] as String, size: 36),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          r['name'] as String,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Get.snackbar(
                          'Accepted',
                          '${r['name']} joined the seat!',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor:
                              AppColors.success.withValues(alpha: 0.9),
                          colorText: Colors.white,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Accept',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () {
                          Get.snackbar(
                            'Denied',
                            '${r['name']}\'s request was denied.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor:
                                AppColors.error.withValues(alpha: 0.9),
                            colorText: Colors.white,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Text(
                            'Deny',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

// --- Host Options Sheet -------------------------------------------------------
class _HostOptionsSheet extends StatelessWidget {
  final LiveController ctrl;
  final bool isBeautyOn, isMusicOn;
  final VoidCallback onBeauty,
      onMusic,
      onShare,
      onTasks,
      onPk,
      onViewers,
      onDashboard,
      onLuckyBag,
      onEnd;

  const _HostOptionsSheet({
    required this.ctrl,
    required this.isBeautyOn,
    required this.isMusicOn,
    required this.onBeauty,
    required this.onMusic,
    required this.onShare,
    required this.onTasks,
    required this.onPk,
    required this.onViewers,
    required this.onDashboard,
    required this.onLuckyBag,
    required this.onEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PanelHandle(),
          const SizedBox(height: 16),
          const Text(
            'Host Controls',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          // Grid of options
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            childAspectRatio: 0.85,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: [
              _OptionCell(
                icon: Icons.face_retouching_natural,
                label: 'Beauty',
                color: AppColors.primary,
                active: isBeautyOn,
                onTap: onBeauty,
              ),
              _OptionCell(
                icon: Icons.music_note_rounded,
                label: 'Music',
                color: AppColors.secondary,
                active: isMusicOn,
                onTap: onMusic,
              ),
              _OptionCell(
                icon: Icons.sports_kabaddi_rounded,
                label: 'PK Battle',
                color: AppColors.pkPurple,
                onTap: onPk,
              ),
              _OptionCell(
                icon: Icons.people_rounded,
                label: 'Viewers',
                color: AppColors.info,
                onTap: onViewers,
              ),
              _OptionCell(
                icon: Icons.share_rounded,
                label: 'Share',
                color: AppColors.white,
                onTap: onShare,
              ),
              _OptionCell(
                icon: Icons.task_alt_rounded,
                label: 'Tasks',
                color: AppColors.success,
                onTap: onTasks,
              ),
              _OptionCell(
                icon: Icons.card_giftcard_rounded,
                label: 'Lucky Bag',
                color: AppColors.coinGold,
                onTap: onLuckyBag,
              ),
              _OptionCell(
                icon: Icons.bar_chart_rounded,
                label: 'Dashboard',
                color: AppColors.diamondBlue,
                onTap: onDashboard,
              ),
              _OptionCell(
                icon: Icons.admin_panel_settings_rounded,
                label: 'Admin',
                color: AppColors.rankGold,
                onTap: () {
                  Get.back();
                  Get.bottomSheet(
                    const LiveAdminPanel(),
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                  );
                },
              ),
              Obx(
                () => _OptionCell(
                  icon: ctrl.isMuted.value
                      ? Icons.mic_off_rounded
                      : Icons.mic_rounded,
                  label: ctrl.isMuted.value ? 'Unmute' : 'Mute',
                  color: ctrl.isMuted.value ? AppColors.error : AppColors.white,
                  active: ctrl.isMuted.value,
                  onTap: () {
                    ctrl.toggleMute();
                    Get.back();
                  },
                ),
              ),
              Obx(
                () => _OptionCell(
                  icon: ctrl.isFrontCamera.value
                      ? Icons.flip_camera_ios_rounded
                      : Icons.flip_camera_android_rounded,
                  label: 'Flip Cam',
                  color: AppColors.white,
                  onTap: () {
                    ctrl.switchCamera();
                    Get.back();
                  },
                ),
              ),
              Obx(
                () => _OptionCell(
                  icon: ctrl.isCameraOff.value
                      ? Icons.videocam_off_rounded
                      : Icons.videocam_rounded,
                  label: ctrl.isCameraOff.value ? 'Cam Off' : 'Camera',
                  color: ctrl.isCameraOff.value
                      ? AppColors.error
                      : AppColors.white,
                  onTap: () {
                    ctrl.toggleCamera();
                    Get.back();
                  },
                ),
              ),
              _OptionCell(
                icon: Icons.stop_circle_rounded,
                label: 'End Live',
                color: AppColors.error,
                onTap: onEnd,
              ),
              // Recording toggle
              Obx(
                () => _OptionCell(
                  icon: ctrl.isRecording.value
                      ? Icons.stop_rounded
                      : Icons.fiber_manual_record_rounded,
                  label: ctrl.isRecording.value ? 'Stop Rec' : 'Record',
                  color: ctrl.isRecording.value
                      ? AppColors.liveRed
                      : AppColors.white,
                  active: ctrl.isRecording.value,
                  onTap: () {
                    Get.back();
                    ctrl.toggleRecording();
                  },
                ),
              ),
              // RTMP streaming
              Obx(
                () => _OptionCell(
                  icon: Icons.cast_rounded,
                  label: ctrl.isRtmpStreaming.value ? 'Stop RTMP' : 'RTMP',
                  color: ctrl.isRtmpStreaming.value
                      ? AppColors.warning
                      : AppColors.white,
                  active: ctrl.isRtmpStreaming.value,
                  onTap: () {
                    Get.back();
                    if (ctrl.isRtmpStreaming.value) {
                      ctrl.stopRtmpStreaming('');
                    } else {
                      _showRtmpDialog(ctrl);
                    }
                  },
                ),
              ),
              // Screen share
              Obx(
                () => _OptionCell(
                  icon: Icons.screen_share_rounded,
                  label: ctrl.isScreenSharing.value ? 'Stop Share' : 'Screen',
                  color: ctrl.isScreenSharing.value
                      ? AppColors.success
                      : AppColors.white,
                  active: ctrl.isScreenSharing.value,
                  onTap: () {
                    Get.back();
                    ctrl.toggleScreenShare();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _showRtmpDialog(LiveController ctrl) {
    final urlCtrl = TextEditingController();
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('RTMP Stream URL',
          style:
              TextStyle(color: AppColors.white, fontWeight: FontWeight.w700)),
      content: TextField(
        controller: urlCtrl,
        style: const TextStyle(color: AppColors.white),
        decoration: const InputDecoration(
          hintText: 'rtmp://live.youtube.com/live2/...',
          hintStyle: TextStyle(color: AppColors.hintText),
          filled: true,
          fillColor: AppColors.inputFill,
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Get.back(),
            child:
                const Text('Cancel', style: TextStyle(color: AppColors.grey))),
        ElevatedButton(
          onPressed: () {
            Get.back();
            if (urlCtrl.text.trim().isNotEmpty) {
              ctrl.startRtmpStreaming(urlCtrl.text.trim());
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          child: const Text('Start'),
        ),
      ],
    ));
  }
}

class _OptionCell extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool active;
  final VoidCallback onTap;
  const _OptionCell({
    required this.icon,
    required this.label,
    required this.color,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: active ? color.withValues(alpha: 0.25) : AppColors.card,
                shape: BoxShape.circle,
                border: Border.all(color: active ? color : AppColors.border),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
}

// --- Shared panel helpers -----------------------------------------------------
class _PanelHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(2),
        ),
      );
}

// --- Game Panel ---------------------------------------------------------------
class _GamePanel extends StatelessWidget {
  final VoidCallback onClose;
  const _GamePanel({required this.onClose});

  static const _games = [
    {
      'title': 'Lucky Wheel',
      'emoji': '🎡',
      'route': AppRoutes.luckyWheel,
      'desc': 'Spin to win coins',
    },
    {
      'title': 'Fruit Manor',
      'emoji': '🍒',
      'route': AppRoutes.fruitManor,
      'desc': 'Match fruits',
    },
    {
      'title': 'Lucky Number',
      'emoji': '🔢',
      'route': AppRoutes.luckyNumber,
      'desc': 'Pick your number',
    },
    {
      'title': 'Poker King',
      'emoji': '🃏',
      'route': AppRoutes.pokerKing,
      'desc': 'Card battle',
    },
    {
      'title': 'Bingo',
      'emoji': '🎱',
      'route': AppRoutes.bingo,
      'desc': 'Classic bingo',
    },
    {
      'title': 'Lucky Draw',
      'emoji': '🎰',
      'route': AppRoutes.luckyDraw,
      'desc': 'Mystery prizes',
    },
    {
      'title': 'Jungle Hunt',
      'emoji': '🌿',
      'route': AppRoutes.jungleHunt,
      'desc': 'Hunt for gems',
    },
    {
      'title': 'Ocean Hunt',
      'emoji': '🌊',
      'route': AppRoutes.oceanHunt,
      'desc': 'Deep sea treasure',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 70,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xF01A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PanelHandle(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '🎮 Mini Games',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        onClose();
                        Get.toNamed(AppRoutes.gamesLobby);
                      },
                      child: const Text(
                        'All Games',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: onClose,
                      child: const Icon(
                        Icons.close_rounded,
                        color: AppColors.grey,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Play games during live to boost engagement!',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 0.85,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: _games.length,
              itemBuilder: (_, i) {
                final g = _games[i];
                return GestureDetector(
                  onTap: () {
                    onClose();
                    Get.toNamed(g['route'] as String);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          g['emoji'] as String,
                          style: const TextStyle(fontSize: 28),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          g['title'] as String,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          g['desc'] as String,
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 8,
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
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// --- Sticker Panel ------------------------------------------------------------
class _StickerPanel extends StatelessWidget {
  final List<String> activeStickers;
  final ValueChanged<String> onAdd, onRemove;
  final VoidCallback onClose;
  const _StickerPanel({
    required this.activeStickers,
    required this.onAdd,
    required this.onRemove,
    required this.onClose,
  });

  static const _faceStickers = [
    '😀',
    '😂',
    '😍',
    '🥰',
    '😎',
    '🤩',
    '😜',
    '🤔',
    '😴',
    '😡',
    '😢',
    '🥺',
  ];
  static const _effectStickers = [
    '⭐',
    '🔥',
    '💥',
    '✨',
    '🌈',
    '❄️',
    '🌊',
    '🌸',
    '🎉',
    '💫',
    '🌟',
    '💎',
  ];
  static const _funStickers = [
    '🎮',
    '🎵',
    '🎤',
    '🎸',
    '🎹',
    '🎺',
    '🎻',
    '🥁',
    '🎷',
    '🎼',
    '🎧',
    '🎶',
  ];
  static const _frameStickers = [
    '🌺',
    '🌻',
    '🌹',
    '🌷',
    '🌼',
    '🌸',
    '🍀',
    '🍁',
    '🍂',
    '🍃',
    '🌿',
    '🌱',
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 70,
      left: 0,
      right: 0,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 380),
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xF01A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PanelHandle(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '? Live Stickers',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.grey,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Add real-time stickers & AR effects to your stream',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ),
            if (activeStickers.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Text(
                      'Active: ',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        children: activeStickers
                            .map(
                              (s) => GestureDetector(
                                onTap: () => onRemove(s),
                                child: Stack(
                                  children: [
                                    Text(s,
                                        style: const TextStyle(fontSize: 22)),
                                    Positioned(
                                      top: -2,
                                      right: -2,
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: const BoxDecoration(
                                          color: AppColors.error,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close_rounded,
                                          color: Colors.white,
                                          size: 8,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StickerSection(
                      '?? Animal Faces',
                      _faceStickers,
                      activeStickers,
                      onAdd,
                      onRemove,
                    ),
                    const SizedBox(height: 12),
                    _StickerSection(
                      '? Effects',
                      _effectStickers,
                      activeStickers,
                      onAdd,
                      onRemove,
                    ),
                    const SizedBox(height: 12),
                    _StickerSection(
                      '?? Fun',
                      _funStickers,
                      activeStickers,
                      onAdd,
                      onRemove,
                    ),
                    const SizedBox(height: 12),
                    _StickerSection(
                      '??? Frames',
                      _frameStickers,
                      activeStickers,
                      onAdd,
                      onRemove,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StickerSection extends StatelessWidget {
  final String title;
  final List<String> stickers;
  final List<String> active;
  final ValueChanged<String> onAdd, onRemove;
  const _StickerSection(
    this.title,
    this.stickers,
    this.active,
    this.onAdd,
    this.onRemove,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            childAspectRatio: 1.0,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: stickers.length,
          itemBuilder: (_, i) {
            final s = stickers[i];
            final isActive = active.contains(s);
            return GestureDetector(
              onTap: () => isActive ? onRemove(s) : onAdd(s),
              child: Container(
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary.withValues(alpha: 0.2)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isActive ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Center(
                  child: Text(s, style: const TextStyle(fontSize: 22)),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
