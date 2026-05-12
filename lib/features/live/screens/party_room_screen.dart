import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gift_panel.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import '../controllers/live_controller.dart';
import '../controllers/party_room_controller.dart';

// --- Party Room Screen --------------------------------------------------------
// Multi-guest room: up to 25 seats, audio+video, themes, games, PK, gifts

class PartyRoomScreen extends StatefulWidget {
  const PartyRoomScreen({super.key});
  @override
  State<PartyRoomScreen> createState() => _PartyRoomScreenState();
}

class _PartyRoomScreenState extends State<PartyRoomScreen>
    with TickerProviderStateMixin {
  late PartyRoomController _partyCtrl;
  late LiveController _liveCtrl;
  final _commentCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  // UI state
  bool _showGiftPanel = false;
  bool _isMuted = false;
  bool _isCameraOff = false;
  bool _showEntryBanner = true;
  bool _isRecording = false;
  int _selectedTheme = 0;
  bool _handRaised = false;

  // Animations
  late AnimationController _entryCtrl;
  late AnimationController _speakCtrl;
  late AnimationController _giftBannerCtrl;
  late AnimationController _pulseCtrl;
  late Animation<Offset> _entrySlide;
  late Animation<double> _speakAnim;
  late Animation<Offset> _giftBannerSlide;
  late Animation<double> _pulseAnim;

  bool _showGiftBanner = false;
  String _giftBannerText = '';

  static const _themes = [
    {'label': '🌙 Night', 'bg': Color(0xFF0D0D1A), 'accent': Color(0xFF6A11CB)},
    {
      'label': '🌸 Sakura',
      'bg': Color(0xFF1A0D14),
      'accent': Color(0xFFFF4D8D)
    },
    {'label': '🌊 Ocean', 'bg': Color(0xFF0D1A2A), 'accent': Color(0xFF2575FC)},
    {'label': '🔥 Fire', 'bg': Color(0xFF1A0D0D), 'accent': Color(0xFFFF4500)},
    {
      'label': '🌿 Forest',
      'bg': Color(0xFF0D1A0D),
      'accent': Color(0xFF00C853)
    },
    {'label': '✨ Galaxy', 'bg': Color(0xFF0A0A1A), 'accent': Color(0xFFFFD700)},
  ];

  @override
  void initState() {
    super.initState();
    _partyCtrl = Get.find<PartyRoomController>();
    _liveCtrl = Get.find<LiveController>();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _initAnimations();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _entryCtrl.reverse().then((_) {
          if (mounted) setState(() => _showEntryBanner = false);
        });
      }
    });
  }

  void _initAnimations() {
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _entrySlide = Tween<Offset>(begin: const Offset(0, -1.5), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut));

    _speakCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
    _speakAnim = Tween<double>(begin: 0.5, end: 1.0)
        .animate(CurvedAnimation(parent: _speakCtrl, curve: Curves.easeInOut));

    _giftBannerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _giftBannerSlide =
        Tween<Offset>(begin: const Offset(-1.5, 0), end: Offset.zero).animate(
      CurvedAnimation(parent: _giftBannerCtrl, curve: Curves.easeOut),
    );

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.15)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _entryCtrl.dispose();
    _speakCtrl.dispose();
    _giftBannerCtrl.dispose();
    _pulseCtrl.dispose();
    _commentCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _triggerGiftBanner(String text) {
    setState(() {
      _giftBannerText = text;
      _showGiftBanner = true;
    });
    _giftBannerCtrl.forward(from: 0);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _giftBannerCtrl.reverse().then((_) {
          if (mounted) setState(() => _showGiftBanner = false);
        });
      }
    });
  }

  Color get _themeBg => _themes[_selectedTheme]['bg'] as Color;
  Color get _themeAccent => _themes[_selectedTheme]['accent'] as Color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Gradient background
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_themeBg, AppColors.background],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Decorative orbs
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _themeAccent.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.05),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                _buildAnnouncementBanner(),
                _buildThemeStrip(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildHostRow(),
                        const SizedBox(height: 8),
                        _buildSeatGrid(),
                        const SizedBox(height: 8),
                        _buildContributionPodium(),
                        const SizedBox(height: 8),
                        _buildRoomStats(),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
                _buildCommentsSection(),
                if (_showGiftPanel)
                  GiftPanel(
                    onGiftSelected: (gift) {
                      _liveCtrl.sendGift(gift);
                      _triggerGiftBanner(
                        '${MockData.currentUser.displayName} sent ${gift.name}',
                      );
                      setState(() => _showGiftPanel = false);
                    },
                    onClose: () => setState(() => _showGiftPanel = false),
                    userCoins: MockData.currentUser.coins,
                    isHost: false,
                    onLuckyBag: () {
                      setState(() => _showGiftPanel = false);
                      _showLuckyBagDialog();
                    },
                  ),
                _buildBottomBar(),
              ],
            ),
          ),

          // Gift animation overlay
          Obx(() {
            if (_liveCtrl.giftAnimations.isEmpty) {
              return const SizedBox.shrink();
            }
            final gift = _liveCtrl.giftAnimations.first;
            return _GiftAnimOverlay(
              giftName: gift.name,
              userName: 'Viewer',
            );
          }),

          // Entry banner
          if (_showEntryBanner)
            Positioned(
              top: MediaQuery.of(context).padding.top + 60,
              left: 0,
              right: 0,
              child: SlideTransition(
                position: _entrySlide,
                child: _EntryBanner(user: MockData.currentUser),
              ),
            ),

          // Gift banner
          if (_showGiftBanner)
            Positioned(
              top: MediaQuery.of(context).padding.top + 110,
              left: 0,
              child: SlideTransition(
                position: _giftBannerSlide,
                child: _GiftBannerWidget(text: _giftBannerText),
              ),
            ),

          // Recording indicator
          if (_isRecording)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 0,
              right: 0,
              child: const _RecordingBadge(),
            ),
        ],
      ),
    );
  }

  // --- Top Bar ---------------------------------------------------------------
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          _TBtn(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => _showLeaveDialog(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.people_rounded, color: _themeAccent, size: 15),
                  const SizedBox(width: 6),
                  Obx(
                    () => Expanded(
                      child: Text(
                        _partyCtrl.roomName.value,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Obx(
                    () => Row(
                      children: [
                        const Icon(
                          Icons.remove_red_eye_rounded,
                          color: AppColors.grey,
                          size: 12,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          _partyCtrl.viewerCount.value > 0
                              ? _fmtNum(_partyCtrl.viewerCount.value)
                              : '3.2K',
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // LIVE badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF0844), Color(0xFFFF4D8D)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: Colors.white, size: 6),
                SizedBox(width: 4),
                Text(
                  'LIVE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Obx(() =>
              _NetworkBars(quality: _liveCtrl.currentNetworkQuality.value)),
          const SizedBox(width: 6),
          _TBtn(
            icon: Icons.share_rounded,
            onTap: () {
              HapticFeedback.lightImpact();
              _partyCtrl.shareRoom();
            },
          ),
          const SizedBox(width: 6),
          _TBtn(icon: Icons.settings_rounded, onTap: () => _showRoomSettings()),
        ],
      ),
    );
  }

  // --- Announcement Banner ---------------------------------------------------
  Widget _buildAnnouncementBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _themeAccent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _themeAccent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.campaign_rounded, color: _themeAccent, size: 14),
          const SizedBox(width: 6),
          const Expanded(
            child: Text(
              '🎉 Welcome to the party! Send gifts to support hosts. Lucky bags drop every hour!',
              style: TextStyle(color: AppColors.white, fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // --- Theme Strip ----------------------------------------------------------
  Widget _buildThemeStrip() {
    return SizedBox(
      height: 34,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _themes.length,
        itemBuilder: (_, i) {
          final t = _themes[i];
          final sel = _selectedTheme == i;
          return GestureDetector(
            onTap: () => setState(() => _selectedTheme = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: sel
                    ? (t['accent'] as Color).withValues(alpha: 0.2)
                    : Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: sel ? (t['accent'] as Color) : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Text(
                t['label'] as String,
                style: TextStyle(
                  color: sel ? (t['accent'] as Color) : AppColors.grey,
                  fontSize: 11,
                  fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Host Row -------------------------------------------------------------
  Widget _buildHostRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Crown seat 1 (host)
          _CrownSeat(
            user: MockData.users[0],
            isSpeaking: true,
            pulseAnim: _pulseAnim,
            themeAccent: _themeAccent,
            label: 'HOST',
          ),
          const SizedBox(width: 24),
          // Crown seat 2 (co-host)
          _CrownSeat(
            user: MockData.users[1],
            isSpeaking: false,
            pulseAnim: _pulseAnim,
            themeAccent: _themeAccent,
            label: 'CO-HOST',
          ),
        ],
      ),
    );
  }

  // --- Seat Grid ------------------------------------------------------------
  Widget _buildSeatGrid() {
    return Obx(() {
      final maxSeats = _partyCtrl.maxSeats.value;
      final cols = maxSeats >= 20 ? 5 : 4;
      final seats = _partyCtrl.seats;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            childAspectRatio: 0.78,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: maxSeats,
          itemBuilder: (_, i) => _PartySeatTile(
            seatIndex: i,
            seat: seats[i],
            speakAnim: _speakAnim,
            themeAccent: _themeAccent,
            onTap: () => _partyCtrl.onSeatTap(i),
            onLongPress: () => _partyCtrl.showSeatOptions(i),
          ),
        ),
      );
    });
  }

  // --- Contribution Podium --------------------------------------------------
  Widget _buildContributionPodium() {
    final top3 = _liveCtrl.topContributors.take(3).toList();
    if (top3.isEmpty) {
      // Show mock data
      final mock = [
        {
          'name': 'Luna Star',
          'avatar': 'https://i.pravatar.cc/150?img=5',
          'coins': 45000,
        },
        {
          'name': 'Alex Gamer',
          'avatar': 'https://i.pravatar.cc/150?img=8',
          'coins': 28000,
        },
        {
          'name': 'Sofia',
          'avatar': 'https://i.pravatar.cc/150?img=9',
          'coins': 15000,
        },
      ];
      return _PodiumWidget(contributors: mock, themeAccent: _themeAccent);
    }
    final data = top3
        .map(
          (c) => {
            'name': c['name'] as String,
            'avatar': c['avatar'] as String,
            'coins': c['coins'] as int,
          },
        )
        .toList();
    return _PodiumWidget(contributors: data, themeAccent: _themeAccent);
  }

  // --- Room Stats -----------------------------------------------------------
  Widget _buildRoomStats() {
    return Obx(
      () => Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            _StatChip(
              icon: Icons.remove_red_eye_rounded,
              value: _fmtNum(
                _partyCtrl.viewerCount.value > 0
                    ? _partyCtrl.viewerCount.value
                    : 3200,
              ),
              label: 'Viewers',
              color: AppColors.info,
            ),
            _StatChip(
              icon: Icons.card_giftcard_rounded,
              value: _fmtNum(
                _liveCtrl.sessionGiftsReceived.value > 0
                    ? _liveCtrl.sessionGiftsReceived.value
                    : 1240,
              ),
              label: 'Gifts',
              color: AppColors.giftPink,
            ),
            _StatChip(
              icon: Icons.monetization_on_rounded,
              value: _fmtNum(
                _liveCtrl.sessionCoinsEarned.value > 0
                    ? _liveCtrl.sessionCoinsEarned.value
                    : 89000,
              ),
              label: 'Coins',
              color: AppColors.coinGold,
            ),
            _StatChip(
              icon: Icons.access_time_rounded,
              value: '${_liveCtrl.sessionDurationSeconds.value ~/ 60}m',
              label: 'Duration',
              color: AppColors.success,
            ),
          ],
        ),
      ),
    );
  }

  // --- Comments Section -----------------------------------------------------
  Widget _buildCommentsSection() {
    return Obx(() {
      final comments = _partyCtrl.comments;
      return SizedBox(
        height: 110,
        child: ListView.builder(
          controller: _scrollCtrl,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: comments.length,
          itemBuilder: (_, i) {
            final c = comments[i];
            return _CommentRow(
              userName: c['userName'] as String? ?? '',
              text: c['text'] as String? ?? '',
              isVip: c['isVip'] as bool? ?? false,
            );
          },
        ),
      );
    });
  }

  // --- Bottom Bar -----------------------------------------------------------
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.85)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          // Comment input
          Expanded(
            child: GestureDetector(
              onTap: _showCommentInput,
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(19),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.15)),
                ),
                alignment: Alignment.centerLeft,
                child: const Row(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: AppColors.grey,
                      size: 14,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Say something...',
                      style: TextStyle(color: AppColors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Emoji
          _BBtn(
            icon: Icons.emoji_emotions_outlined,
            color: AppColors.coinGold,
            onTap: _showCommentInput,
          ),
          const SizedBox(width: 4),
          // Gift (pink gradient)
          _BBtn(
            icon: Icons.card_giftcard_rounded,
            color: Colors.white,
            onTap: () => setState(() => _showGiftPanel = !_showGiftPanel),
            isPink: true,
          ),
          const SizedBox(width: 4),
          // Mic
          _BBtn(
            icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
            color: _isMuted ? AppColors.error : AppColors.white,
            onTap: () {
              setState(() => _isMuted = !_isMuted);
              _liveCtrl.toggleMute();
            },
          ),
          const SizedBox(width: 4),
          // Camera
          _BBtn(
            icon: _isCameraOff
                ? Icons.videocam_off_rounded
                : Icons.videocam_rounded,
            color: _isCameraOff ? AppColors.error : AppColors.white,
            onTap: () {
              setState(() => _isCameraOff = !_isCameraOff);
              _liveCtrl.toggleCamera();
            },
          ),
          const SizedBox(width: 4),
          // Raise hand
          _BBtn(
            icon: Icons.back_hand_rounded,
            color: _handRaised ? _themeAccent : AppColors.white,
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _handRaised = !_handRaised);
              if (_handRaised) {
                Get.snackbar(
                  '? Hand Raised',
                  'Waiting for host to invite you',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: _themeAccent.withValues(alpha: 0.9),
                  colorText: AppColors.white,
                );
              }
            },
          ),
          const SizedBox(width: 4),
          // More
          _BBtn(
            icon: Icons.more_horiz_rounded,
            color: AppColors.grey,
            onTap: _showMoreOptions,
          ),
        ],
      ),
    );
  }

  // --- Dialogs & Sheets -----------------------------------------------------
  void _showCommentInput() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CommentInputSheet(
        onSend: (text) {
          if (text.trim().isNotEmpty) _partyCtrl.sendComment(text.trim());
        },
      ),
    );
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _MoreOptionsSheet(
        onViewers: () {
          Get.back();
          _showViewersList();
        },
        onContribution: () {
          Get.back();
          _showContributionBoard();
        },
        onTasks: () {
          Get.back();
          _showTasksPanel();
        },
        onLuckyBag: () {
          Get.back();
          _showLuckyBagDialog();
        },
        onRecord: () {
          setState(() => _isRecording = !_isRecording);
          Get.back();
        },
        onShare: () {
          Get.back();
          _partyCtrl.shareRoom();
        },
        onPk: () {
          Get.back();
          _showPkDialog();
        },
        onGames: () {
          Get.back();
          Get.toNamed(AppRoutes.gamesLobby);
        },
      ),
    );
  }

  void _showRoomSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _RoomSettingsSheet(partyCtrl: _partyCtrl),
    );
  }

  void _showViewersList() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ViewersSheet(users: MockData.users),
    );
  }

  void _showContributionBoard() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _ContributionSheet(),
    );
  }

  void _showTasksPanel() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _TasksSheet(tasks: _liveCtrl.liveTasks),
    );
  }

  void _showLuckyBagDialog() {
    showDialog(
      context: context,
      builder: (_) => _LuckyBagDialog(
        onDrop: (coins, count) {
          Get.back();
          _liveCtrl.dropLuckyBag(totalCoins: coins, count: count);
          Get.snackbar(
            '🎁 Lucky Bag Dropped!',
            'Viewers can grab coins!',
            backgroundColor: AppColors.coinGold.withValues(alpha: 0.9),
            colorText: Colors.black,
          );
        },
      ),
    );
  }

  void _showPkDialog() {
    showDialog(
      context: context,
      builder: (_) => _PkDialog(
        onChallenge: (name) {
          Get.back();
          _liveCtrl.startPkBattle('opp_001', name);
          Get.snackbar(
            '⚔️ PK Sent!',
            'Waiting for $name to accept',
            backgroundColor: const Color(0xFF6A11CB).withValues(alpha: 0.9),
            colorText: AppColors.white,
          );
        },
      ),
    );
  }

  void _showLeaveDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Leave Room?',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Are you sure you want to leave this party room?',
          style: TextStyle(color: AppColors.grey),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Stay')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }

  String _fmtNum(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Crown Seat (host/co-host) ------------------------------------------------
class _CrownSeat extends StatelessWidget {
  final UserModel user;
  final bool isSpeaking;
  final Animation<double> pulseAnim;
  final Color themeAccent;
  final String label;
  const _CrownSeat({
    required this.user,
    required this.isSpeaking,
    required this.pulseAnim,
    required this.themeAccent,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: pulseAnim,
          builder: (_, child) => Stack(
            alignment: Alignment.center,
            children: [
              if (isSpeaking)
                Transform.scale(
                  scale: pulseAnim.value,
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.online.withValues(alpha: 0.4),
                        width: 3,
                      ),
                    ),
                  ),
                ),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [themeAccent, themeAccent.withValues(alpha: 0.6)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: themeAccent.withValues(alpha: 0.4),
                      blurRadius: 14,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(3),
                child: ClipOval(
                  child: UserAvatar(url: user.avatar, size: 66),
                ),
              ),
              Positioned(
                top: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: Colors.black,
                        size: 9,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 7,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          user.displayName,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                'Lv.${user.level}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (user.vipLevel > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  'VIP${user.vipLevel}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// --- Party Seat Tile ----------------------------------------------------------
class _PartySeatTile extends StatelessWidget {
  final int seatIndex;
  final Map<String, dynamic> seat;
  final Animation<double> speakAnim;
  final Color themeAccent;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  const _PartySeatTile({
    required this.seatIndex,
    required this.seat,
    required this.speakAnim,
    required this.themeAccent,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final user = seat['user'];
    final isCrown = seat['isCrownSeat'] == true;
    final isMuted = seat['isMuted'] == true;
    final isSpeaking = seat['isSpeaking'] == true;
    final isLocked = seat['isLocked'] == true;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedBuilder(
        animation: speakAnim,
        builder: (_, child) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isCrown
                ? AppColors.vipGold.withValues(alpha: 0.08)
                : isSpeaking
                    ? AppColors.online.withValues(alpha: 0.07)
                    : Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSpeaking
                  ? AppColors.online.withValues(alpha: speakAnim.value)
                  : isCrown
                      ? AppColors.vipGold.withValues(alpha: 0.4)
                      : AppColors.border,
              width: isSpeaking ? 1.5 : 1,
            ),
          ),
          child: child,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Crown icon for empty crown seats
            if (isCrown && user == null)
              const Padding(
                padding: EdgeInsets.only(bottom: 2),
                child: Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.vipGold,
                  size: 12,
                ),
              ),

            // Avatar area
            Stack(
              alignment: Alignment.center,
              children: [
                // Speaking ring
                if (isSpeaking)
                  AnimatedBuilder(
                    animation: speakAnim,
                    builder: (_, __) => Container(
                      width: 46 * speakAnim.value,
                      height: 46 * speakAnim.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.online
                              .withValues(alpha: speakAnim.value * 0.7),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                // Avatar or empty
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: user != null
                        ? null
                        : Colors.white.withValues(alpha: 0.06),
                    border: Border.all(
                      color: user != null
                          ? (isSpeaking
                              ? AppColors.online
                              : (isCrown
                                  ? AppColors.vipGold
                                  : AppColors.border))
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: user != null
                      ? ClipOval(
                          child: UserAvatar(
                            url: (user as UserModel).avatar,
                            size: 40,
                          ),
                        )
                      : Icon(
                          isLocked ? Icons.lock_rounded : Icons.add_rounded,
                          color: isLocked
                              ? AppColors.error.withValues(alpha: 0.6)
                              : AppColors.grey,
                          size: 18,
                        ),
                ),
                // Mute badge
                if (isMuted && user != null)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mic_off_rounded,
                        color: Colors.white,
                        size: 8,
                      ),
                    ),
                  ),
                // VIP badge
                if (user != null && (user as UserModel).vipLevel > 0)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 2, vertical: 1),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        'V${(user).vipLevel}',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 6,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            // Name
            Text(
              user != null
                  ? ((user as UserModel).displayName).split(' ').first
                  : isLocked
                      ? 'Locked'
                      : '${seatIndex + 1}',
              style: TextStyle(
                color: user != null ? AppColors.white : AppColors.grey,
                fontSize: 9,
                fontWeight: user != null ? FontWeight.w600 : FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            // Level badge
            if (user != null)
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Lv.${(user as UserModel).level}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 7,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --- Podium Widget ------------------------------------------------------------
class _PodiumWidget extends StatelessWidget {
  final List<Map<String, dynamic>> contributors;
  final Color themeAccent;
  const _PodiumWidget({required this.contributors, required this.themeAccent});

  @override
  Widget build(BuildContext context) {
    if (contributors.isEmpty) return const SizedBox();
    final ordered = contributors.length >= 3
        ? [contributors[1], contributors[0], contributors[2]]
        : contributors;
    final heights = [70.0, 90.0, 55.0];
    final medals = ['🥈', '🥇', '🥉'];
    final podiumColors = [
      AppColors.rankSilver,
      AppColors.rankGold,
      AppColors.rankBronze,
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                color: AppColors.coinGold,
                size: 16,
              ),
              const SizedBox(width: 6),
              const Text(
                'Top Gifters',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Get.bottomSheet(
                  const _ContributionSheet(),
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                ),
                child: const Text(
                  'View All ?',
                  style: TextStyle(color: AppColors.primary, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(ordered.length.clamp(0, 3), (i) {
              final c = ordered[i];
              return Expanded(
                child: Column(
                  children: [
                    Text(medals[i], style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 4),
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(c['avatar'] as String),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (c['name'] as String).split(' ').first,
                      style:
                          const TextStyle(color: AppColors.white, fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: heights[i],
                      decoration: BoxDecoration(
                        color: podiumColors[i].withValues(alpha: 0.2),
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6)),
                        border: Border.all(
                          color: podiumColors[i].withValues(alpha: 0.5),
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.monetization_on_rounded,
                              color: AppColors.coinGold,
                              size: 12,
                            ),
                            Text(
                              _fmtNum(c['coins'] as int),
                              style: TextStyle(
                                color: podiumColors[i],
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  String _fmtNum(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Stat Chip ----------------------------------------------------------------
class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _StatChip({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(label,
              style: const TextStyle(color: AppColors.grey, fontSize: 9)),
        ],
      ),
    );
  }
}

// --- Comment Row --------------------------------------------------------------
class _CommentRow extends StatelessWidget {
  final String userName;
  final String text;
  final bool isVip;
  const _CommentRow({
    required this.userName,
    required this.text,
    required this.isVip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            if (isVip)
              const WidgetSpan(
                child: Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.workspace_premium_rounded,
                    color: AppColors.vipGold,
                    size: 11,
                  ),
                ),
              ),
            TextSpan(
              text: '$userName  ',
              style: TextStyle(
                color: isVip ? AppColors.vipGold : AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(
              text: text,
              style: const TextStyle(color: AppColors.white, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Gift Anim Overlay --------------------------------------------------------
class _GiftAnimOverlay extends StatefulWidget {
  final String giftName;
  final String userName;
  const _GiftAnimOverlay({required this.giftName, required this.userName});
  @override
  State<_GiftAnimOverlay> createState() => _GiftAnimOverlayState();
}

class _GiftAnimOverlayState extends State<_GiftAnimOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _slide = Tween<Offset>(begin: const Offset(-1.5, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 170,
      left: 0,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _fade,
          child: Container(
            margin: const EdgeInsets.only(left: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF4D8D), Color(0xFFFF8C42)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🎉', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.userName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'sent ${widget.giftName}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- Entry Banner -------------------------------------------------------------
class _EntryBanner extends StatelessWidget {
  final UserModel user;
  const _EntryBanner({required this.user});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6A11CB).withValues(alpha: 0.5),
              blurRadius: 16,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            UserAvatar(url: user.avatar, size: 30),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '${user.displayName} joined the party 🎉',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Gift Banner Widget -------------------------------------------------------
class _GiftBannerWidget extends StatelessWidget {
  final String text;
  const _GiftBannerWidget({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
        border: Border.all(color: AppColors.giftPink.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎁', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(color: AppColors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// --- Recording Badge ----------------------------------------------------------
class _RecordingBadge extends StatelessWidget {
  const _RecordingBadge();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.fiber_manual_record, color: Colors.white, size: 10),
            SizedBox(width: 4),
            Text(
              'REC',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Network Bars -------------------------------------------------------------
class _NetworkBars extends StatelessWidget {
  final int quality;
  const _NetworkBars({required this.quality});

  Color _color(int bar) {
    if (quality < bar) return AppColors.border;
    if (quality == 1) return AppColors.error;
    if (quality == 2) return AppColors.warning;
    if (quality == 3) return AppColors.success;
    return AppColors.info;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(
        4,
        (i) => Container(
          width: 4,
          height: 4.0 + i * 3,
          margin: const EdgeInsets.only(right: 2),
          decoration: BoxDecoration(
            color: _color(i + 1),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ),
    );
  }
}

// --- Comment Input Sheet ------------------------------------------------------
class _CommentInputSheet extends StatefulWidget {
  final Function(String) onSend;
  const _CommentInputSheet({required this.onSend});
  @override
  State<_CommentInputSheet> createState() => _CommentInputSheetState();
}

class _CommentInputSheetState extends State<_CommentInputSheet> {
  final _ctrl = TextEditingController();
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                style: const TextStyle(color: AppColors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Say something...',
                  hintStyle: const TextStyle(color: AppColors.grey),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                widget.onSend(_ctrl.text);
                Get.back();
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- More Options Sheet -------------------------------------------------------
class _MoreOptionsSheet extends StatelessWidget {
  final VoidCallback onViewers,
      onContribution,
      onTasks,
      onLuckyBag,
      onRecord,
      onShare,
      onPk,
      onGames;
  const _MoreOptionsSheet({
    required this.onViewers,
    required this.onContribution,
    required this.onTasks,
    required this.onLuckyBag,
    required this.onRecord,
    required this.onShare,
    required this.onPk,
    required this.onGames,
  });

  @override
  Widget build(BuildContext context) {
    final opts = [
      {
        'icon': Icons.people_rounded,
        'label': 'Viewers',
        'color': AppColors.info,
        'onTap': onViewers,
      },
      {
        'icon': Icons.emoji_events_rounded,
        'label': 'Top Gifters',
        'color': AppColors.coinGold,
        'onTap': onContribution,
      },
      {
        'icon': Icons.task_alt_rounded,
        'label': 'Tasks',
        'color': AppColors.success,
        'onTap': onTasks,
      },
      {
        'icon': Icons.card_giftcard_rounded,
        'label': 'Lucky Bag',
        'color': AppColors.giftPink,
        'onTap': onLuckyBag,
      },
      {
        'icon': Icons.fiber_manual_record,
        'label': 'Record',
        'color': AppColors.error,
        'onTap': onRecord,
      },
      {
        'icon': Icons.share_rounded,
        'label': 'Share',
        'color': AppColors.success,
        'onTap': onShare,
      },
      {
        'icon': Icons.sports_kabaddi_rounded,
        'label': 'PK Battle',
        'color': const Color(0xFF6A11CB),
        'onTap': onPk,
      },
      {
        'icon': Icons.sports_esports_rounded,
        'label': 'Games',
        'color': AppColors.warning,
        'onTap': onGames,
      },
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.9,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: opts.length,
            itemBuilder: (_, i) {
              final o = opts[i];
              return GestureDetector(
                onTap: o['onTap'] as VoidCallback,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: (o['color'] as Color).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        o['icon'] as IconData,
                        color: o['color'] as Color,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      o['label'] as String,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// --- Room Settings Sheet ------------------------------------------------------
class _RoomSettingsSheet extends StatefulWidget {
  final PartyRoomController partyCtrl;
  const _RoomSettingsSheet({required this.partyCtrl});
  @override
  State<_RoomSettingsSheet> createState() => _RoomSettingsSheetState();
}

class _RoomSettingsSheetState extends State<_RoomSettingsSheet> {
  bool _isPrivate = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Room Settings',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Private Room',
                style: TextStyle(color: AppColors.white, fontSize: 14),
              ),
              Switch(
                value: _isPrivate,
                onChanged: (v) => setState(() => _isPrivate = v),
                activeThumbColor: AppColors.primary,
              ),
            ],
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.people_rounded, color: AppColors.primary),
            title: const Text('Max Seats',
                style: TextStyle(color: AppColors.white)),
            trailing: Obx(
              () => Text(
                '${widget.partyCtrl.maxSeats.value}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            onTap: () => widget.partyCtrl.showMoreOptions(),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading:
                const Icon(Icons.music_note_rounded, color: Color(0xFF2575FC)),
            title: const Text(
              'Background Music',
              style: TextStyle(color: AppColors.white),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.grey,
              size: 14,
            ),
            onTap: () {
              Get.back();
              Get.snackbar(
                'Background Music',
                'Music selection coming in next update',
                backgroundColor: AppColors.surface,
                colorText: AppColors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading:
                const Icon(Icons.palette_rounded, color: Color(0xFF9C27B0)),
            title: const Text(
              'Room Theme',
              style: TextStyle(color: AppColors.white),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.grey,
              size: 14,
            ),
            onTap: () {
              Get.back();
              Get.toNamed(AppRoutes.roomThemes);
            },
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              Get.back();
              Get.snackbar(
                'Saved',
                'Settings updated',
                backgroundColor: AppColors.success,
                colorText: AppColors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Save',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Viewers Sheet ------------------------------------------------------------
class _ViewersSheet extends StatelessWidget {
  final List<dynamic> users;
  const _ViewersSheet({required this.users});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.people_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Viewers (${users.length})',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.grey,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: ctrl,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: users.length,
                itemBuilder: (_, i) {
                  final u = users[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: UserAvatar(
                      url: u.avatar as String,
                      size: 42,
                      isOnline: u.isOnline as bool,
                    ),
                    title: Text(
                      u.displayName as String,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      'Lv.${u.level}',
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 11),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Follow',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Contribution Sheet -------------------------------------------------------
class _ContributionSheet extends StatelessWidget {
  const _ContributionSheet();

  static const _data = [
    {
      'name': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'coins': 45000,
      'rank': 1,
    },
    {
      'name': 'Alex Gamer',
      'avatar': 'https://i.pravatar.cc/150?img=8',
      'coins': 28000,
      'rank': 2,
    },
    {
      'name': 'Sofia',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'coins': 15000,
      'rank': 3,
    },
    {
      'name': 'Kai',
      'avatar': 'https://i.pravatar.cc/150?img=12',
      'coins': 8000,
      'rank': 4,
    },
    {
      'name': 'Demo User',
      'avatar': 'https://i.pravatar.cc/150?img=1',
      'coins': 3200,
      'rank': 5,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.coinGold,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Top Gifters',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.grey,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: ctrl,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _data.length,
                itemBuilder: (_, i) {
                  final c = _data[i];
                  final medals = ['🥇', '🥈', '🥉'];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          i < 3 ? medals[i] : '${c['rank']}',
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(width: 10),
                        CircleAvatar(
                          radius: 18,
                          backgroundImage: NetworkImage(c['avatar'] as String),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            c['name'] as String,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.monetization_on_rounded,
                              color: AppColors.coinGold,
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${c['coins']}',
                              style: const TextStyle(
                                color: AppColors.coinGold,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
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
    );
  }
}

// --- Tasks Sheet --------------------------------------------------------------
class _TasksSheet extends StatelessWidget {
  final List<Map<String, dynamic>> tasks;
  const _TasksSheet({required this.tasks});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      maxChildSize: 0.85,
      minChildSize: 0.4,
      expand: false,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.task_alt_rounded,
                    color: AppColors.success,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Room Tasks',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.grey,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(
                () => ListView.builder(
                  controller: ctrl,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: tasks.length,
                  itemBuilder: (_, i) {
                    final t = tasks[i];
                    final current = t['current'] as int;
                    final target = t['target'] as int;
                    final claimed = t['claimed'] == true;
                    final done = current >= target;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: done && !claimed
                              ? AppColors.success
                              : AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  t['title'] as String,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.monetization_on_rounded,
                                    color: AppColors.coinGold,
                                    size: 12,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    t['reward'] as String,
                                    style: const TextStyle(
                                      color: AppColors.coinGold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 8),
                              if (claimed)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.border,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Claimed',
                                    style: TextStyle(
                                      color: AppColors.grey,
                                      fontSize: 11,
                                    ),
                                  ),
                                )
                              else if (done)
                                GestureDetector(
                                  onTap: () =>
                                      Get.find<LiveController>().claimTask(i),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.primaryGradient,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Claim',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Text(
                                  '$current/$target',
                                  style: const TextStyle(
                                    color: AppColors.grey,
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (current / target).clamp(0.0, 1.0),
                              backgroundColor: AppColors.border,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                claimed
                                    ? AppColors.grey
                                    : done
                                        ? AppColors.success
                                        : AppColors.primary,
                              ),
                              minHeight: 5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Lucky Bag Dialog ---------------------------------------------------------
class _LuckyBagDialog extends StatefulWidget {
  final Function(int coins, int count) onDrop;
  const _LuckyBagDialog({required this.onDrop});
  @override
  State<_LuckyBagDialog> createState() => _LuckyBagDialogState();
}

class _LuckyBagDialogState extends State<_LuckyBagDialog> {
  int _coins = 100;
  int _count = 5;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎁', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            const Text(
              'Drop Lucky Bag',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Viewers can grab coins from your lucky bag!',
              style: TextStyle(color: AppColors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Text('Coins:', style: TextStyle(color: AppColors.white)),
                const Spacer(),
                ...[50, 100, 500, 1000].map((c) {
                  final sel = _coins == c;
                  return GestureDetector(
                    onTap: () => setState(() => _coins = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: sel ? AppColors.goldGradient : null,
                        color: sel ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: sel ? Colors.transparent : AppColors.border,
                        ),
                      ),
                      child: Text(
                        '$c',
                        style: TextStyle(
                          color: sel ? Colors.black : AppColors.grey,
                          fontSize: 12,
                          fontWeight: sel ? FontWeight.w800 : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Count:', style: TextStyle(color: AppColors.white)),
                const Spacer(),
                ...[3, 5, 10, 20].map((c) {
                  final sel = _count == c;
                  return GestureDetector(
                    onTap: () => setState(() => _count = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: sel ? AppColors.primaryGradient : null,
                        color: sel ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: sel ? Colors.transparent : AppColors.border,
                        ),
                      ),
                      child: Text(
                        '$c',
                        style: TextStyle(
                          color: sel ? Colors.white : AppColors.grey,
                          fontSize: 12,
                          fontWeight: sel ? FontWeight.w800 : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: AppColors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: () => widget.onDrop(_coins, _count),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Drop! 🎁',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- PK Dialog ----------------------------------------------------------------
class _PkDialog extends StatefulWidget {
  final Function(String) onChallenge;
  const _PkDialog({required this.onChallenge});
  @override
  State<_PkDialog> createState() => _PkDialogState();
}

class _PkDialogState extends State<_PkDialog> {
  int _selected = 0;

  static const _opponents = [
    {
      'name': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'level': 28,
    },
    {
      'name': 'Sofia 🌸',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'level': 35,
    },
    {
      'name': 'Kai 🎮',
      'avatar': 'https://i.pravatar.cc/150?img=12',
      'level': 30,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                gradient: AppColors.pkGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.sports_kabaddi_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'PK Challenge',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Challenge another host to a gift battle!',
              style: TextStyle(color: AppColors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ..._opponents.asMap().entries.map((e) {
              final i = e.key;
              final opp = e.value;
              final sel = _selected == i;
              return GestureDetector(
                onTap: () => setState(() => _selected = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: sel
                        ? const Color(0xFF6A11CB).withValues(alpha: 0.2)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: sel ? const Color(0xFF6A11CB) : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundImage: NetworkImage(opp['avatar'] as String),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opp['name'] as String,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'Level ${opp['level']}',
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (sel)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF6A11CB),
                          size: 20,
                        ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: AppColors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.pkGradient,
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    child: ElevatedButton(
                      onPressed: () => widget
                          .onChallenge(_opponents[_selected]['name'] as String),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        '⚔️ Challenge',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- Top Bar Button -----------------------------------------------------------
class _TBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _TBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.white, size: 17),
      ),
    );
  }
}

// --- Bottom Bar Button --------------------------------------------------------
class _BBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isPink;
  const _BBtn({
    required this.icon,
    required this.color,
    required this.onTap,
    this.isPink = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          gradient: isPink ? AppColors.primaryGradient : null,
          color: isPink ? null : Colors.white.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: isPink ? Colors.white : color, size: 17),
      ),
    );
  }
}
