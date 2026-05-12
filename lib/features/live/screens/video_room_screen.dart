import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gift_panel.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import '../controllers/live_controller.dart';

// --- Video Room Screen --------------------------------------------------------

class VideoRoomScreen extends StatefulWidget {
  const VideoRoomScreen({super.key});

  @override
  State<VideoRoomScreen> createState() => _VideoRoomScreenState();
}

class _VideoRoomScreenState extends State<VideoRoomScreen>
    with TickerProviderStateMixin {
  late LiveController _ctrl;
  final _commentCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  // Local state
  bool _isMuted = false;
  bool _isCameraOff = false;
  bool _showGiftPanel = false;
  bool _showEntryBanner = true;
  bool _isRecording = false;
  final int _networkQuality = 3; // 1=poor 2=fair 3=good 4=excellent

  // Animations
  late AnimationController _entryBannerCtrl;
  late AnimationController _speakCtrl;
  late AnimationController _giftBannerCtrl;
  late AnimationController _pkCtrl;
  late Animation<Offset> _entrySlide;
  late Animation<double> _speakAnim;
  late Animation<Offset> _giftBannerSlide;
  late Animation<double> _pkAnim;

  // Gift banner state
  String _giftBannerText = '';
  bool _showGiftBanner = false;

  // Mock seat data: 6 seats (2x3 grid)
  late List<Map<String, dynamic>> _seats;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<LiveController>();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _initSeats();
    _initAnimations();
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
      {
        'user': MockData.users[0],
        'isHost': true,
        'isMuted': false,
        'isCameraOff': false,
        'isSpeaking': true,
        'seatNum': 1,
        'gradientIdx': 0,
      },
      {
        'user': MockData.users[1],
        'isHost': false,
        'isMuted': true,
        'isCameraOff': false,
        'isSpeaking': false,
        'seatNum': 2,
        'gradientIdx': 1,
      },
      {
        'user': MockData.users[2],
        'isHost': false,
        'isMuted': false,
        'isCameraOff': false,
        'isSpeaking': false,
        'seatNum': 3,
        'gradientIdx': 2,
      },
      {
        'user': null,
        'isHost': false,
        'isMuted': false,
        'isCameraOff': false,
        'isSpeaking': false,
        'seatNum': 4,
        'gradientIdx': 3,
      },
      {
        'user': null,
        'isHost': false,
        'isMuted': false,
        'isCameraOff': false,
        'isSpeaking': false,
        'seatNum': 5,
        'gradientIdx': 4,
      },
      {
        'user': null,
        'isHost': false,
        'isMuted': false,
        'isCameraOff': false,
        'isSpeaking': false,
        'seatNum': 6,
        'gradientIdx': 5,
      },
    ];
  }

  void _initAnimations() {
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
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
    _speakAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _speakCtrl, curve: Curves.easeInOut),
    );

    _giftBannerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _giftBannerSlide = Tween<Offset>(
      begin: const Offset(-1.5, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _giftBannerCtrl, curve: Curves.easeOut));

    _pkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _pkAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pkCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _entryBannerCtrl.dispose();
    _speakCtrl.dispose();
    _giftBannerCtrl.dispose();
    _pkCtrl.dispose();
    _commentCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _showGiftBannerAnim(String text) {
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

  String _fmtNum(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  // --- Build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Dark gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D0D1A), AppColors.background],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: Stack(
                    children: [
                      // PK overlay or video grid
                      Obx(
                        () => _ctrl.pkActive.value
                            ? _buildPkOverlay()
                            : _buildVideoGrid(),
                      ),
                      // Comments overlay
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _buildCommentsOverlay(),
                      ),
                    ],
                  ),
                ),
                if (_showGiftPanel)
                  GiftPanel(
                    onGiftSelected: (gift) {
                      _ctrl.sendGift(gift);
                      _showGiftBannerAnim(
                        '${MockData.currentUser.displayName} sent ${gift.name}',
                      );
                      setState(() => _showGiftPanel = false);
                    },
                    onClose: () => setState(() => _showGiftPanel = false),
                    userCoins: MockData.currentUser.coins,
                    isHost: false,
                    onLuckyBag: () {
                      setState(() => _showGiftPanel = false);
                    },
                  ),
                _buildBottomBar(),
              ],
            ),
          ),

          // Gift animation overlay
          Obx(() {
            if (_ctrl.giftAnimations.isEmpty) return const SizedBox.shrink();
            final gift = _ctrl.giftAnimations.first;
            return _GiftAnimationOverlay(
              giftName: gift.name,
              userName: 'Viewer',
            );
          }),

          // Entry banner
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

          // Gift banner
          if (_showGiftBanner)
            Positioned(
              top: MediaQuery.of(context).padding.top + 100,
              left: 0,
              child: SlideTransition(
                position: _giftBannerSlide,
                child: _GiftBanner(text: _giftBannerText),
              ),
            ),

          // Screen recording indicator
          if (_isRecording)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 0,
              right: 0,
              child: const _RecordingIndicator(),
            ),
        ],
      ),
    );
  }

  // --- Top Bar --------------------------------------------------------------

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          _TopBarBtn(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Get.back(),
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
                  const Icon(
                    Icons.videocam_rounded,
                    color: AppColors.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Video Party Room ??',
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
                          _fmtNum(
                            _ctrl.viewerCount.value > 0
                                ? _ctrl.viewerCount.value
                                : 2480,
                          ),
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
          // Network quality
          _NetworkQualityIndicator(quality: _networkQuality),
          const SizedBox(width: 6),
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
          _TopBarBtn(
            icon: Icons.settings_rounded,
            onTap: () => _showRoomSettings(),
          ),
        ],
      ),
    );
  }

  // --- Video Grid (2x3) -----------------------------------------------------

  Widget _buildVideoGrid() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
        ),
        itemCount: 6,
        itemBuilder: (_, i) {
          final seat = _seats[i];
          final user = seat['user'];
          if (user == null) {
            return _EmptySeatCell(
              seatNum: seat['seatNum'] as int,
              onTap: () => _showSeatRequestDialog(i),
            );
          }
          return _VideoSeatCell(
            seat: seat,
            speakAnim: _speakAnim,
            onLongPress: () => _showHostOptions(i, seat),
          );
        },
      ),
    );
  }

  // --- PK Battle Overlay ----------------------------------------------------

  Widget _buildPkOverlay() {
    return Obx(
      () => Stack(
        children: [
          Row(
            children: [
              // Host side
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      UserAvatar(url: MockData.users[0].avatar, size: 72),
                      const SizedBox(height: 8),
                      Text(
                        MockData.users[0].displayName,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedBuilder(
                        animation: _pkAnim,
                        builder: (_, __) => Transform.scale(
                          scale: _pkAnim.value,
                          child: Text(
                            _fmtNum(_ctrl.pkHostScore.value),
                            style: const TextStyle(
                              color: AppColors.coinGold,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // VS divider
              Container(
                width: 48,
                color: Colors.black,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'VS',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.error),
                      ),
                      child: Obx(
                        () => Text(
                          _ctrl.pkTimeLeft.value.isEmpty
                              ? '5:00'
                              : _ctrl.pkTimeLeft.value,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Opponent side
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF4D8D), Color(0xFFFF8C42)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      UserAvatar(url: MockData.users[3].avatar, size: 72),
                      const SizedBox(height: 8),
                      Text(
                        MockData.users[3].displayName,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedBuilder(
                        animation: _pkAnim,
                        builder: (_, __) => Transform.scale(
                          scale: _pkAnim.value,
                          child: Text(
                            _fmtNum(_ctrl.pkOpponentScore.value),
                            style: const TextStyle(
                              color: AppColors.coinGold,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Score bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _PkScoreBar(
              hostScore: _ctrl.pkHostScore.value,
              opponentScore: _ctrl.pkOpponentScore.value,
            ),
          ),
        ],
      ),
    );
  }

  // --- Comments Overlay -----------------------------------------------------

  Widget _buildCommentsOverlay() {
    return Container(
      height: 120,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Obx(() {
        final comments = _ctrl.liveComments;
        if (comments.isEmpty) return const SizedBox.shrink();
        return ListView.builder(
          controller: _scrollCtrl,
          itemCount: comments.length,
          itemBuilder: (_, i) {
            final c = comments[i];
            return _CommentBubble(
              userName: c.senderName,
              text: c.content,
              avatarUrl: c.senderAvatar,
            );
          },
        );
      }),
    );
  }

  // --- Bottom Bar -----------------------------------------------------------

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        border:
            const Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          // Comment input
          Expanded(
            child: GestureDetector(
              onTap: _showCommentInput,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                alignment: Alignment.centerLeft,
                child: const Text(
                  'Say something...',
                  style: TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Emoji
          _BarBtn(
            icon: Icons.emoji_emotions_outlined,
            color: AppColors.warning,
            onTap: _showCommentInput,
          ),
          const SizedBox(width: 4),
          // Gift (pink)
          _BarBtn(
            icon: Icons.card_giftcard_rounded,
            color: AppColors.giftPink,
            onTap: () => setState(() => _showGiftPanel = !_showGiftPanel),
            isPink: true,
          ),
          const SizedBox(width: 4),
          // Mic toggle
          _BarBtn(
            icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
            color: _isMuted ? AppColors.error : AppColors.white,
            onTap: () {
              setState(() => _isMuted = !_isMuted);
              _ctrl.toggleMute();
            },
          ),
          const SizedBox(width: 4),
          // Camera toggle
          _BarBtn(
            icon: _isCameraOff
                ? Icons.videocam_off_rounded
                : Icons.videocam_rounded,
            color: _isCameraOff ? AppColors.error : AppColors.white,
            onTap: () {
              setState(() => _isCameraOff = !_isCameraOff);
              _ctrl.toggleCamera();
            },
          ),
          const SizedBox(width: 4),
          // Flip camera
          _BarBtn(
            icon: Icons.flip_camera_ios_rounded,
            color: AppColors.white,
            onTap: () => _ctrl.switchCamera(),
          ),
          const SizedBox(width: 4),
          // Effects
          _BarBtn(
            icon: Icons.auto_fix_high_rounded,
            color: AppColors.info,
            onTap: _showEffectsSheet,
          ),
          const SizedBox(width: 4),
          // More
          _BarBtn(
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
          if (text.trim().isNotEmpty) _ctrl.sendComment(text.trim());
        },
      ),
    );
  }

  void _showSeatRequestDialog(int seatIndex) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (_) => _SeatRequestDialog(
        seatNum: _seats[seatIndex]['seatNum'] as int,
        onConfirm: () {
          setState(() {
            _seats[seatIndex]['user'] = MockData.currentUser;
          });
          Get.snackbar(
            '?? Joined!',
            'You joined seat ${_seats[seatIndex]['seatNum']}',
            backgroundColor: AppColors.success,
            colorText: AppColors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        },
      ),
    );
  }

  void _showHostOptions(int seatIndex, Map<String, dynamic> seat) {
    HapticFeedback.mediumImpact();
    final user = seat['user'];
    if (user == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _HostOptionsSheet(
        userName: user.displayName as String,
        onMute: () {
          setState(
            () => _seats[seatIndex]['isMuted'] =
                !(_seats[seatIndex]['isMuted'] as bool),
          );
          Get.back();
        },
        onKick: () {
          setState(() => _seats[seatIndex]['user'] = null);
          Get.back();
          Get.snackbar(
            'Kicked',
            '${user.displayName} was removed',
            backgroundColor: AppColors.error,
            colorText: AppColors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        },
        onMakeCoHost: () {
          Get.back();
          Get.snackbar(
            'Co-Host',
            '${user.displayName} is now co-host',
            backgroundColor: AppColors.info,
            colorText: AppColors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        },
      ),
    );
  }

  void _showRoomSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _RoomSettingsSheet(),
    );
  }

  void _showEffectsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _EffectsSheet(),
    );
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _MoreOptionsSheet(
        onRecord: () {
          setState(() => _isRecording = !_isRecording);
          Get.back();
        },
        onViewers: () {
          Get.back();
          _showViewersList();
        },
        onContribution: () {
          Get.back();
          _showContributionBoard();
        },
        onShare: () {
          Get.back();
          Get.snackbar(
            '?? Shared!',
            'Room link shared',
            backgroundColor: AppColors.success,
            colorText: AppColors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        },
        onCoHostInvite: () {
          Get.back();
          _showCoHostInvite();
        },
      ),
    );
  }

  void _showViewersList() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ViewersListSheet(
        viewerCount:
            _ctrl.viewerCount.value > 0 ? _ctrl.viewerCount.value : 2480,
      ),
    );
  }

  void _showContributionBoard() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _ContributionBoardSheet(),
    );
  }

  void _showCoHostInvite() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _CoHostInviteSheet(),
    );
  }
}

// --- Top Bar Button -----------------------------------------------------------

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
          color: Colors.black.withValues(alpha: 0.45),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.white, size: 17),
      ),
    );
  }
}

// --- Bottom Bar Button --------------------------------------------------------

class _BarBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isPink;
  const _BarBtn({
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
          color: isPink ? null : AppColors.surface,
          shape: BoxShape.circle,
          border: isPink ? null : Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: isPink ? Colors.white : color, size: 17),
      ),
    );
  }
}

// --- Network Quality Indicator ------------------------------------------------

class _NetworkQualityIndicator extends StatelessWidget {
  final int quality; // 1-4
  const _NetworkQualityIndicator({required this.quality});

  Color _barColor(int bar) {
    if (quality >= bar) {
      if (quality == 1) return AppColors.error;
      if (quality == 2) return AppColors.warning;
      if (quality == 3) return AppColors.success;
      return AppColors.info;
    }
    return AppColors.border;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(4, (i) {
        final bar = i + 1;
        return Container(
          width: 4,
          height: 4.0 + i * 3,
          margin: const EdgeInsets.only(right: 2),
          decoration: BoxDecoration(
            color: _barColor(bar),
            borderRadius: BorderRadius.circular(1),
          ),
        );
      }),
    );
  }
}

// --- Video Seat Cell ----------------------------------------------------------

class _VideoSeatCell extends StatelessWidget {
  final Map<String, dynamic> seat;
  final Animation<double> speakAnim;
  final VoidCallback onLongPress;
  const _VideoSeatCell({
    required this.seat,
    required this.speakAnim,
    required this.onLongPress,
  });

  static const List<List<Color>> _gradientPalette = [
    [Color(0xFF1A1A2E), Color(0xFF16213E)],
    [Color(0xFF2D1B2E), Color(0xFF1A0D2E)],
    [Color(0xFF0D2A1A), Color(0xFF0D1A2A)],
    [Color(0xFF2A0D0D), Color(0xFF1A0D0D)],
    [Color(0xFF1A2A0D), Color(0xFF0D1A0D)],
    [Color(0xFF0D0D2A), Color(0xFF0D0D1A)],
  ];

  @override
  Widget build(BuildContext context) {
    final user = seat['user'];
    final isHost = seat['isHost'] as bool;
    final isMuted = seat['isMuted'] as bool;
    final isCameraOff = seat['isCameraOff'] as bool;
    final isSpeaking = seat['isSpeaking'] as bool;
    final gradIdx =
        (seat['gradientIdx'] as int).clamp(0, _gradientPalette.length - 1);
    final gradColors = _gradientPalette[gradIdx];

    return GestureDetector(
      onLongPress: onLongPress,
      child: AnimatedBuilder(
        animation: speakAnim,
        builder: (_, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: isSpeaking
                  ? Border.all(
                      color:
                          AppColors.online.withValues(alpha: speakAnim.value),
                      width: 2.5,
                    )
                  : Border.all(color: AppColors.border, width: 1),
              boxShadow: isSpeaking
                  ? [
                      BoxShadow(
                        color: AppColors.online
                            .withValues(alpha: 0.3 * speakAnim.value),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: child,
          );
        },
        child: Stack(
          children: [
            // Camera-off overlay
            if (isCameraOff)
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(
                    Icons.videocam_off_rounded,
                    color: AppColors.grey,
                    size: 28,
                  ),
                ),
              ),

            // Avatar centered
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  UserAvatar(
                      url: (user as UserModel?)?.avatar ?? '',
                      size: 52,
                      isOnline: true),
                ],
              ),
            ),

            // Host crown badge
            if (isHost)
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.workspace_premium_rounded,
                        color: Colors.black,
                        size: 9,
                      ),
                      SizedBox(width: 2),
                      Text(
                        'HOST',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 7,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Mute indicator
            if (isMuted)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mic_off_rounded,
                    color: Colors.white,
                    size: 11,
                  ),
                ),
              ),

            // Name + level badge at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.75),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius:
                      const BorderRadius.vertical(bottom: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        user?.displayName ?? '',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Lv.${user?.level ?? 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

// --- Empty Seat Cell ----------------------------------------------------------

class _EmptySeatCell extends StatelessWidget {
  final int seatNum;
  final VoidCallback onTap;
  const _EmptySeatCell({required this.seatNum, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 1.5),
                color: AppColors.card,
              ),
              child: const Icon(
                Icons.add_rounded,
                color: AppColors.grey,
                size: 22,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Seat $seatNum',
              style: const TextStyle(color: AppColors.grey, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Comment Bubble -----------------------------------------------------------

class _CommentBubble extends StatelessWidget {
  final String userName;
  final String text;
  final String avatarUrl;
  const _CommentBubble({
    required this.userName,
    required this.text,
    required this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          UserAvatar(url: avatarUrl, size: 22),
          const SizedBox(width: 6),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '$userName  ',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: text,
                      style:
                          const TextStyle(color: AppColors.white, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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
      bottom: 160,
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
                const Text('🎁', style: TextStyle(fontSize: 18)),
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

// --- Gift Banner --------------------------------------------------------------

class _GiftBanner extends StatelessWidget {
  final String text;
  const _GiftBanner({required this.text});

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

// --- Entry Banner -------------------------------------------------------------

class _EntryBanner extends StatelessWidget {
  final dynamic user;
  const _EntryBanner({required this.user});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            UserAvatar(url: user.avatar as String, size: 28),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '${user.displayName} entered the room',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Recording Indicator ------------------------------------------------------

class _RecordingIndicator extends StatelessWidget {
  const _RecordingIndicator();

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

// --- PK Score Bar -------------------------------------------------------------

class _PkScoreBar extends StatelessWidget {
  final int hostScore;
  final int opponentScore;
  const _PkScoreBar({required this.hostScore, required this.opponentScore});

  @override
  Widget build(BuildContext context) {
    final total = hostScore + opponentScore;
    final hostFrac = total == 0 ? 0.5 : hostScore / total;
    return Container(
      height: 8,
      margin: const EdgeInsets.symmetric(horizontal: 0),
      child: Row(
        children: [
          Expanded(
            flex: (hostFrac * 100).round(),
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.pkGradient,
                borderRadius: BorderRadius.horizontal(left: Radius.circular(4)),
              ),
            ),
          ),
          Expanded(
            flex: ((1 - hostFrac) * 100).round(),
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius:
                    BorderRadius.horizontal(right: Radius.circular(4)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Seat Request Dialog ------------------------------------------------------

class _SeatRequestDialog extends StatelessWidget {
  final int seatNum;
  final VoidCallback onConfirm;
  const _SeatRequestDialog({required this.seatNum, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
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
                Icons.videocam_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Join Seat $seatNum',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Request to join this video seat?\nThe host will be notified.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.grey, fontSize: 13),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        'Cancel',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Get.back();
                      onConfirm();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Request',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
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
    );
  }
}

// --- Host Options Sheet -------------------------------------------------------

class _HostOptionsSheet extends StatelessWidget {
  final String userName;
  final VoidCallback onMute;
  final VoidCallback onKick;
  final VoidCallback onMakeCoHost;
  const _HostOptionsSheet({
    required this.userName,
    required this.onMute,
    required this.onKick,
    required this.onMakeCoHost,
  });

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
          const SizedBox(height: 16),
          Text(
            userName,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Host Controls',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 16),
          _OptionTile(
            icon: Icons.mic_off_rounded,
            label: 'Mute User',
            color: AppColors.warning,
            onTap: onMute,
          ),
          _OptionTile(
            icon: Icons.person_remove_rounded,
            label: 'Kick from Room',
            color: AppColors.error,
            onTap: onKick,
          ),
          _OptionTile(
            icon: Icons.star_rounded,
            label: 'Make Co-Host',
            color: AppColors.coinGold,
            onTap: onMakeCoHost,
          ),
        ],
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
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
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Room Settings Sheet ------------------------------------------------------

class _RoomSettingsSheet extends StatefulWidget {
  const _RoomSettingsSheet();

  @override
  State<_RoomSettingsSheet> createState() => _RoomSettingsSheetState();
}

class _RoomSettingsSheetState extends State<_RoomSettingsSheet> {
  bool _isPrivate = false;
  int _maxSeats = 6;
  final _titleCtrl = TextEditingController(text: 'Video Party Room');

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Room Settings',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Room Title',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _titleCtrl,
            style: const TextStyle(color: AppColors.white, fontSize: 14),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
          const SizedBox(height: 8),
          const Text(
            'Max Seats',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            children: [2, 4, 6].map((n) {
              final sel = _maxSeats == n;
              return GestureDetector(
                onTap: () => setState(() => _maxSeats = n),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: sel ? AppColors.primaryGradient : null,
                    color: sel ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: sel ? Colors.transparent : AppColors.border,
                    ),
                  ),
                  child: Text(
                    '$n',
                    style: TextStyle(
                      color: sel ? Colors.white : AppColors.grey,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () {
              Get.back();
              Get.snackbar(
                'Saved',
                'Room settings updated',
                backgroundColor: AppColors.success,
                colorText: AppColors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Save Changes',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Effects Sheet ------------------------------------------------------------

class _EffectsSheet extends StatefulWidget {
  const _EffectsSheet();

  @override
  State<_EffectsSheet> createState() => _EffectsSheetState();
}

class _EffectsSheetState extends State<_EffectsSheet> {
  int _selected = 0;

  static const _filters = [
    {'label': 'None', 'emoji': '\u{1F6AB}'},
    {'label': 'Beauty', 'emoji': '\u2728'},
    {'label': 'Vintage', 'emoji': '\u{1F39E}'},
    {'label': 'Vivid', 'emoji': '\u{1F308}'},
    {'label': 'Cool', 'emoji': '\u2744'},
    {'label': 'Warm', 'emoji': '\u{1F525}'},
  ];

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
          const SizedBox(height: 16),
          const Text(
            'Beauty & Filters',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              itemBuilder: (_, i) {
                final f = _filters[i];
                final sel = _selected == i;
                return GestureDetector(
                  onTap: () => setState(() => _selected = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(right: 12),
                    width: 68,
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: sel ? AppColors.primary : AppColors.border,
                        width: sel ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(f['emoji']!, style: const TextStyle(fontSize: 24)),
                        const SizedBox(height: 4),
                        Text(
                          f['label']!,
                          style: TextStyle(
                            color: sel ? AppColors.primary : AppColors.grey,
                            fontSize: 10,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Apply',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- More Options Sheet -------------------------------------------------------

class _MoreOptionsSheet extends StatelessWidget {
  final VoidCallback onRecord;
  final VoidCallback onViewers;
  final VoidCallback onContribution;
  final VoidCallback onShare;
  final VoidCallback onCoHostInvite;
  const _MoreOptionsSheet({
    required this.onRecord,
    required this.onViewers,
    required this.onContribution,
    required this.onShare,
    required this.onCoHostInvite,
  });

  @override
  Widget build(BuildContext context) {
    final options = [
      {
        'icon': Icons.fiber_manual_record,
        'label': 'Record',
        'color': AppColors.error,
        'onTap': onRecord,
      },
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
        'icon': Icons.share_rounded,
        'label': 'Share',
        'color': AppColors.success,
        'onTap': onShare,
      },
      {
        'icon': Icons.person_add_rounded,
        'label': 'Invite Co-Host',
        'color': AppColors.primary,
        'onTap': onCoHostInvite,
      },
      {
        'icon': Icons.task_alt_rounded,
        'label': 'Tasks',
        'color': AppColors.warning,
        'onTap': () => Get.back(),
      },
      {
        'icon': Icons.card_giftcard_rounded,
        'label': 'Lucky Bag',
        'color': AppColors.giftPink,
        'onTap': () => Get.back(),
      },
      {
        'icon': Icons.screenshot_rounded,
        'label': 'Screenshot',
        'color': AppColors.grey,
        'onTap': () => Get.back(),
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
            itemCount: options.length,
            itemBuilder: (_, i) {
              final opt = options[i];
              return GestureDetector(
                onTap: opt['onTap'] as VoidCallback,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: (opt['color'] as Color).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: (opt['color'] as Color).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Icon(
                        opt['icon'] as IconData,
                        color: opt['color'] as Color,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      opt['label'] as String,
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

// --- Viewers List Sheet -------------------------------------------------------

class _ViewersListSheet extends StatelessWidget {
  final int viewerCount;
  const _ViewersListSheet({required this.viewerCount});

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
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Viewers ($viewerCount)',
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
                itemCount: MockData.users.length,
                itemBuilder: (_, i) {
                  final u = MockData.users[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: UserAvatar(
                      url: u.avatar,
                      size: 40,
                      isOnline: u.isOnline,
                    ),
                    title: Text(
                      u.displayName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'Lv.${u.level}',
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 11,
                      ),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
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

// --- Contribution Board Sheet -------------------------------------------------

class _ContributionBoardSheet extends StatelessWidget {
  const _ContributionBoardSheet();

  static const _contributors = [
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
      'coins': 9000,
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
      initialChildSize: 0.65,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _PodiumItem(data: _contributors[1], height: 70),
                  ),
                  Expanded(
                    child: _PodiumItem(data: _contributors[0], height: 90),
                  ),
                  Expanded(
                    child: _PodiumItem(data: _contributors[2], height: 55),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.border),
            Expanded(
              child: ListView.builder(
                controller: ctrl,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _contributors.length,
                itemBuilder: (_, i) {
                  final c = _contributors[i];
                  final rankColors = [
                    AppColors.rankGold,
                    AppColors.rankSilver,
                    AppColors.rankBronze,
                  ];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Stack(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: NetworkImage(c['avatar'] as String),
                        ),
                        if (i < 3)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: rankColors[i],
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${i + 1}',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    title: Text(
                      c['name'] as String,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          color: AppColors.coinGold,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${c['coins']}',
                          style: const TextStyle(
                            color: AppColors.coinGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final double height;
  const _PodiumItem({required this.data, required this.height});

  @override
  Widget build(BuildContext context) {
    final rank = data['rank'] as int;
    final medals = ['\u{1F947}', '\u{1F948}', '\u{1F949}'];
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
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
          overflow: TextOverflow.ellipsis,
        ),
        Container(
          height: height,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            gradient: rank == 1
                ? AppColors.goldGradient
                : rank == 2
                    ? const LinearGradient(
                        colors: [AppColors.rankSilver, Color(0xFF9E9E9E)],
                      )
                    : const LinearGradient(
                        colors: [AppColors.rankBronze, Color(0xFFA0522D)],
                      ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child: Center(
            child: Text(
              '$rank',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// --- Co-Host Invite Sheet -----------------------------------------------------

class _CoHostInviteSheet extends StatelessWidget {
  const _CoHostInviteSheet();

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
                    Icons.person_add_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Invite Co-Host',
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
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                'Invite someone to co-host this video room',
                style: TextStyle(color: AppColors.grey, fontSize: 12),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: ctrl,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: MockData.users.length,
                itemBuilder: (_, i) {
                  final u = MockData.users[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: UserAvatar(
                      url: u.avatar,
                      size: 42,
                      isOnline: u.isOnline,
                    ),
                    title: Text(
                      u.displayName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${u.followers} followers',
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 11,
                      ),
                    ),
                    trailing: GestureDetector(
                      onTap: () {
                        Get.back();
                        Get.snackbar(
                          'Invited!',
                          'Co-host invite sent to ${u.displayName}',
                          backgroundColor: AppColors.info,
                          colorText: AppColors.white,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Invite',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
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
