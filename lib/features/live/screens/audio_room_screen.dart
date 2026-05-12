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

// --- Audio Room Screen --------------------------------------------------------

class AudioRoomScreen extends StatefulWidget {
  const AudioRoomScreen({super.key});

  @override
  State<AudioRoomScreen> createState() => _AudioRoomScreenState();
}

class _AudioRoomScreenState extends State<AudioRoomScreen>
    with TickerProviderStateMixin {
  late LiveController _ctrl;
  final _commentCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  // Local state
  bool _isMuted = false;
  bool _showGiftPanel = false;
  bool _showEntryBanner = true;
  int _seatLayoutMode = 12; // 8, 12, 16
  int _selectedTheme = 0;
  bool _handRaised = false;

  // Animations
  late AnimationController _pulseCtrl;
  late AnimationController _entryBannerCtrl;
  late AnimationController _speakCtrl;
  late Animation<double> _pulseAnim;
  late Animation<Offset> _entrySlide;
  late Animation<double> _speakAnim;

  // Mock seat data
  late List<Map<String, dynamic>> _seats;

  // Mock comments
  final List<Map<String, dynamic>> _comments = [
    {
      'userName': 'Luna Star',
      'userAvatar': 'https://i.pravatar.cc/150?img=5',
      'text': 'Amazing room! ??',
      'isVip': true,
    },
    {
      'userName': 'Alex Gamer ??',
      'userAvatar': 'https://i.pravatar.cc/150?img=8',
      'text': "Let's go! ??",
      'isVip': false,
    },
    {
      'userName': 'Sofia ??',
      'userAvatar': 'https://i.pravatar.cc/150?img=9',
      'text': 'Love this vibe ??',
      'isVip': true,
    },
    {
      'userName': 'Kai ??',
      'userAvatar': 'https://i.pravatar.cc/150?img=12',
      'text': 'Great music choice ??',
      'isVip': false,
    },
  ];

  static const _themes = [
    {'label': '?? Night', 'color': Color(0xFF1A1A2E)},
    {'label': '?? Sakura', 'color': Color(0xFF2D1B2E)},
    {'label': '?? Ocean', 'color': Color(0xFF0D1B2A)},
    {'label': '?? Fire', 'color': Color(0xFF2A0D0D)},
    {'label': '?? Forest', 'color': Color(0xFF0D2A1A)},
    {'label': '? Galaxy', 'color': Color(0xFF0D0D2A)},
    {'label': '?? Neon', 'color': Color(0xFF1A0D2A)},
  ];

  static const _bgMusicTracks = [
    '?? Lo-Fi Chill',
    '?? Acoustic Vibes',
    '?? Piano Dreams',
    '?? Jazz Night',
    '?? Beats Only',
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<LiveController>();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _initSeats();
    _initAnimations();
    // Hide entry banner after 3s
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _entryBannerCtrl.reverse().then((_) {
          if (mounted) setState(() => _showEntryBanner = false);
        });
      }
    });
  }

  void _initSeats() {
    _seats = [
      // Seat 0 = host (handled separately)
      // Guest seats 1-15
      {
        'user': MockData.users[1],
        'isMuted': false,
        'isSpeaking': true,
        'isLocked': false,
        'seatNum': 1,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 2,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': true,
        'seatNum': 3,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 4,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 5,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 6,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 7,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 8,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 9,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 10,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 11,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 12,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 13,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 14,
      },
      {
        'user': null,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
        'seatNum': 15,
      },
    ];
  }

  void _initAnimations() {
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.18).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _entryBannerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _entrySlide = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryBannerCtrl, curve: Curves.easeOut));

    _speakCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _speakAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _speakCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _pulseCtrl.dispose();
    _entryBannerCtrl.dispose();
    _speakCtrl.dispose();
    _commentCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  int get _visibleSeatCount {
    switch (_seatLayoutMode) {
      case 8:
        return 7;
      case 16:
        return 15;
      default:
        return 11;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _themes[_selectedTheme]['color'] as Color;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // -- Gradient background ------------------------------------------
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  bgColor,
                  const Color(0xFF0D0D1A),
                  AppColors.background,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // -- Decorative circles -------------------------------------------
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -80,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6A11CB).withValues(alpha: 0.05),
              ),
            ),
          ),

          // -- Main content -------------------------------------------------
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
                        _buildHostSeat(),
                        const SizedBox(height: 12),
                        _buildSeatLayoutToggle(),
                        const SizedBox(height: 8),
                        _buildGuestSeatsGrid(),
                        const SizedBox(height: 8),
                        _buildContributionBoard(),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
                _buildCommentsOverlay(),
                if (_showGiftPanel)
                  GiftPanel(
                    onGiftSelected: (gift) {
                      _ctrl.sendGift(gift);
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

          // -- Gift animation overlay ---------------------------------------
          Obx(() {
            if (_ctrl.giftAnimations.isEmpty) return const SizedBox.shrink();
            final gift = _ctrl.giftAnimations.first;
            return _GiftAnimationOverlay(
              giftName: gift.name,
              userName: 'Viewer',
            );
          }),

          // -- Entry banner -------------------------------------------------
          if (_showEntryBanner)
            Positioned(
              top: MediaQuery.of(context).padding.top + 56,
              left: 0,
              right: 0,
              child: SlideTransition(
                position: _entrySlide,
                child: _EntryBanner(user: MockData.currentUser),
              ),
            ),

          // -- PK button (host only) ----------------------------------------
          Positioned(
            top: MediaQuery.of(context).padding.top + 56,
            right: 12,
            child: _PkChallengeButton(
              onTap: () => _showPkDialog(),
            ),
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
          // Back button
          _TopBarBtn(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Get.back(),
          ),
          const SizedBox(width: 8),

          // Room name + listener count
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.headphones_rounded,
                    color: AppColors.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Chill Audio Room ??',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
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
                          '${_ctrl.viewerCount.value > 0 ? _ctrl.viewerCount.value : 1240}',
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

          // Share
          _TopBarBtn(
            icon: Icons.share_rounded,
            onTap: () {
              HapticFeedback.lightImpact();
              Get.snackbar(
                '?? Copied!',
                'Room link copied',
                backgroundColor: AppColors.success,
                colorText: AppColors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
          const SizedBox(width: 6),

          // Settings
          _TopBarBtn(
            icon: Icons.settings_rounded,
            onTap: () => _showRoomSettings(),
          ),
          const SizedBox(width: 6),

          // Room info
          _TopBarBtn(
            icon: Icons.info_outline_rounded,
            onTap: () => _showRoomInfo(),
          ),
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
        color: AppColors.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.campaign_rounded,
            color: AppColors.primary,
            size: 14,
          ),
          const SizedBox(width: 6),
          const Expanded(
            child: Text(
              '?? Welcome! Send gifts to support the host. Lucky bag drops every hour!',
              style: TextStyle(color: AppColors.white, fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () {},
            child: const Icon(
              Icons.close_rounded,
              color: AppColors.grey,
              size: 14,
            ),
          ),
        ],
      ),
    );
  }

  // --- Theme Strip ----------------------------------------------------------

  Widget _buildThemeStrip() {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _themes.length,
        itemBuilder: (_, i) {
          final theme = _themes[i];
          final selected = _selectedTheme == i;
          return GestureDetector(
            onTap: () => setState(() => _selectedTheme = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Text(
                theme['label'] as String,
                style: TextStyle(
                  color: selected ? AppColors.primary : AppColors.grey,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Host Seat ------------------------------------------------------------

  Widget _buildHostSeat() {
    final host = MockData.users[0];
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  // Outer pulse ring
                  Transform.scale(
                    scale: _pulseAnim.value,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.online.withValues(alpha: 0.4),
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                  // Inner pulse ring
                  Transform.scale(
                    scale: (_pulseAnim.value - 1) * 0.5 + 1,
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.online.withValues(alpha: 0.6),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  // VIP frame + avatar
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.vipGold.withValues(alpha: 0.5),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(3),
                    child: ClipOval(
                      child: UserAvatar(url: host.avatar, size: 70),
                    ),
                  ),
                  // Crown badge
                  Positioned(
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.coinGold.withValues(alpha: 0.5),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.workspace_premium_rounded,
                            color: Colors.black,
                            size: 10,
                          ),
                          SizedBox(width: 2),
                          Text(
                            'HOST',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          // Host name
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'VIP${host.vipLevel}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                host.displayName,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Lv.${host.level}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${_fmtNum(host.followers)} followers',
            style: const TextStyle(color: AppColors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // --- Seat Layout Toggle ---------------------------------------------------

  Widget _buildSeatLayoutToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [8, 12, 16].map((mode) {
        final selected = _seatLayoutMode == mode;
        return GestureDetector(
          onTap: () => setState(() => _seatLayoutMode = mode),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              gradient: selected ? AppColors.primaryGradient : null,
              color: selected ? null : AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? Colors.transparent : AppColors.border,
              ),
            ),
            child: Text(
              '$mode Seats',
              style: TextStyle(
                color: selected ? AppColors.white : AppColors.grey,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // --- Guest Seats Grid -----------------------------------------------------

  Widget _buildGuestSeatsGrid() {
    final count = _visibleSeatCount;
    final seats = _seats.take(count).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 0.82,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: seats.length,
        itemBuilder: (_, i) {
          final seat = seats[i];
          return _GuestSeatCard(
            seat: seat,
            speakAnim: _speakAnim,
            onTap: () => _onSeatTap(i, seat),
            onLongPress: () => _onSeatLongPress(i, seat),
          );
        },
      ),
    );
  }

  // --- Contribution Board ---------------------------------------------------

  Widget _buildContributionBoard() {
    final contributors = [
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
        'name': 'Sofia ??',
        'avatar': 'https://i.pravatar.cc/150?img=9',
        'coins': 15000,
        'rank': 3,
      },
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.emoji_events_rounded,
                color: AppColors.coinGold,
                size: 16,
              ),
              SizedBox(width: 6),
              Text(
                'Top Gifters',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: contributors.map((c) {
              final rank = c['rank'] as int;
              final medals = ['??', '??', '??'];
              return Expanded(
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundImage:
                                NetworkImage(c['avatar'] as String),
                          ),
                        ),
                        Text(
                          medals[rank - 1],
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (c['name'] as String).split(' ').first,
                      style:
                          const TextStyle(color: AppColors.white, fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          color: AppColors.coinGold,
                          size: 10,
                        ),
                        Text(
                          _fmtNum(c['coins'] as int),
                          style: const TextStyle(
                            color: AppColors.coinGold,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- Comments Overlay -----------------------------------------------------

  Widget _buildCommentsOverlay() {
    return Obx(() {
      final allComments = [
        ..._comments,
        ..._ctrl.liveComments.map(
          (c) => {
            'userName': c.senderName,
            'userAvatar': c.senderAvatar,
            'text': c.content,
            'isVip': false,
          },
        ),
      ];
      return SizedBox(
        height: 120,
        child: ListView.builder(
          controller: _scrollCtrl,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: allComments.length,
          itemBuilder: (_, i) => _CommentBubble(comment: allComments[i]),
        ),
      );
    });
  }

  // --- Bottom Bar -----------------------------------------------------------

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.85),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          // Comment input
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              ),
              child: TextField(
                controller: _commentCtrl,
                style: const TextStyle(color: AppColors.white, fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'Say something...',
                  hintStyle: TextStyle(color: AppColors.grey, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  prefixIcon: Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: AppColors.grey,
                    size: 16,
                  ),
                ),
                onSubmitted: (t) {
                  if (t.trim().isNotEmpty) {
                    _ctrl.sendComment(t.trim());
                    _commentCtrl.clear();
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 6),

          // Emoji
          _BottomBtn(
            icon: Icons.emoji_emotions_outlined,
            color: AppColors.coinGold,
            onTap: () => _showEmojiPicker(),
          ),
          const SizedBox(width: 5),

          // Gift (pink)
          _BottomBtn(
            icon: Icons.card_giftcard_rounded,
            color: AppColors.giftPink,
            gradient: const LinearGradient(
              colors: [Color(0xFFFF69B4), Color(0xFFFF4D8D)],
            ),
            onTap: () => setState(() => _showGiftPanel = !_showGiftPanel),
          ),
          const SizedBox(width: 5),

          // Mic toggle
          _BottomBtn(
            icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
            color: _isMuted ? AppColors.error : AppColors.white,
            bgColor: _isMuted ? AppColors.error.withValues(alpha: 0.2) : null,
            onTap: () {
              HapticFeedback.mediumImpact();
              setState(() => _isMuted = !_isMuted);
              _ctrl.toggleMute();
            },
          ),
          const SizedBox(width: 5),

          // Raise hand
          _BottomBtn(
            icon: Icons.back_hand_rounded,
            color: _handRaised ? AppColors.primary : AppColors.white,
            bgColor:
                _handRaised ? AppColors.primary.withValues(alpha: 0.2) : null,
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _handRaised = !_handRaised);
              if (_handRaised) {
                Get.snackbar(
                  '? Hand Raised',
                  'Waiting for host to invite you to speak',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.9),
                  colorText: AppColors.white,
                );
              }
            },
          ),
          const SizedBox(width: 5),

          // Viewers list
          _BottomBtn(
            icon: Icons.people_rounded,
            color: AppColors.white,
            onTap: () => _showViewersList(),
          ),
          const SizedBox(width: 5),

          // More options
          _BottomBtn(
            icon: Icons.more_horiz_rounded,
            color: AppColors.white,
            onTap: () => _showMoreOptions(),
          ),
        ],
      ),
    );
  }

  // --- Seat interactions ----------------------------------------------------

  void _onSeatTap(int index, Map<String, dynamic> seat) {
    if (seat['isLocked'] == true) {
      Get.snackbar(
        '?? Locked',
        'This seat is locked by the host',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (seat['user'] == null) {
      _showSeatRequestDialog(index);
    }
  }

  void _onSeatLongPress(int index, Map<String, dynamic> seat) {
    HapticFeedback.mediumImpact();
    _showHostSeatOptions(index, seat);
  }

  void _showSeatRequestDialog(int index) {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mic_rounded,
                  color: AppColors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Request Seat ${index + 1}',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Send a request to the host to join this seat and speak in the room.',
                style: TextStyle(color: AppColors.grey, fontSize: 13),
                textAlign: TextAlign.center,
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
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Get.back();
                          Get.snackbar(
                            '? Request Sent',
                            'Waiting for host approval',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.9),
                            colorText: AppColors.white,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Request',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }

  void _showHostSeatOptions(int index, Map<String, dynamic> seat) {
    final hasUser = seat['user'] != null;
    final isLocked = seat['isLocked'] == true;
    final isMuted = seat['isMuted'] == true;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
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
            const SizedBox(height: 12),
            Text(
              hasUser
                  ? 'Manage ${(seat['user'] as UserModel).displayName}'
                  : 'Seat ${index + 1} Options',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (hasUser) ...[
              _OptionTile(
                icon: isMuted ? Icons.mic_rounded : Icons.mic_off_rounded,
                label: isMuted ? 'Unmute User' : 'Mute User',
                color: Colors.orange,
                onTap: () {
                  setState(() => _seats[index]['isMuted'] = !isMuted);
                  Get.back();
                },
              ),
              _OptionTile(
                icon: Icons.person_remove_rounded,
                label: 'Kick from Seat',
                color: AppColors.error,
                onTap: () {
                  setState(() => _seats[index]['user'] = null);
                  Get.back();
                },
              ),
            ],
            _OptionTile(
              icon: isLocked ? Icons.lock_open_rounded : Icons.lock_rounded,
              label: isLocked ? 'Unlock Seat' : 'Lock Seat',
              color: Colors.blue,
              onTap: () {
                setState(() {
                  _seats[index]['isLocked'] = !isLocked;
                  if (!isLocked && hasUser) _seats[index]['user'] = null;
                });
                Get.back();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // --- Bottom sheets & dialogs ----------------------------------------------

  void _showEmojiPicker() {
    Get.bottomSheet(
      _EmojiPickerSheet(
        onEmoji: (e) {
          _commentCtrl.text += e;
          Get.back();
        },
      ),
      backgroundColor: Colors.transparent,
    );
  }

  void _showViewersList() {
    Get.bottomSheet(
      _ViewersListSheet(users: MockData.users),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showMoreOptions() {
    Get.bottomSheet(
      _MoreOptionsSheet(
        onTasks: () {
          Get.back();
          _showTasksPanel();
        },
        onLuckyBag: () {
          Get.back();
          _showLuckyBagDialog();
        },
        onBgMusic: () {
          Get.back();
          _showBgMusicSelector();
        },
        onContribution: () {
          Get.back();
          _showContributionBoard();
        },
      ),
      backgroundColor: Colors.transparent,
    );
  }

  void _showTasksPanel() {
    Get.bottomSheet(
      _TasksPanelSheet(tasks: _ctrl.liveTasks),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showLuckyBagDialog() {
    Get.dialog(
      _LuckyBagDialog(
        onDrop: (coins, count) {
          Get.back();
          _ctrl.dropLuckyBag(totalCoins: coins, count: count);
          Get.snackbar(
            '?? Lucky Bag Dropped!',
            'Viewers can now grab coins!',
            backgroundColor: AppColors.coinGold.withValues(alpha: 0.9),
            colorText: Colors.black,
          );
        },
      ),
    );
  }

  void _showBgMusicSelector() {
    Get.bottomSheet(
      const _BgMusicSheet(tracks: _bgMusicTracks),
      backgroundColor: Colors.transparent,
    );
  }

  void _showContributionBoard() {
    Get.bottomSheet(
      const _ContributionBoardSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showRoomSettings() {
    Get.bottomSheet(
      _RoomSettingsSheet(
        currentLayout: _seatLayoutMode,
        onLayoutChange: (mode) {
          setState(() => _seatLayoutMode = mode);
          Get.back();
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showRoomInfo() {
    Get.bottomSheet(
      _RoomInfoSheet(host: MockData.users[0]),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showPkDialog() {
    Get.dialog(
      _PkChallengeDialog(
        onChallenge: (opponentName) {
          Get.back();
          _ctrl.startPkBattle('opp_001', opponentName);
          Get.snackbar(
            '?? PK Challenge Sent!',
            'Waiting for $opponentName to accept',
            backgroundColor: const Color(0xFF6A11CB).withValues(alpha: 0.9),
            colorText: AppColors.white,
          );
        },
      ),
    );
  }

  // --- Helpers --------------------------------------------------------------

  String _fmtNum(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Private Widgets ----------------------------------------------------------

class _TopBarBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _TopBarBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.white, size: 17),
      ),
    );
  }
}

class _BottomBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color? bgColor;
  final LinearGradient? gradient;
  final VoidCallback onTap;

  const _BottomBtn({
    required this.icon,
    required this.color,
    required this.onTap,
    this.bgColor,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          gradient: gradient,
          color: gradient == null
              ? (bgColor ?? Colors.white.withValues(alpha: 0.1))
              : null,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 19),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(
        label,
        style: const TextStyle(color: AppColors.white, fontSize: 14),
      ),
      onTap: onTap,
      dense: true,
    );
  }
}

// --- Guest Seat Card ----------------------------------------------------------

class _GuestSeatCard extends StatelessWidget {
  final Map<String, dynamic> seat;
  final Animation<double> speakAnim;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _GuestSeatCard({
    required this.seat,
    required this.speakAnim,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final user = seat['user'];
    final isMuted = seat['isMuted'] == true;
    final isSpeaking = seat['isSpeaking'] == true;
    final isLocked = seat['isLocked'] == true;
    final seatNum = seat['seatNum'] as int;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSpeaking
              ? AppColors.online.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSpeaking
                ? AppColors.online.withValues(alpha: 0.6)
                : isLocked
                    ? AppColors.error.withValues(alpha: 0.4)
                    : AppColors.border,
            width: isSpeaking ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Seat number
            Text(
              '$seatNum',
              style: const TextStyle(
                color: AppColors.grey,
                fontSize: 9,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),

            // Avatar area
            Stack(
              alignment: Alignment.center,
              children: [
                // Speaking ring
                if (isSpeaking)
                  AnimatedBuilder(
                    animation: speakAnim,
                    builder: (_, __) => Container(
                      width: 48 * speakAnim.value,
                      height: 48 * speakAnim.value,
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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: user != null
                        ? null
                        : Colors.white.withValues(alpha: 0.08),
                    border: Border.all(
                      color: user != null
                          ? (isSpeaking ? AppColors.online : AppColors.border)
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: user != null
                      ? ClipOval(
                          child: UserAvatar(
                            url: (user as UserModel).avatar,
                            size: 44,
                          ),
                        )
                      : Icon(
                          isLocked ? Icons.lock_rounded : Icons.add_rounded,
                          color: isLocked
                              ? AppColors.error.withValues(alpha: 0.6)
                              : AppColors.grey,
                          size: 20,
                        ),
                ),

                // Mute indicator
                if (isMuted && user != null)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mic_off_rounded,
                        color: AppColors.white,
                        size: 9,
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
                        horizontal: 3,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'V${(user).vipLevel}',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 7,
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
                      : 'Empty',
              style: TextStyle(
                color: user != null ? AppColors.white : AppColors.grey,
                fontSize: 10,
                fontWeight: user != null ? FontWeight.w600 : FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            // Level badge
            if (user != null)
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  'Lv.${(user as UserModel).level}',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 8,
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

// --- Comment Bubble -----------------------------------------------------------

class _CommentBubble extends StatelessWidget {
  final Map<String, dynamic> comment;
  const _CommentBubble({required this.comment});

  @override
  Widget build(BuildContext context) {
    final isVip = comment['isVip'] == true;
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
                    size: 12,
                  ),
                ),
              ),
            TextSpan(
              text: '${comment['userName']}: ',
              style: TextStyle(
                color: isVip ? AppColors.vipGold : AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(
              text: comment['text'] as String,
              style: const TextStyle(color: AppColors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Gift Animation Overlay ---------------------------------------------------

class _GiftAnimationOverlay extends StatefulWidget {
  final String giftName;
  final String userName;
  const _GiftAnimationOverlay({required this.giftName, required this.userName});

  @override
  State<_GiftAnimationOverlay> createState() => _GiftAnimationOverlayState();
}

class _GiftAnimationOverlayState extends State<_GiftAnimationOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slide = Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero)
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
      bottom: 160,
      left: 12,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _fade,
          child: Container(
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
                const Icon(
                  Icons.card_giftcard_rounded,
                  color: AppColors.white,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.userName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
            UserAvatar(url: user.avatar, size: 32),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '${user.displayName} entered the room',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            const Text('??', style: TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

// --- PK Challenge Button ------------------------------------------------------

class _PkChallengeButton extends StatelessWidget {
  final VoidCallback onTap;
  const _PkChallengeButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6A11CB).withValues(alpha: 0.4),
              blurRadius: 8,
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sports_kabaddi_rounded,
              color: AppColors.white,
              size: 14,
            ),
            SizedBox(width: 4),
            Text(
              'PK',
              style: TextStyle(
                color: AppColors.white,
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

// --- Emoji Picker Sheet -------------------------------------------------------

class _EmojiPickerSheet extends StatelessWidget {
  final Function(String) onEmoji;
  const _EmojiPickerSheet({required this.onEmoji});

  static const _emojis = [
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '?',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '?',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Emojis',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 10,
                childAspectRatio: 1,
              ),
              itemCount: _emojis.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => onEmoji(_emojis[i]),
                child: Center(
                  child: Text(_emojis[i], style: const TextStyle(fontSize: 22)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Viewers List Sheet -------------------------------------------------------

class _ViewersListSheet extends StatelessWidget {
  final List<UserModel> users;
  const _ViewersListSheet({required this.users});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.people_rounded,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                'Viewers (${users.length})',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: users.length,
              itemBuilder: (_, i) {
                final u = users[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      UserAvatar(
                        url: u.avatar,
                        size: 42,
                        isOnline: u.isOnline,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  u.displayName,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                if (u.vipLevel > 0) ...[
                                  const SizedBox(width: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.goldGradient,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      'VIP${u.vipLevel}',
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 8,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Lv.${u.level} � ${_fmtNum(u.followers)} followers',
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Follow',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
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

// --- More Options Sheet -------------------------------------------------------

class _MoreOptionsSheet extends StatelessWidget {
  final VoidCallback onTasks;
  final VoidCallback onLuckyBag;
  final VoidCallback onBgMusic;
  final VoidCallback onContribution;

  const _MoreOptionsSheet({
    required this.onTasks,
    required this.onLuckyBag,
    required this.onBgMusic,
    required this.onContribution,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _MoreOptionItem(
                icon: Icons.task_alt_rounded,
                label: 'Tasks',
                color: const Color(0xFF00C853),
                onTap: onTasks,
              ),
              _MoreOptionItem(
                icon: Icons.card_giftcard_rounded,
                label: 'Lucky Bag',
                color: AppColors.coinGold,
                onTap: onLuckyBag,
              ),
              _MoreOptionItem(
                icon: Icons.music_note_rounded,
                label: 'BG Music',
                color: const Color(0xFF2575FC),
                onTap: onBgMusic,
              ),
              _MoreOptionItem(
                icon: Icons.emoji_events_rounded,
                label: 'Top Gifters',
                color: AppColors.primary,
                onTap: onContribution,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _MoreOptionItem(
                icon: Icons.report_rounded,
                label: 'Report',
                color: AppColors.error,
                onTap: () {
                  Get.back();
                  Get.snackbar(
                    'Report Submitted',
                    'Thank you for your report.',
                    backgroundColor: AppColors.error,
                    colorText: AppColors.white,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
              ),
              _MoreOptionItem(
                icon: Icons.share_rounded,
                label: 'Share',
                color: const Color(0xFF00BCD4),
                onTap: () {
                  Get.back();
                  Get.snackbar(
                    '?? Copied!',
                    'Room link copied',
                    backgroundColor: AppColors.success,
                    colorText: AppColors.white,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
              ),
              _MoreOptionItem(
                icon: Icons.screenshot_rounded,
                label: 'Screenshot',
                color: AppColors.grey,
                onTap: () => Get.back(),
              ),
              _MoreOptionItem(
                icon: Icons.close_rounded,
                label: 'Close',
                color: AppColors.grey,
                onTap: () => Get.back(),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _MoreOptionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MoreOptionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(color: AppColors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// --- Tasks Panel Sheet --------------------------------------------------------

class _TasksPanelSheet extends StatelessWidget {
  final List<Map<String, dynamic>> tasks;
  const _TasksPanelSheet({required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.task_alt_rounded, color: AppColors.online, size: 18),
              SizedBox(width: 6),
              Text(
                'Room Tasks',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Complete tasks to earn coins!',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Obx(
              () => ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: tasks.length,
                itemBuilder: (_, i) {
                  final task = tasks[i];
                  final current = task['current'] as int;
                  final target = task['target'] as int;
                  final claimed = task['claimed'] == true;
                  final progress = (current / target).clamp(0.0, 1.0);
                  final complete = current >= target;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: complete && !claimed
                            ? AppColors.online
                            : AppColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _TaskIcon(icon: task['icon'] as String),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task['title'] as String,
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.monetization_on_rounded,
                                        color: AppColors.coinGold,
                                        size: 12,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        task['reward'] as String,
                                        style: const TextStyle(
                                          color: AppColors.coinGold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (claimed)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.border,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'Claimed',
                                  style: TextStyle(
                                    color: AppColors.grey,
                                    fontSize: 11,
                                  ),
                                ),
                              )
                            else if (complete)
                              GestureDetector(
                                onTap: () =>
                                    Get.find<LiveController>().claimTask(i),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.primaryGradient,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'Claim',
                                    style: TextStyle(
                                      color: AppColors.white,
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
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              claimed
                                  ? AppColors.grey
                                  : complete
                                      ? AppColors.online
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
    );
  }
}

class _TaskIcon extends StatelessWidget {
  final String icon;
  const _TaskIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    IconData data;
    Color color;
    switch (icon) {
      case 'gift':
        data = Icons.card_giftcard_rounded;
        color = AppColors.giftPink;
        break;
      case 'like':
        data = Icons.favorite_rounded;
        color = AppColors.error;
        break;
      case 'timer':
        data = Icons.timer_rounded;
        color = const Color(0xFF2575FC);
        break;
      case 'eye':
        data = Icons.remove_red_eye_rounded;
        color = AppColors.online;
        break;
      case 'pk':
        data = Icons.sports_kabaddi_rounded;
        color = const Color(0xFF6A11CB);
        break;
      default:
        data = Icons.star_rounded;
        color = AppColors.coinGold;
    }
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(data, color: color, size: 18),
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
            // Coins selector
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
                        horizontal: 10,
                        vertical: 5,
                      ),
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
            // Count selector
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
                        horizontal: 10,
                        vertical: 5,
                      ),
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
                          color: sel ? AppColors.white : AppColors.grey,
                          fontSize: 12,
                          fontWeight: sel ? FontWeight.w800 : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: AppColors.coinGold,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  'Total: $_coins coins for $_count people',
                  style: const TextStyle(
                    color: AppColors.coinGold,
                    fontSize: 12,
                  ),
                ),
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
                        'Drop! ??',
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

// --- BG Music Sheet -----------------------------------------------------------

class _BgMusicSheet extends StatefulWidget {
  final List<String> tracks;
  const _BgMusicSheet({required this.tracks});

  @override
  State<_BgMusicSheet> createState() => _BgMusicSheetState();
}

class _BgMusicSheetState extends State<_BgMusicSheet> {
  int _selected = 0;
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.music_note_rounded,
                color: Color(0xFF2575FC),
                size: 18,
              ),
              SizedBox(width: 6),
              Text(
                'Background Music',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...widget.tracks.asMap().entries.map((e) {
            final i = e.key;
            final track = e.value;
            final sel = _selected == i;
            return GestureDetector(
              onTap: () => setState(() {
                _selected = i;
                _playing = true;
              }),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: sel
                      ? const Color(0xFF2575FC).withValues(alpha: 0.15)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: sel ? const Color(0xFF2575FC) : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      sel && _playing
                          ? Icons.pause_circle_rounded
                          : Icons.play_circle_rounded,
                      color: sel ? const Color(0xFF2575FC) : AppColors.grey,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        track,
                        style: TextStyle(
                          color: sel ? AppColors.white : AppColors.grey,
                          fontSize: 13,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (sel)
                      const Icon(
                        Icons.graphic_eq_rounded,
                        color: Color(0xFF2575FC),
                        size: 20,
                      ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() => _playing = false);
                      Get.back();
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Turn Off',
                      style: TextStyle(color: AppColors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() => _playing = true);
                        Get.back();
                        Get.snackbar(
                          '?? Music Playing',
                          widget.tracks[_selected],
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor:
                              const Color(0xFF2575FC).withValues(alpha: 0.9),
                          colorText: AppColors.white,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Play',
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// --- Contribution Board Sheet -------------------------------------------------

class _ContributionBoardSheet extends StatelessWidget {
  const _ContributionBoardSheet();

  static const _contributors = [
    {
      'rank': 1,
      'name': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'coins': 45000,
    },
    {
      'rank': 2,
      'name': 'Alex Gamer',
      'avatar': 'https://i.pravatar.cc/150?img=8',
      'coins': 28000,
    },
    {
      'rank': 3,
      'name': 'Sofia',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'coins': 15000,
    },
    {
      'rank': 4,
      'name': 'Kai',
      'avatar': 'https://i.pravatar.cc/150?img=12',
      'coins': 8000,
    },
    {
      'rank': 5,
      'name': 'User123',
      'avatar': 'https://i.pravatar.cc/150?img=15',
      'coins': 3500,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.emoji_events_rounded,
                color: AppColors.coinGold,
                size: 20,
              ),
              SizedBox(width: 6),
              Text(
                'Contribution Board',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Podium top 3
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // 2nd place
                Expanded(
                  child: _PodiumItem(data: _contributors[1], height: 70),
                ),
                const SizedBox(width: 8),
                // 1st place
                Expanded(
                  child: _PodiumItem(data: _contributors[0], height: 90),
                ),
                const SizedBox(width: 8),
                // 3rd place
                Expanded(
                  child: _PodiumItem(data: _contributors[2], height: 55),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _contributors.length - 3,
              itemBuilder: (_, i) {
                final c = _contributors[i + 3];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: AppColors.border,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${c['rank']}',
                            style: const TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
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
                            _fmtNum(c['coins'] as int),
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
    );
  }

  String _fmtNum(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _PodiumItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final double height;
  const _PodiumItem({required this.data, required this.height});

  @override
  Widget build(BuildContext context) {
    final rank = data['rank'] as int;
    final medals = ['??', '??', '??'];
    final podiumColors = [
      AppColors.coinGold,
      AppColors.grey,
      const Color(0xFFCD7F32),
    ];

    return Column(
      children: [
        Text(medals[rank - 1], style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        CircleAvatar(
          radius: 22,
          backgroundImage: NetworkImage(data['avatar'] as String),
        ),
        const SizedBox(height: 4),
        Text(
          (data['name'] as String).split(' ').first,
          style: const TextStyle(color: AppColors.white, fontSize: 10),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: podiumColors[rank - 1].withValues(alpha: 0.2),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border.all(
              color: podiumColors[rank - 1].withValues(alpha: 0.5),
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: AppColors.coinGold,
                  size: 14,
                ),
                Text(
                  _fmtNum(data['coins'] as int),
                  style: TextStyle(
                    color: podiumColors[rank - 1],
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _fmtNum(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Room Settings Sheet ------------------------------------------------------

class _RoomSettingsSheet extends StatelessWidget {
  final int currentLayout;
  final Function(int) onLayoutChange;

  const _RoomSettingsSheet({
    required this.currentLayout,
    required this.onLayoutChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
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
          const SizedBox(height: 12),
          ListTile(
            leading:
                const Icon(Icons.grid_view_rounded, color: AppColors.primary),
            title: const Text(
              'Seat Layout',
              style: TextStyle(color: AppColors.white),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [8, 12, 16].map((mode) {
                final sel = currentLayout == mode;
                return GestureDetector(
                  onTap: () => onLayoutChange(mode),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(left: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.primaryGradient : null,
                      color: sel ? null : AppColors.card,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$mode',
                      style: TextStyle(
                        color: sel ? AppColors.white : AppColors.grey,
                        fontSize: 12,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          ListTile(
            leading:
                const Icon(Icons.lock_outline_rounded, color: AppColors.grey),
            title: const Text(
              'Room Privacy',
              style: TextStyle(color: AppColors.white),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.grey,
              size: 14,
            ),
            onTap: () {
              Get.toNamed(AppRoutes.privacySettings);
            },
          ),
          ListTile(
            leading:
                const Icon(Icons.campaign_rounded, color: AppColors.coinGold),
            title: const Text(
              'Announcement',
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
                '📢 Announcement',
                'Type a message to pin for all room members.',
                backgroundColor: AppColors.surface,
                colorText: Colors.white,
              );
            },
          ),
          ListTile(
            leading:
                const Icon(Icons.palette_rounded, color: Color(0xFF6A11CB)),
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
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// --- Room Info Sheet ----------------------------------------------------------

class _RoomInfoSheet extends StatelessWidget {
  final UserModel host;
  const _RoomInfoSheet({required this.host});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Room Info',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const _InfoRow(
                  icon: Icons.headphones_rounded,
                  label: 'Room Name',
                  value: 'Chill Audio Room ??',
                ),
                _InfoRow(
                  icon: Icons.person_rounded,
                  label: 'Host',
                  value: host.displayName,
                ),
                const _InfoRow(
                  icon: Icons.remove_red_eye_rounded,
                  label: 'Listeners',
                  value: '1,240',
                ),
                const _InfoRow(
                  icon: Icons.access_time_rounded,
                  label: 'Duration',
                  value: '1h 23m',
                ),
                const _InfoRow(
                  icon: Icons.card_giftcard_rounded,
                  label: 'Total Gifts',
                  value: '45,000 coins',
                ),
                const _InfoRow(
                  icon: Icons.public_rounded,
                  label: 'Visibility',
                  value: 'Public',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 18),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(color: AppColors.grey, fontSize: 13),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// --- PK Challenge Dialog ------------------------------------------------------

class _PkChallengeDialog extends StatefulWidget {
  final Function(String opponentName) onChallenge;
  const _PkChallengeDialog({required this.onChallenge});

  @override
  State<_PkChallengeDialog> createState() => _PkChallengeDialogState();
}

class _PkChallengeDialogState extends State<_PkChallengeDialog> {
  int _selected = 0;

  static const _opponents = [
    {
      'name': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'level': 28,
    },
    {
      'name': 'Sofia',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'level': 35,
    },
    {
      'name': 'Kai',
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
                gradient: LinearGradient(
                  colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.sports_kabaddi_rounded,
                color: AppColors.white,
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
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                      ),
                      borderRadius: BorderRadius.circular(12),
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
                        '?? Challenge',
                        style: TextStyle(
                          color: AppColors.white,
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
