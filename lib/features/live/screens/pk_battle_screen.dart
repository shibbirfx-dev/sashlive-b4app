import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gift_panel.dart';
import '../controllers/live_controller.dart';
import 'pk_widgets.dart';

// --- PK Phase -----------------------------------------------------------------
enum _PkPhase { waiting, battle, punishment, victory, ended }

// --- Mock data ----------------------------------------------------------------
const _pkMissions = [
  {
    'id': 'm1',
    'title': 'Send 10 Gifts',
    'reward': 500,
    'progress': 3,
    'target': 10,
  },
  {
    'id': 'm2',
    'title': 'Get 50 Likes',
    'reward': 200,
    'progress': 22,
    'target': 50,
  },
  {
    'id': 'm3',
    'title': 'Invite 3 Friends',
    'reward': 300,
    'progress': 1,
    'target': 3,
  },
  {
    'id': 'm4',
    'title': 'Win PK Battle',
    'reward': 1000,
    'progress': 0,
    'target': 1,
  },
  {
    'id': 'm5',
    'title': 'Reach 1K Viewers',
    'reward': 800,
    'progress': 0,
    'target': 1,
  },
];

const _topSpenders = [
  {
    'name': 'Luna Star',
    'avatar': 'https://i.pravatar.cc/150?img=5',
    'coins': 45000,
    'rank': 1,
  },
  {
    'name': 'Alex Gamer ??',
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
  {
    'name': 'King Jay ??',
    'avatar': 'https://i.pravatar.cc/150?img=12',
    'coins': 9500,
    'rank': 4,
  },
  {
    'name': 'Mia Rose ??',
    'avatar': 'https://i.pravatar.cc/150?img=15',
    'coins': 6200,
    'rank': 5,
  },
];

// --- Data classes -------------------------------------------------------------
class _FloatingHeart {
  final int id;
  final double x;
  _FloatingHeart({required this.id, required this.x});
}

// --- PK Battle Screen ---------------------------------------------------------
class PkBattleScreen extends StatefulWidget {
  const PkBattleScreen({super.key});
  @override
  State<PkBattleScreen> createState() => _PkBattleScreenState();
}

class _PkBattleScreenState extends State<PkBattleScreen>
    with TickerProviderStateMixin {
  // Text / scroll
  final _commentCtrl = TextEditingController();
  final _commentFocus = FocusNode();
  final _scrollCtrl = ScrollController();

  // PK state
  _PkPhase _phase = _PkPhase.waiting;
  int _battleSeconds = 300;
  int _punishmentSeconds = 180;
  Timer? _pkTimer;
  Timer? _waitTimer;
  int _waitCountdown = 5;

  // Scores
  final RxInt _hostScore = 0.obs;
  final RxInt _opponentScore = 0.obs;

  // UI toggles
  bool _showGiftPanel = false;
  bool _showLeaderboard = false;
  bool _showMissions = false;
  bool _isFollowingOpponent = false;
  bool _isFollowingHost = true;
  bool _isHost = false;
  bool _isMuted = false;
  bool _isCamOff = false;
  bool _isFrontCamera = true;
  bool _showEarningsOverlay = false;
  bool _showPinnedMsg = true;
  bool _showPkInviteBanner = false;
  bool _showPollWidget = false;
  bool _showBeautyPanel = false;
  bool _showMusicPanel = false;

  // Earnings (host)
  int _sessionDiamonds = 0;
  int _sessionCoins = 0;

  // Pinned message
  String _pinnedMessage = '?? Send gifts to help your host win the PK!';

  // Poll
  final String _pollQuestion = 'Who will win this PK?';
  int _pollVoteA = 0;
  int _pollVoteB = 0;
  bool _hasVoted = false;

  // PK invite banner
  String _pkInviterName = '';
  Timer? _pkInviteBannerTimer;

  // Floating emoji reactions
  final List<Map<String, dynamic>> _floatingEmojis = [];
  Timer? _emojiTimer;

  // Entry banner queue
  final List<Map<String, dynamic>> _entryBanners = [];
  Timer? _entryBannerTimer;
  bool _showEntryBanner = false;

  // Like animation
  int _likeCount = 0;
  final List<_FloatingHeart> _hearts = [];
  late AnimationController _heartCtrl;

  // Beauty sliders
  double _beautySmoothing = 0.5;
  double _beautyWhitening = 0.3;
  String _beautyFilter = 'none';

  // Music
  bool _musicPlaying = false;
  double _musicVolume = 0.7;
  String _currentTrack = 'Blinding Lights';

  // Treasure box
  int _treasureBoxClaims = 0;
  static const int _maxTreasureClaims = 10;
  Timer? _treasureBoxTimer;
  bool _treasureBoxAvailable = false;

  // Lucky bag
  bool _luckyBagActive = false;
  int _luckyBagTotal = 0;
  int _luckyBagClaimed = 0;
  Timer? _luckyBagTimer;

  // Gift combo
  int _comboCount = 0;
  String _comboGiftName = '';
  bool _showCombo = false;
  Timer? _comboTimer;

  // Comments
  final List<Map<String, dynamic>> _comments = [
    {
      'user': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'text': 'Go go go! ??',
      'isVip': true,
      'vipLevel': 3,
    },
    {
      'user': 'Alex Gamer',
      'avatar': 'https://i.pravatar.cc/150?img=8',
      'text': 'Send gifts! ??',
      'isVip': false,
      'vipLevel': 0,
    },
    {
      'user': 'Sofia ??',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'text': 'You got this! ??',
      'isVip': true,
      'vipLevel': 2,
    },
    {
      'user': 'King Jay ??',
      'avatar': 'https://i.pravatar.cc/150?img=12',
      'text': 'Let\'s go champ! ??',
      'isVip': true,
      'vipLevel': 5,
    },
  ];

  // Floating gift animations
  final List<Map<String, dynamic>> _giftAnims = [];

  // Animation controllers
  late AnimationController _punishCtrl;
  late Animation<double> _punishAnim;
  late AnimationController _scorePulseCtrl;
  late AnimationController _vsCtrl;
  late AnimationController _victoryCtrl;

  // Host / opponent data
  late final UserModel _host;
  late final UserModel _opponent;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _host = (Get.arguments as Map<String, dynamic>?)?['host'] as UserModel? ?? MockData.users[0];
    _opponent = (Get.arguments as Map<String, dynamic>?)?['opponent'] as UserModel? ?? MockData.users[1];

    _punishCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600),);
    _punishAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _punishCtrl, curve: Curves.elasticOut),);

    _scorePulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300),);
    _vsCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat();
    _victoryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800),);
    _heartCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200),);

    final args = Get.arguments as Map<String, dynamic>?;
    _isHost = args?['isHost'] as bool? ?? false;

    _startWaiting();
    _scheduleTreasureBox();
    _simulateOpponentGifts();
    _simulateViewerComments();
    _simulateEntryBanners();
    _simulateEmojiReactions();
    _simulatePkInvite();
    _simulatePoll();
  }

  // -- Phase management --------------------------------------------------------
  void _startWaiting() {
    _phase = _PkPhase.waiting;
    _waitCountdown = 5;
    _waitTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_waitCountdown > 1) {
        setState(() => _waitCountdown--);
      } else {
        t.cancel();
        _startBattle();
      }
    });
  }

  void _startBattle() {
    setState(() {
      _phase = _PkPhase.battle;
      _battleSeconds = 300;
    });
    _pkTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_battleSeconds > 0) {
        setState(() => _battleSeconds--);
        Get.find<LiveController>().pkTimeLeft.value =
            _formatTime(_battleSeconds);
      } else {
        t.cancel();
        _endBattle();
      }
    });
  }

  void _endBattle() {
    final hostWon = _hostScore.value >= _opponentScore.value;
    setState(() => _phase = hostWon ? _PkPhase.victory : _PkPhase.punishment);
    _victoryCtrl.forward();

    if (!hostWon) {
      _punishCtrl.forward();
      _punishmentSeconds = 180;
      _pkTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_punishmentSeconds > 0) {
          setState(() => _punishmentSeconds--);
        } else {
          t.cancel();
          setState(() => _phase = _PkPhase.ended);
        }
      });
    } else {
      final ctrl = Get.find<LiveController>();
      final idx = ctrl.liveTasks.indexWhere((t) => t['icon'] == 'pk');
      if (idx >= 0) {
        final updated = Map<String, dynamic>.from(ctrl.liveTasks[idx]);
        updated['current'] = 1;
        ctrl.liveTasks[idx] = updated;
      }
    }
  }

  // -- Treasure box ------------------------------------------------------------
  void _scheduleTreasureBox() {
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted && _treasureBoxClaims < _maxTreasureClaims) {
        setState(() => _treasureBoxAvailable = true);
      }
    });
    _treasureBoxTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (mounted && _treasureBoxClaims < _maxTreasureClaims) {
        setState(() => _treasureBoxAvailable = true);
      }
    });
  }

  void _claimTreasureBox() {
    if (!_treasureBoxAvailable || _treasureBoxClaims >= _maxTreasureClaims) {
      return;
    }
    final reward = 10 + math.Random().nextInt(90);
    setState(() {
      _treasureBoxAvailable = false;
      _treasureBoxClaims++;
    });
    Get.snackbar('?? Treasure Box!',
        'You won $reward coins! ($_treasureBoxClaims/$_maxTreasureClaims today)',
        backgroundColor: AppColors.coinGold.withValues(alpha: 0.9),
        colorText: Colors.black,
        duration: const Duration(seconds: 3),);
  }

  // -- Lucky bag ---------------------------------------------------------------
  void _dropLuckyBag() {
    if (_luckyBagActive) return;
    final total = 500 + math.Random().nextInt(1500);
    setState(() {
      _luckyBagActive = true;
      _luckyBagTotal = total;
      _luckyBagClaimed = 0;
    });
    _luckyBagTimer = Timer(const Duration(seconds: 60), () {
      if (mounted) setState(() => _luckyBagActive = false);
    });
  }

  void _claimLuckyBag() {
    if (!_luckyBagActive || _luckyBagClaimed >= 10) return;
    final share = (_luckyBagTotal / 10).round();
    setState(() => _luckyBagClaimed++);
    if (_luckyBagClaimed >= 10) setState(() => _luckyBagActive = false);
    Get.snackbar('?? Lucky Bag!', 'You grabbed $share coins!',
        backgroundColor: AppColors.primary.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),);
  }

  // -- Gift combo --------------------------------------------------------------
  void _triggerCombo(String giftName) {
    _comboTimer?.cancel();
    setState(() {
      _comboCount++;
      _comboGiftName = giftName;
      _showCombo = true;
    });
    _comboTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showCombo = false;
          _comboCount = 0;
        });
      }
    });
  }

  // -- Simulations -------------------------------------------------------------
  void _simulateOpponentGifts() {
    Timer.periodic(const Duration(seconds: 7), (t) {
      if (!mounted || _phase != _PkPhase.battle) {
        t.cancel();
        return;
      }
      final gift = math.Random().nextInt(300) + 20;
      _opponentScore.value += gift;
      _addGiftAnim('Fan', gift, false);
    });
  }

  void _simulateViewerComments() {
    final msgs = [
      {
        'user': 'Viewer123',
        'text': 'Amazing stream! ??',
        'isVip': false,
        'vipLevel': 0,
      },
      {
        'user': 'StarFan ?',
        'text': 'Go go go! ??',
        'isVip': true,
        'vipLevel': 1,
      },
      {
        'user': 'GiftKing ??',
        'text': 'Sending gifts! ??',
        'isVip': true,
        'vipLevel': 4,
      },
      {
        'user': 'NightOwl ??',
        'text': 'Best PK ever!',
        'isVip': false,
        'vipLevel': 0,
      },
    ];
    Timer.periodic(const Duration(seconds: 5), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final msg = msgs[math.Random().nextInt(msgs.length)];
      setState(() => _comments.add({
            ...msg,
            'avatar':
                'https://i.pravatar.cc/150?img=${math.Random().nextInt(70)}',
          }),);
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,);
        }
      });
    });
  }

  void _addGiftAnim(String user, int coins, bool forHost) {
    final anim = {
      'user': user,
      'coins': coins,
      'forHost': forHost,
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
    };
    setState(() => _giftAnims.add(anim));
    // Award diamonds to host
    if (forHost && _isHost) {
      setState(() {
        _sessionDiamonds += (coins * 0.7).round();
        _sessionCoins += coins;
      });
    }
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _giftAnims.remove(anim));
    });
  }

  // -- Entry banners ------------------------------------------------------------
  void _simulateEntryBanners() {
    final entries = [
      {
        'name': 'Luna Star',
        'avatar': 'https://i.pravatar.cc/150?img=5',
        'vipLevel': 5,
        'isGuardian': true,
      },
      {
        'name': 'King Jay ??',
        'avatar': 'https://i.pravatar.cc/150?img=12',
        'vipLevel': 4,
        'isGuardian': false,
      },
      {
        'name': 'Mia Rose ??',
        'avatar': 'https://i.pravatar.cc/150?img=15',
        'vipLevel': 3,
        'isGuardian': false,
      },
    ];
    int idx = 0;
    _entryBannerTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (!mounted) return;
      final entry = entries[idx % entries.length];
      setState(() {
        _entryBanners.add(entry);
        _showEntryBanner = true;
      });
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) setState(() => _showEntryBanner = false);
      });
      idx++;
    });
  }

  // -- Emoji reactions ----------------------------------------------------------
  void _simulateEmojiReactions() {
    final emojis = ['??', '??', '??', '??', '??', '??', '??', '??'];
    _emojiTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || _phase != _PkPhase.battle) return;
      final emoji = emojis[math.Random().nextInt(emojis.length)];
      final forHost = math.Random().nextBool();
      final anim = {
        'emoji': emoji,
        'forHost': forHost,
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'x': math.Random().nextDouble(),
      };
      setState(() => _floatingEmojis.add(anim));
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _floatingEmojis.remove(anim));
      });
    });
  }

  void _sendEmojiReaction(String emoji) {
    final anim = {
      'emoji': emoji,
      'forHost': true,
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'x': 0.3 + math.Random().nextDouble() * 0.4,
    };
    setState(() => _floatingEmojis.add(anim));
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _floatingEmojis.remove(anim));
    });
  }

  // -- PK invite banner ---------------------------------------------------------
  void _simulatePkInvite() {
    Future.delayed(const Duration(seconds: 20), () {
      if (!mounted) return;
      setState(() {
        _pkInviterName = 'StarHost99';
        _showPkInviteBanner = true;
      });
      _pkInviteBannerTimer = Timer(const Duration(seconds: 8), () {
        if (mounted) setState(() => _showPkInviteBanner = false);
      });
    });
  }

  // -- Poll ---------------------------------------------------------------------
  void _simulatePoll() {
    Future.delayed(const Duration(seconds: 40), () {
      if (!mounted) return;
      setState(() => _showPollWidget = true);
      // Simulate votes
      Timer.periodic(const Duration(seconds: 2), (t) {
        if (!mounted || !_showPollWidget) {
          t.cancel();
          return;
        }
        setState(() {
          _pollVoteA += math.Random().nextInt(5);
          _pollVoteB += math.Random().nextInt(4);
        });
      });
    });
  }

  void _votePoll(bool forA) {
    if (_hasVoted) return;
    setState(() {
      _hasVoted = true;
      if (forA) {
        _pollVoteA += 1;
      } else {
        _pollVoteB += 1;
      }
    });
  }

  // -- Like ---------------------------------------------------------------------
  void _onLike() {
    setState(() {
      _likeCount++;
      _hearts.add(_FloatingHeart(
        id: DateTime.now().millisecondsSinceEpoch,
        x: 0.3 + math.Random().nextDouble() * 0.4,
      ),);
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted && _hearts.isNotEmpty) setState(() => _hearts.removeAt(0));
    });
  }

  void _sendComment(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      _comments.add({
        'user': 'You',
        'avatar': MockData.currentUser.avatar,
        'text': text.trim(),
        'isVip': MockData.currentUser.vipLevel > 0,
        'vipLevel': MockData.currentUser.vipLevel,
      });
      _commentCtrl.clear();
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut,);
      }
    });
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _pkTimer?.cancel();
    _waitTimer?.cancel();
    _treasureBoxTimer?.cancel();
    _luckyBagTimer?.cancel();
    _comboTimer?.cancel();
    _pkInviteBannerTimer?.cancel();
    _emojiTimer?.cancel();
    _entryBannerTimer?.cancel();
    _punishCtrl.dispose();
    _scorePulseCtrl.dispose();
    _vsCtrl.dispose();
    _victoryCtrl.dispose();
    _heartCtrl.dispose();
    _commentCtrl.dispose();
    _commentFocus.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onTap: () {
          _commentFocus.unfocus();
          setState(() {
            _showGiftPanel = false;
            _showLeaderboard = false;
            _showMissions = false;
            _showBeautyPanel = false;
            _showMusicPanel = false;
          });
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Split video area
            _SplitVideoArea(
              host: _host,
              opponent: _opponent,
              hostScore: _hostScore,
              opponentScore: _opponentScore,
              phase: _phase,
              punishAnim: _punishAnim,
              isCamOff: _isCamOff,
            ),

            // 2. Top gradient
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 220,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xDD000000), Colors.transparent],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // 3. Bottom gradient
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 320,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Color(0xF0000000)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // 4. Top bar
            _PkTopBar(
              host: _host,
              opponent: _opponent,
              hostScore: _hostScore,
              opponentScore: _opponentScore,
              phase: _phase,
              battleSeconds: _battleSeconds,
              punishmentSeconds: _punishmentSeconds,
              waitCountdown: _waitCountdown,
              isFollowingOpponent: _isFollowingOpponent,
              isFollowingHost: _isFollowingHost,
              isHost: _isHost,
              likeCount: _likeCount,
              onClose: _showExitDialog,
              onFollowOpponent: () =>
                  setState(() => _isFollowingOpponent = !_isFollowingOpponent),
              onFollowHost: () =>
                  setState(() => _isFollowingHost = !_isFollowingHost),
              onLeaderboard: () => setState(() {
                _showLeaderboard = !_showLeaderboard;
                _showMissions = false;
              }),
              onPkChallenge: _isHost ? _showPkChallengeSheet : null,
              onViewerList: () => Get.toNamed(AppRoutes.viewerList),
              onPkRules: _showPkRulesSheet,
              onLike: _onLike,
            ),

            // 5. Entry banner
            if (_showEntryBanner && _entryBanners.isNotEmpty)
              _PkEntryBanner(entry: _entryBanners.last),

            // 6. PK invite banner
            if (_showPkInviteBanner)
              _PkInviteBanner(
                inviterName: _pkInviterName,
                onAccept: () {
                  setState(() => _showPkInviteBanner = false);
                  Get.snackbar('?? PK Accepted!', 'Battle starting soon...',
                      backgroundColor: AppColors.pkPurple,
                      colorText: Colors.white,);
                },
                onDecline: () => setState(() => _showPkInviteBanner = false),
              ),

            // 7. Floating gift animations
            ..._giftAnims.map((a) => _FloatingGiftAnim(
                  userName: a['user'] as String,
                  coins: a['coins'] as int,
                  forHost: a['forHost'] as bool,
                ),),

            // 8. Floating emoji reactions
            ..._floatingEmojis.map((e) => _FloatingEmojiAnim(
                  emoji: e['emoji'] as String,
                  forHost: e['forHost'] as bool,
                  xFactor: e['x'] as double,
                ),),

            // 9. Floating hearts
            ..._hearts.map((h) => _FloatingHeartAnim(heart: h)),

            // 10. Gift combo overlay
            if (_showCombo)
              _GiftComboOverlay(count: _comboCount, giftName: _comboGiftName),

            // 11. Lucky bag
            if (_luckyBagActive)
              _LuckyBagWidget(
                total: _luckyBagTotal,
                claimed: _luckyBagClaimed,
                onClaim: _claimLuckyBag,
              ),

            // 12. Pinned message
            if (_showPinnedMsg)
              _PkPinnedMessage(
                message: _pinnedMessage,
                onClose: () => setState(() => _showPinnedMsg = false),
              ),

            // 13. Poll widget
            if (_showPollWidget)
              _PkPollWidget(
                question: _pollQuestion,
                hostName: _host.displayName,
                opponentName: _opponent.displayName,
                votesA: _pollVoteA,
                votesB: _pollVoteB,
                hasVoted: _hasVoted,
                onVoteA: () => _votePoll(true),
                onVoteB: () => _votePoll(false),
                onClose: () => setState(() => _showPollWidget = false),
              ),

            // 14. Host earnings overlay
            if (_showEarningsOverlay && _isHost)
              _PkEarningsOverlay(
                diamonds: _sessionDiamonds,
                coins: _sessionCoins,
                onClose: () => setState(() => _showEarningsOverlay = false),
              ),

            // 15. Comment feed
            _CommentFeed(comments: _comments, scrollCtrl: _scrollCtrl),

            // 16. Right action column
            _RightActionColumn(
              isHost: _isHost,
              likeCount: _likeCount,
              onShare: () => Get.snackbar('?? Shared!', 'PK room link copied',
                  backgroundColor: AppColors.success, colorText: Colors.white,),
              onMissions: () => setState(() {
                _showMissions = !_showMissions;
                _showLeaderboard = false;
              }),
              onLeaderboard: () => setState(() {
                _showLeaderboard = !_showLeaderboard;
                _showMissions = false;
              }),
              onLike: _onLike,
              onEmojiReact: _sendEmojiReaction,
              onSwitchCam: _isHost
                  ? () => setState(() => _isFrontCamera = !_isFrontCamera)
                  : null,
              onLuckyBag: _isHost ? _dropLuckyBag : null,
              onEarnings: _isHost
                  ? () => setState(
                      () => _showEarningsOverlay = !_showEarningsOverlay,)
                  : null,
              sessionDiamonds: _sessionDiamonds,
            ),

            // 17. Treasure box
            if (_treasureBoxAvailable)
              _TreasureBoxButton(
                claims: _treasureBoxClaims,
                maxClaims: _maxTreasureClaims,
                onTap: _claimTreasureBox,
              ),

            // 18. Bottom bar
            _PkBottomBar(
              commentCtrl: _commentCtrl,
              commentFocus: _commentFocus,
              isHost: _isHost,
              isMuted: _isMuted,
              isCamOff: _isCamOff,
              showGiftPanel: _showGiftPanel,
              onGiftTap: () => setState(() {
                _showGiftPanel = !_showGiftPanel;
                _showLeaderboard = false;
                _showMissions = false;
              }),
              onSendComment: _sendComment,
              onMute:
                  _isHost ? () => setState(() => _isMuted = !_isMuted) : null,
              onCamToggle:
                  _isHost ? () => setState(() => _isCamOff = !_isCamOff) : null,
              onSwitchCam: _isHost
                  ? () => setState(() => _isFrontCamera = !_isFrontCamera)
                  : null,
              onShare: () => Get.snackbar('?? Shared!', 'PK room link copied',
                  backgroundColor: AppColors.success, colorText: Colors.white,),
              onBasicTools: _showBasicToolsSheet,
              onMore: _isHost ? _showHostMoreSheet : null,
              onBeauty: _isHost
                  ? () => setState(() {
                        _showBeautyPanel = !_showBeautyPanel;
                        _showMusicPanel = false;
                      })
                  : null,
              onMusic: _isHost
                  ? () => setState(() {
                        _showMusicPanel = !_showMusicPanel;
                        _showBeautyPanel = false;
                      })
                  : null,
            ),

            // 19. Gift panel
            if (_showGiftPanel)
              Positioned(
                bottom: 70,
                left: 0,
                right: 0,
                child: GiftPanel(
                  onGiftSelected: (gift) {
                    final ctrl = Get.find<LiveController>();
                    ctrl.sendGift(gift);
                    _hostScore.value = (_hostScore.value + gift.coins).toInt();
                    _addGiftAnim(
                        MockData.currentUser.displayName, gift.coins, true,);
                    _triggerCombo(gift.name);
                    _scorePulseCtrl
                        .forward()
                        .then((_) => _scorePulseCtrl.reverse());
                    setState(() => _showGiftPanel = false);
                  },
                  onClose: () => setState(() => _showGiftPanel = false),
                ),
              ),

            // 20. Beauty panel (host)
            if (_showBeautyPanel && _isHost)
              _PkBeautyPanel(
                smoothing: _beautySmoothing,
                whitening: _beautyWhitening,
                selectedFilter: _beautyFilter,
                onSmoothing: (v) => setState(() => _beautySmoothing = v),
                onWhitening: (v) => setState(() => _beautyWhitening = v),
                onFilter: (f) => setState(() => _beautyFilter = f),
                onClose: () => setState(() => _showBeautyPanel = false),
              ),

            // 21. Music panel (host)
            if (_showMusicPanel && _isHost)
              _PkMusicPanel(
                isPlaying: _musicPlaying,
                volume: _musicVolume,
                currentTrack: _currentTrack,
                onToggle: () => setState(() => _musicPlaying = !_musicPlaying),
                onVolume: (v) => setState(() => _musicVolume = v),
                onTrack: (t) => setState(() => _currentTrack = t),
                onClose: () => setState(() => _showMusicPanel = false),
              ),

            // 22. Leaderboard panel
            if (_showLeaderboard)
              _LeaderboardPanel(
                topSpenders: _topSpenders,
                onClose: () => setState(() => _showLeaderboard = false),
              ),

            // 23. Missions panel
            if (_showMissions)
              _MissionsPanel(
                missions: _pkMissions,
                onClose: () => setState(() => _showMissions = false),
              ),

            // 24. Waiting overlay
            if (_phase == _PkPhase.waiting)
              _WaitingOverlay(countdown: _waitCountdown),

            // 25. Result overlay
            if (_phase == _PkPhase.victory ||
                _phase == _PkPhase.punishment ||
                _phase == _PkPhase.ended)
              _ResultOverlay(
                hostWon: _hostScore.value >= _opponentScore.value,
                phase: _phase,
                hostName: _host.displayName,
                opponentName: _opponent.displayName,
                hostScore: _hostScore.value,
                opponentScore: _opponentScore.value,
                punishmentSeconds: _punishmentSeconds,
                sessionDiamonds: _sessionDiamonds,
                isHost: _isHost,
                onClose: () {
                  Get.find<LiveController>().pkActive.value = false;
                  Get.back();
                },
                onRematch: () {
                  setState(() {
                    _hostScore.value = 0;
                    _opponentScore.value = 0;
                    _phase = _PkPhase.waiting;
                    _sessionDiamonds = 0;
                    _sessionCoins = 0;
                  });
                  _startWaiting();
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showExitDialog() {
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Leave PK Room?',
          style:
              TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),),
      content: const Text('The PK battle is still ongoing. Are you sure?',
          style: TextStyle(color: AppColors.textSecondary),),
      actions: [
        TextButton(
            onPressed: () => Get.back(),
            child: const Text('Stay', style: TextStyle(color: AppColors.grey)),),
        ElevatedButton(
          onPressed: () {
            Get.back();
            Get.find<LiveController>().pkActive.value = false;
            Get.back();
          },
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),),),
          child: const Text('Leave'),
        ),
      ],
    ),);
  }

  void _showPkChallengeSheet() {
    Get.bottomSheet(
      _PkChallengeSheet(
        onChallenge: (hostId, hostName) {
          Get.back();
          Get.find<LiveController>().startPkBattle(hostId, hostName);
          Get.snackbar(
              '?? PK Request Sent', 'Waiting for $hostName to accept...',
              backgroundColor: AppColors.pkPurple, colorText: Colors.white,);
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showPkRulesSheet() {
    Get.bottomSheet(
      const PkRulesSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showHostMoreSheet() {
    Get.bottomSheet(
      PkHostMoreSheet(
        isPinnedMsgVisible: _showPinnedMsg,
        isPollVisible: _showPollWidget,
        onPinMsg: () {
          Get.back();
          _showPinMessageDialog();
        },
        onPoll: () {
          Get.back();
          setState(() => _showPollWidget = !_showPollWidget);
        },
        onKickViewer: () {
          Get.back();
          Get.snackbar('?? Viewer Kicked', 'Viewer removed from room',
              backgroundColor: AppColors.error, colorText: Colors.white,);
        },
        onMuteAll: () {
          Get.back();
          Get.snackbar('?? All Muted', 'All viewers muted',
              backgroundColor: AppColors.surface, colorText: AppColors.white,);
        },
        onEndPk: () {
          Get.back();
          _showExitDialog();
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showPinMessageDialog() {
    final ctrl = TextEditingController(text: _pinnedMessage);
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('?? Pin Message',
          style:
              TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),),
      content: TextField(
        controller: ctrl,
        style: const TextStyle(color: AppColors.white),
        maxLength: 80,
        decoration: const InputDecoration(
          hintText: 'Enter pinned message...',
          hintStyle: TextStyle(color: AppColors.grey),
          counterStyle: TextStyle(color: AppColors.grey),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Get.back(),
            child:
                const Text('Cancel', style: TextStyle(color: AppColors.grey)),),
        ElevatedButton(
          onPressed: () {
            Get.back();
            setState(() {
              _pinnedMessage =
                  ctrl.text.trim().isEmpty ? _pinnedMessage : ctrl.text.trim();
              _showPinnedMsg = true;
            });
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          child: const Text('Pin'),
        ),
      ],
    ),);
  }

  void _showBasicToolsSheet() {
    Get.bottomSheet(
      PkBasicToolsSheet(
        isHost: _isHost,
        isMuted: _isMuted,
        onMessage: () {
          Get.back();
          _commentFocus.requestFocus();
        },
        onSound: () {
          Get.back();
          setState(() => _isMuted = !_isMuted);
          Get.snackbar(
            _isMuted ? '?? Muted' : '?? Unmuted',
            _isMuted ? 'Stream audio muted' : 'Stream audio on',
            backgroundColor: AppColors.surface,
            colorText: AppColors.white,
            duration: const Duration(seconds: 2),
          );
        },
        onShare: () {
          Get.back();
          Get.snackbar('?? Shared!', 'PK room link copied to clipboard',
              backgroundColor: AppColors.success, colorText: Colors.white,);
        },
        onReport: () {
          Get.back();
          _showReportSheet();
        },
        onEffectMsg: () {
          Get.back();
          _showEffectMsgSheet();
        },
        onMinimize: () {
          Get.back();
          Get.snackbar('?? Minimized', 'PK stream is now floating',
              backgroundColor: AppColors.surface, colorText: AppColors.white,);
        },
        onGift: () {
          Get.back();
          setState(() => _showGiftPanel = true);
        },
        onTreasureBox: _claimTreasureBox,
        onLuckyBag: _isHost ? _dropLuckyBag : null,
        treasureBoxAvailable: _treasureBoxAvailable,
        treasureBoxClaims: _treasureBoxClaims,
        maxTreasureClaims: _maxTreasureClaims,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showReportSheet() {
    Get.bottomSheet(
      const PkReportSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showEffectMsgSheet() {
    Get.bottomSheet(
      PkEffectMsgSheet(
        onSend: (text, effect) {
          Get.back();
          _sendComment('$effect $text');
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

// --- Helpers ------------------------------------------------------------------
String _pkFmt(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return n.toString();
}

String _pkTime(int s) {
  final m = s ~/ 60;
  final sec = s % 60;
  return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
}

// --- Split Video Area ---------------------------------------------------------
class _SplitVideoArea extends StatelessWidget {
  final UserModel host;
  final UserModel opponent;
  final RxInt hostScore;
  final RxInt opponentScore;
  final _PkPhase phase;
  final Animation<double> punishAnim;
  final bool isCamOff;

  const _SplitVideoArea({
    required this.host,
    required this.opponent,
    required this.hostScore,
    required this.opponentScore,
    required this.phase,
    required this.punishAnim,
    this.isCamOff = false,
  });

  bool get _hostWinner => hostScore.value >= opponentScore.value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _VideoPane(
            user: host,
            score: hostScore,
            side: 'left',
            bgColor: const Color(0xFF1A0A2E),
            accentColor: AppColors.primary,
            isPunished: phase == _PkPhase.punishment && !_hostWinner,
            isWinner: phase == _PkPhase.victory && _hostWinner,
            punishAnim: punishAnim,
          ),
        ),
        // Center divider with VS badge
        _CenterDivider(phase: phase),
        Expanded(
          child: _VideoPane(
            user: opponent,
            score: opponentScore,
            side: 'right',
            bgColor: const Color(0xFF0A1A2E),
            accentColor: AppColors.pkBlue,
            isPunished: phase == _PkPhase.punishment && _hostWinner,
            isWinner: phase == _PkPhase.victory && !_hostWinner,
            punishAnim: punishAnim,
          ),
        ),
      ],
    );
  }
}

class _CenterDivider extends StatelessWidget {
  final _PkPhase phase;
  const _CenterDivider({required this.phase});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.3),
            AppColors.pkBlue.withValues(alpha: 0.3),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: phase == _PkPhase.punishment
                ? const LinearGradient(colors: [Colors.red, Colors.orange])
                : AppColors.pkGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.pkPurple.withValues(alpha: 0.6),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              phase == _PkPhase.punishment ? '??' : 'VS',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        )
            .animate(onPlay: (c) => c.repeat())
            .scale(
                duration: 1000.ms,
                begin: const Offset(0.9, 0.9),
                end: const Offset(1.1, 1.1),)
            .then()
            .scale(
                duration: 1000.ms,
                begin: const Offset(1.1, 1.1),
                end: const Offset(0.9, 0.9),),
      ),
    );
  }
}

class _VideoPane extends StatelessWidget {
  final UserModel user;
  final RxInt score;
  final String side;
  final Color bgColor;
  final Color accentColor;
  final bool isPunished;
  final bool isWinner;
  final Animation<double> punishAnim;

  const _VideoPane({
    required this.user,
    required this.score,
    required this.side,
    required this.bgColor,
    required this.accentColor,
    required this.isPunished,
    required this.isWinner,
    required this.punishAnim,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background (camera placeholder)
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [bgColor, Colors.black],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: accentColor, width: 2),
                  ),
                  child: ClipOval(
                    child: Image.network(
                      user.avatar,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.surface,
                        child: const Icon(Icons.person_rounded,
                            color: AppColors.grey, size: 40,),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.videocam_rounded,
                        color: accentColor.withValues(alpha: 0.7), size: 16,),
                    const SizedBox(width: 4),
                    Text('LIVE',
                        style: TextStyle(
                            color: accentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,),),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Punishment overlay
        if (isPunished)
          AnimatedBuilder(
            animation: punishAnim,
            builder: (_, __) => Container(
              color: Colors.red.withValues(alpha: 0.35 * punishAnim.value),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('??',
                        style: TextStyle(fontSize: 64 * punishAnim.value),),
                    const SizedBox(height: 8),
                    Text(
                      'PUNISHMENT!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18 * punishAnim.value,
                        fontWeight: FontWeight.w900,
                        shadows: const [
                          Shadow(color: Colors.red, blurRadius: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Winner overlay
        if (isWinner)
          Container(
            color: Colors.amber.withValues(alpha: 0.15),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('??', style: TextStyle(fontSize: 64))
                      .animate(onPlay: (c) => c.repeat())
                      .scale(
                          duration: 800.ms,
                          begin: const Offset(0.9, 0.9),
                          end: const Offset(1.1, 1.1),)
                      .then()
                      .scale(
                          duration: 800.ms,
                          begin: const Offset(1.1, 1.1),
                          end: const Offset(0.9, 0.9),),
                  const SizedBox(height: 8),
                  const Text('WINNER!',
                      style: TextStyle(
                        color: AppColors.coinGold,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        shadows: [Shadow(color: Colors.amber, blurRadius: 12)],
                      ),),
                ],
              ),
            ),
          ),

        // Score badge
        Positioned(
          bottom: 90,
          left: 0,
          right: 0,
          child: Center(
            child: Obx(() => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: accentColor.withValues(alpha: 0.6)),
                    boxShadow: [
                      BoxShadow(
                          color: accentColor.withValues(alpha: 0.3),
                          blurRadius: 8,),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.card_giftcard_rounded,
                          color: AppColors.coinGold, size: 13,),
                      const SizedBox(width: 4),
                      Text(
                        _pkFmt(score.value),
                        style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,),
                      ),
                    ],
                  ),
                ),),
          ),
        ),
      ],
    );
  }
}

// --- Top Bar ------------------------------------------------------------------
class _PkTopBar extends StatelessWidget {
  final UserModel host;
  final UserModel opponent;
  final RxInt hostScore;
  final RxInt opponentScore;
  final _PkPhase phase;
  final int battleSeconds;
  final int punishmentSeconds;
  final int waitCountdown;
  final bool isFollowingOpponent;
  final bool isFollowingHost;
  final bool isHost;
  final int likeCount;
  final VoidCallback onClose;
  final VoidCallback onFollowOpponent;
  final VoidCallback onFollowHost;
  final VoidCallback onLeaderboard;
  final VoidCallback? onPkChallenge;
  final VoidCallback onViewerList;
  final VoidCallback onPkRules;
  final VoidCallback onLike;

  const _PkTopBar({
    required this.host,
    required this.opponent,
    required this.hostScore,
    required this.opponentScore,
    required this.phase,
    required this.battleSeconds,
    required this.punishmentSeconds,
    required this.waitCountdown,
    required this.isFollowingOpponent,
    required this.isFollowingHost,
    required this.isHost,
    required this.likeCount,
    required this.onClose,
    required this.onFollowOpponent,
    required this.onFollowHost,
    required this.onLeaderboard,
    this.onPkChallenge,
    required this.onViewerList,
    required this.onPkRules,
    required this.onLike,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Row 1: host pill | top-3 contributors | viewer count | actions | close
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
              child: Row(
                children: [
                  _HostPill(
                      host: host, isHost: isHost, onPkChallenge: onPkChallenge,),
                  const SizedBox(width: 6),
                  // Top 3 contributor avatars
                  _TopContributors(topSpenders: _topSpenders.take(3).toList()),
                  const Spacer(),
                  // Viewer count (tappable)
                  GestureDetector(
                    onTap: onViewerList,
                    child:
                        _ViewerBadge(count: MockData.lives.first.viewerCount),
                  ),
                  const SizedBox(width: 6),
                  // Like count
                  _IconCircleBtn(
                    icon: Icons.favorite_rounded,
                    color: AppColors.primary,
                    onTap: onLike,
                    badge: likeCount > 0 ? _pkFmt(likeCount) : null,
                  ),
                  const SizedBox(width: 6),
                  // PK Rules
                  _IconCircleBtn(
                    icon: Icons.info_outline_rounded,
                    color: Colors.white70,
                    onTap: onPkRules,
                  ),
                  const SizedBox(width: 6),
                  // Leaderboard
                  _IconCircleBtn(
                    icon: Icons.emoji_events_rounded,
                    color: AppColors.coinGold,
                    onTap: onLeaderboard,
                  ),
                  const SizedBox(width: 6),
                  // Close
                  _IconCircleBtn(
                    icon: Icons.close_rounded,
                    color: Colors.white,
                    onTap: onClose,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Row 2: PK score bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: _PkScoreBar(
                host: host,
                opponent: opponent,
                hostScore: hostScore,
                opponentScore: opponentScore,
                phase: phase,
                battleSeconds: battleSeconds,
                punishmentSeconds: punishmentSeconds,
                waitCountdown: waitCountdown,
                isFollowingOpponent: isFollowingOpponent,
                isFollowingHost: isFollowingHost,
                onFollowOpponent: onFollowOpponent,
                onFollowHost: onFollowHost,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HostPill extends StatelessWidget {
  final UserModel host;
  final bool isHost;
  final VoidCallback? onPkChallenge;

  const _HostPill(
      {required this.host, required this.isHost, this.onPkChallenge,});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          Get.toNamed(AppRoutes.userProfile, arguments: {'userId': host.uid}),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: Image.network(host.avatar,
                  width: 28,
                  height: 28,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                      width: 28,
                      height: 28,
                      color: AppColors.surface,
                      child: const Icon(Icons.person_rounded,
                          color: AppColors.grey, size: 14,),),),
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(host.displayName,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,),
                Row(children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(4),),
                    child: const Text('LIVE',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 7,
                            fontWeight: FontWeight.w800,),),
                  ),
                  const SizedBox(width: 4),
                  Text('Lv.${host.level}',
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 9),),
                ],),
              ],
            ),
            if (isHost && onPkChallenge != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onPkChallenge,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: AppColors.pkGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('?? PK',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,),),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ViewerBadge extends StatelessWidget {
  final int count;
  const _ViewerBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.remove_red_eye_rounded,
              color: AppColors.grey, size: 12,),
          const SizedBox(width: 4),
          Text(_pkFmt(count),
              style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,),),
        ],
      ),
    );
  }
}

class _IconCircleBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? badge;

  const _IconCircleBtn(
      {required this.icon,
      required this.color,
      required this.onTap,
      this.badge,});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.black54,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          if (badge != null)
            Positioned(
              top: -4,
              right: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(badge!,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,),),
              ),
            ),
        ],
      ),
    );
  }
}

// --- Top Contributors ---------------------------------------------------------
class _TopContributors extends StatelessWidget {
  final List<Map<String, dynamic>> topSpenders;
  const _TopContributors({required this.topSpenders});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 28,
      child: Stack(
        children: List.generate(topSpenders.length.clamp(0, 3), (i) {
          final s = topSpenders[i];
          final rankColors = [
            AppColors.coinGold,
            AppColors.rankSilver,
            AppColors.rankBronze,
          ];
          return Positioned(
            left: i * 18.0,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: rankColors[i], width: 1.5),
              ),
              child: ClipOval(
                child: Image.network(s['avatar'] as String,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        color: AppColors.surface,
                        child: const Icon(Icons.person_rounded,
                            color: AppColors.grey, size: 14,),),),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// --- PK Score Bar -------------------------------------------------------------
class _PkScoreBar extends StatelessWidget {
  final UserModel host;
  final UserModel opponent;
  final RxInt hostScore;
  final RxInt opponentScore;
  final _PkPhase phase;
  final int battleSeconds;
  final int punishmentSeconds;
  final int waitCountdown;
  final bool isFollowingOpponent;
  final bool isFollowingHost;
  final VoidCallback onFollowOpponent;
  final VoidCallback onFollowHost;

  const _PkScoreBar({
    required this.host,
    required this.opponent,
    required this.hostScore,
    required this.opponentScore,
    required this.phase,
    required this.battleSeconds,
    required this.punishmentSeconds,
    required this.waitCountdown,
    required this.isFollowingOpponent,
    required this.isFollowingHost,
    required this.onFollowOpponent,
    required this.onFollowHost,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = hostScore.value + opponentScore.value;
      final hostRatio =
          total == 0 ? 0.5 : (hostScore.value / total).clamp(0.02, 0.98);

      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.pkPurple.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
                color: AppColors.pkPurple.withValues(alpha: 0.2),
                blurRadius: 12,),
          ],
        ),
        child: Column(
          children: [
            // Host vs Opponent row
            Row(
              children: [
                // Host side
                Expanded(
                  child: Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _AvatarRing(
                              url: host.avatar,
                              color: AppColors.primary,
                              size: 34,),
                          Positioned(
                            bottom: -3,
                            left: -3,
                            child: GestureDetector(
                              onTap: onFollowHost,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: isFollowingHost
                                      ? AppColors.success
                                      : AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.black, width: 1.5,),
                                ),
                                child: Icon(
                                  isFollowingHost
                                      ? Icons.check_rounded
                                      : Icons.add_rounded,
                                  color: Colors.white,
                                  size: 10,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(host.displayName,
                                style: const TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,),
                            Text(_pkFmt(hostScore.value),
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,),),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Center timer
                _PkTimerBadge(
                    phase: phase,
                    battleSeconds: battleSeconds,
                    punishmentSeconds: punishmentSeconds,
                    waitCountdown: waitCountdown,),
                // Opponent side
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(opponent.displayName,
                                style: const TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,),
                            Text(_pkFmt(opponentScore.value),
                                style: const TextStyle(
                                    color: AppColors.pkBlue,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,),
                                textAlign: TextAlign.right,),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _AvatarRing(
                              url: opponent.avatar,
                              color: AppColors.pkBlue,
                              size: 34,),
                          Positioned(
                            bottom: -3,
                            right: -3,
                            child: GestureDetector(
                              onTap: onFollowOpponent,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: isFollowingOpponent
                                      ? AppColors.success
                                      : AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.black, width: 1.5,),
                                ),
                                child: Icon(
                                  isFollowingOpponent
                                      ? Icons.check_rounded
                                      : Icons.add_rounded,
                                  color: Colors.white,
                                  size: 10,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                children: [
                  // Opponent (blue) full width
                  Container(
                    height: 14,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                          colors: [Color(0xFF2575FC), Color(0xFF0050AA)],),
                    ),
                  ),
                  // Host (pink) fraction
                  AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOut,
                    widthFactor: hostRatio,
                    child: Container(
                      height: 14,
                      decoration: const BoxDecoration(
                          gradient: AppColors.primaryGradient,),
                    ),
                  ),
                  // VS center marker
                  Positioned.fill(
                    child: Center(
                      child: Container(
                        width: 22,
                        height: 14,
                        color: Colors.white,
                        child: const Center(
                          child: Text('VS',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 7,
                                  fontWeight: FontWeight.w900,),),
                        ),
                      ),
                    ),
                  ),
                  // Score labels
                  Positioned(
                    left: 6,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Text(_pkFmt(hostScore.value),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,),),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Text(_pkFmt(opponentScore.value),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,),),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _PkTimerBadge extends StatelessWidget {
  final _PkPhase phase;
  final int battleSeconds;
  final int punishmentSeconds;
  final int waitCountdown;

  const _PkTimerBadge({
    required this.phase,
    required this.battleSeconds,
    required this.punishmentSeconds,
    required this.waitCountdown,
  });

  @override
  Widget build(BuildContext context) {
    final isPunishment = phase == _PkPhase.punishment;
    final timeStr = phase == _PkPhase.waiting
        ? '$waitCountdown'
        : phase == _PkPhase.battle
            ? _pkTime(battleSeconds)
            : phase == _PkPhase.punishment
                ? _pkTime(punishmentSeconds)
                : '00:00';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: isPunishment
            ? const LinearGradient(colors: [Colors.red, Colors.deepOrange])
            : AppColors.pkGradient,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: (isPunishment ? Colors.red : AppColors.pkPurple)
                .withValues(alpha: 0.5),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            phase == _PkPhase.waiting
                ? '?'
                : isPunishment
                    ? '??'
                    : phase == _PkPhase.victory
                        ? '??'
                        : '??',
            style: const TextStyle(fontSize: 12),
          ),
          Text(timeStr,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,),),
          Text(
            isPunishment
                ? 'Punish'
                : phase == _PkPhase.waiting
                    ? 'Ready'
                    : 'PK',
            style: const TextStyle(color: Colors.white70, fontSize: 8),
          ),
        ],
      ),
    );
  }
}

class _AvatarRing extends StatelessWidget {
  final String url;
  final Color color;
  final double size;

  const _AvatarRing(
      {required this.url, required this.color, required this.size,});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 6),
        ],
      ),
      child: ClipOval(
        child: Image.network(url,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
                color: AppColors.surface,
                child:
                    const Icon(Icons.person_rounded, color: AppColors.grey),),),
      ),
    );
  }
}

// --- Comment Feed -------------------------------------------------------------
class _CommentFeed extends StatelessWidget {
  final List<Map<String, dynamic>> comments;
  final ScrollController scrollCtrl;

  const _CommentFeed({required this.comments, required this.scrollCtrl});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 80,
      left: 10,
      right: 60,
      height: 200,
      child: ListView.builder(
        controller: scrollCtrl,
        itemCount: comments.length,
        itemBuilder: (_, i) {
          final c = comments[i];
          final vipLevel = c['vipLevel'] as int? ?? 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                ClipOval(
                  child: Image.network(
                    c['avatar'] as String? ?? '',
                    width: 22,
                    height: 22,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        width: 22,
                        height: 22,
                        color: AppColors.surface,
                        child: const Icon(Icons.person_rounded,
                            color: AppColors.grey, size: 12,),),
                  ),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: RichText(
                      text: TextSpan(
                        children: [
                          if (vipLevel > 0)
                            WidgetSpan(
                              child: Container(
                                margin: const EdgeInsets.only(right: 4),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 1,),
                                decoration: BoxDecoration(
                                  gradient: AppColors.goldGradient,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text('VIP$vipLevel',
                                    style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 8,
                                        fontWeight: FontWeight.w800,),),
                              ),
                            ),
                          TextSpan(
                            text: '${c['user']}: ',
                            style: TextStyle(
                              color: vipLevel > 0
                                  ? AppColors.coinGold
                                  : AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: c['text'] as String,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 11,),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// --- Right Action Column ------------------------------------------------------
class _RightActionColumn extends StatelessWidget {
  final bool isHost;
  final int likeCount;
  final int sessionDiamonds;
  final VoidCallback onShare;
  final VoidCallback onMissions;
  final VoidCallback onLeaderboard;
  final VoidCallback onLike;
  final Function(String) onEmojiReact;
  final VoidCallback? onSwitchCam;
  final VoidCallback? onLuckyBag;
  final VoidCallback? onEarnings;

  const _RightActionColumn({
    required this.isHost,
    required this.likeCount,
    required this.sessionDiamonds,
    required this.onShare,
    required this.onMissions,
    required this.onLeaderboard,
    required this.onLike,
    required this.onEmojiReact,
    this.onSwitchCam,
    this.onLuckyBag,
    this.onEarnings,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 10,
      bottom: 90,
      child: Column(
        children: [
          // Like button with count
          _RightBtn(
            icon: Icons.favorite_rounded,
            label: likeCount > 0 ? _pkFmt(likeCount) : 'Like',
            onTap: onLike,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          _RightBtn(icon: Icons.share_rounded, label: 'Share', onTap: onShare),
          const SizedBox(height: 12),
          _RightBtn(
              icon: Icons.task_alt_rounded, label: 'Tasks', onTap: onMissions,),
          const SizedBox(height: 12),
          _RightBtn(
            icon: Icons.emoji_events_rounded,
            label: 'Rank',
            onTap: onLeaderboard,
            color: AppColors.coinGold,
          ),
          const SizedBox(height: 12),
          // Emoji reaction quick button
          _EmojiReactBtn(onReact: onEmojiReact),
          if (isHost) ...[
            const SizedBox(height: 12),
            _RightBtn(
              icon: Icons.flip_camera_ios_rounded,
              label: 'Flip',
              onTap: onSwitchCam ?? () {},
            ),
            if (onLuckyBag != null) ...[
              const SizedBox(height: 12),
              _RightBtn(
                icon: Icons.redeem_rounded,
                label: 'Bag',
                onTap: onLuckyBag!,
                color: AppColors.primary,
              ),
            ],
            if (onEarnings != null) ...[
              const SizedBox(height: 12),
              _RightBtn(
                icon: Icons.diamond_rounded,
                label: sessionDiamonds > 0 ? _pkFmt(sessionDiamonds) : 'Earn',
                onTap: onEarnings!,
                color: AppColors.diamondBlue,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _RightBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _RightBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 9),),
        ],
      ),
    );
  }
}

// --- Treasure Box Button ------------------------------------------------------
class _EmojiReactBtn extends StatelessWidget {
  final Function(String) onReact;
  const _EmojiReactBtn({required this.onReact});

  static const _emojis = ['??', '??', '??', '??', '??', '??'];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showEmojiPicker(context),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
            ),
            child:
                const Center(child: Text('??', style: TextStyle(fontSize: 20))),
          ),
          const SizedBox(height: 2),
          const Text('React',
              style: TextStyle(color: Colors.white70, fontSize: 9),),
        ],
      ),
    );
  }

  void _showEmojiPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('React',
                style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,),),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _emojis
                  .map((e) => GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                          onReact(e);
                        },
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Center(
                              child: Text(e,
                                  style: const TextStyle(fontSize: 26),),),
                        ),
                      ),)
                  .toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _TreasureBoxButton extends StatelessWidget {
  final int claims;
  final int maxClaims;
  final VoidCallback onTap;

  const _TreasureBoxButton(
      {required this.claims, required this.maxClaims, required this.onTap,});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 10,
      bottom: 90,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: AppColors.coinGold.withValues(alpha: 0.6),
                      blurRadius: 12,
                      spreadRadius: 2,),
                ],
              ),
              child: const Center(
                  child: Text('??', style: TextStyle(fontSize: 22)),),
            )
                .animate(onPlay: (c) => c.repeat())
                .scale(
                    duration: 600.ms,
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1.05, 1.05),)
                .then()
                .scale(
                    duration: 600.ms,
                    begin: const Offset(1.05, 1.05),
                    end: const Offset(0.95, 0.95),),
            const SizedBox(height: 2),
            Text('$claims/$maxClaims',
                style: const TextStyle(
                    color: AppColors.coinGold,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,),),
          ],
        ),
      ),
    );
  }
}

// --- Lucky Bag Widget ---------------------------------------------------------
class _LuckyBagWidget extends StatelessWidget {
  final int total;
  final int claimed;
  final VoidCallback onClaim;

  const _LuckyBagWidget(
      {required this.total, required this.claimed, required this.onClaim,});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 300,
      child: Center(
        child: GestureDetector(
          onTap: onClaim,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    blurRadius: 16,),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('??', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Lucky Bag!',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,),),
                    Text('${_pkFmt(total)} coins ? $claimed/10 claimed',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11,),),
                  ],
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),),
                  child: const Text('Grab!',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,),),
                ),
              ],
            ),
          ).animate(onPlay: (c) => c.repeat()).shimmer(
              duration: 1500.ms, color: Colors.white.withValues(alpha: 0.3),),
        ),
      ),
    );
  }
}

// --- Gift Combo Overlay -------------------------------------------------------
class _GiftComboOverlay extends StatelessWidget {
  final int count;
  final String giftName;

  const _GiftComboOverlay({required this.count, required this.giftName});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 60,
      bottom: 200,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.5), blurRadius: 12,),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(giftName,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,),),
            const SizedBox(width: 6),
            Text('�$count',
                style: const TextStyle(
                    color: AppColors.coinGold,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,),),
          ],
        ),
      )
          .animate()
          .scale(duration: 300.ms, curve: Curves.elasticOut)
          .fadeIn(duration: 200.ms),
    );
  }
}

// --- Bottom Bar ---------------------------------------------------------------
class _PkBottomBar extends StatelessWidget {
  final TextEditingController commentCtrl;
  final FocusNode commentFocus;
  final bool isHost;
  final bool isMuted;
  final bool isCamOff;
  final bool showGiftPanel;
  final VoidCallback onGiftTap;
  final Function(String) onSendComment;
  final VoidCallback? onMute;
  final VoidCallback? onCamToggle;
  final VoidCallback? onSwitchCam;
  final VoidCallback onShare;
  final VoidCallback onBasicTools;
  final VoidCallback? onMore;
  final VoidCallback? onBeauty;
  final VoidCallback? onMusic;

  const _PkBottomBar({
    required this.commentCtrl,
    required this.commentFocus,
    required this.isHost,
    required this.isMuted,
    this.isCamOff = false,
    required this.showGiftPanel,
    required this.onGiftTap,
    required this.onSendComment,
    this.onMute,
    this.onCamToggle,
    this.onSwitchCam,
    required this.onShare,
    required this.onBasicTools,
    this.onMore,
    this.onBeauty,
    this.onMusic,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Host-only quick tools row
              if (isHost)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _BottomIconBtn(
                        icon:
                            isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                        onTap: onMute ?? () {},
                        color: isMuted ? AppColors.error : Colors.white,
                        label: isMuted ? 'Unmute' : 'Mute',
                      ),
                      const SizedBox(width: 8),
                      _BottomIconBtn(
                        icon: isCamOff
                            ? Icons.videocam_off_rounded
                            : Icons.videocam_rounded,
                        onTap: onCamToggle ?? () {},
                        color: isCamOff ? AppColors.error : Colors.white,
                        label: isCamOff ? 'Cam Off' : 'Cam',
                      ),
                      const SizedBox(width: 8),
                      _BottomIconBtn(
                        icon: Icons.flip_camera_ios_rounded,
                        onTap: onSwitchCam ?? () {},
                        label: 'Flip',
                      ),
                      const SizedBox(width: 8),
                      _BottomIconBtn(
                        icon: Icons.face_retouching_natural,
                        onTap: onBeauty ?? () {},
                        color: AppColors.giftPink,
                        label: 'Beauty',
                      ),
                      const SizedBox(width: 8),
                      _BottomIconBtn(
                        icon: Icons.music_note_rounded,
                        onTap: onMusic ?? () {},
                        color: AppColors.pkBlue,
                        label: 'Music',
                      ),
                      const SizedBox(width: 8),
                      _BottomIconBtn(
                        icon: Icons.more_horiz_rounded,
                        onTap: onMore ?? () {},
                        label: 'More',
                      ),
                    ],
                  ),
                ),
              // Main bar row
              Row(
                children: [
                  // Comment input
                  Expanded(
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),),
                      ),
                      child: TextField(
                        controller: commentCtrl,
                        focusNode: commentFocus,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: const InputDecoration(
                          hintText: 'Say something...',
                          hintStyle:
                              TextStyle(color: Colors.white38, fontSize: 13),
                          border: InputBorder.none,
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        ),
                        onSubmitted: onSendComment,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Gift button
                  GestureDetector(
                    onTap: onGiftTap,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient:
                            showGiftPanel ? AppColors.primaryGradient : null,
                        color: showGiftPanel
                            ? null
                            : Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: showGiftPanel
                                ? Colors.transparent
                                : Colors.white.withValues(alpha: 0.2),),
                      ),
                      child: const Center(
                          child: Text('??', style: TextStyle(fontSize: 18)),),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _BottomIconBtn(icon: Icons.share_rounded, onTap: onShare),
                  const SizedBox(width: 6),
                  // Basic Tools (always visible)
                  _BottomIconBtn(
                    icon: Icons.apps_rounded,
                    onTap: onBasicTools,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final String? label;

  const _BottomIconBtn({
    required this.icon,
    required this.onTap,
    this.color = Colors.white,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          if (label != null) ...[
            const SizedBox(height: 2),
            Text(label!,
                style: const TextStyle(color: Colors.white54, fontSize: 8),),
          ],
        ],
      ),
    );
  }
}

// --- Floating Gift Animation --------------------------------------------------
class _FloatingGiftAnim extends StatefulWidget {
  final String userName;
  final int coins;
  final bool forHost;

  const _FloatingGiftAnim(
      {required this.userName, required this.coins, required this.forHost,});

  @override
  State<_FloatingGiftAnim> createState() => _FloatingGiftAnimState();
}

class _FloatingGiftAnimState extends State<_FloatingGiftAnim>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<double> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2500),);
    _opacity = Tween<double>(begin: 1, end: 0).animate(
        CurvedAnimation(parent: _ctrl, curve: const Interval(0.6, 1.0)),);
    _slide = Tween<double>(begin: 0, end: -80)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final xPos = widget.forHost
        ? MediaQuery.of(context).size.width * 0.1
        : MediaQuery.of(context).size.width * 0.55;

    return Positioned(
      left: xPos,
      bottom: 200,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Transform.translate(
          offset: Offset(0, _slide.value),
          child: Opacity(
            opacity: _opacity.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                gradient: widget.forHost
                    ? AppColors.primaryGradient
                    : AppColors.pkGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color:
                        (widget.forHost ? AppColors.primary : AppColors.pkBlue)
                            .withValues(alpha: 0.5),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('??', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.userName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,),),
                      Text('+${_pkFmt(widget.coins)} ??',
                          style: const TextStyle(
                              color: AppColors.coinGold,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,),),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- Leaderboard Panel --------------------------------------------------------
class _LeaderboardPanel extends StatelessWidget {
  final List<Map<String, dynamic>> topSpenders;
  final VoidCallback onClose;

  const _LeaderboardPanel({required this.topSpenders, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 0,
      top: 160,
      bottom: 80,
      width: 200,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.88),
          borderRadius:
              const BorderRadius.horizontal(left: Radius.circular(16)),
          border: Border.all(color: AppColors.pkPurple.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events_rounded,
                      color: AppColors.coinGold, size: 16,),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text('Top Gifters',
                        style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,),),
                  ),
                  GestureDetector(
                    onTap: onClose,
                    child: const Icon(Icons.close_rounded,
                        color: AppColors.grey, size: 16,),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.border, height: 1),
            // List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 6),
                itemCount: topSpenders.length,
                itemBuilder: (_, i) {
                  final s = topSpenders[i];
                  final rank = s['rank'] as int;
                  final rankColors = [
                    AppColors.coinGold,
                    AppColors.rankSilver,
                    AppColors.rankBronze,
                  ];
                  final rankColor =
                      rank <= 3 ? rankColors[rank - 1] : AppColors.grey;
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: rankColor.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(color: rankColor, width: 1),
                          ),
                          child: Center(
                            child: Text('$rank',
                                style: TextStyle(
                                    color: rankColor,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,),),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ClipOval(
                          child: Image.network(s['avatar'] as String,
                              width: 28,
                              height: 28,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                  width: 28,
                                  height: 28,
                                  color: AppColors.surface,
                                  child: const Icon(Icons.person_rounded,
                                      color: AppColors.grey, size: 14,),),),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s['name'] as String,
                                  style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,),
                              Row(
                                children: [
                                  const Icon(Icons.monetization_on,
                                      color: AppColors.coinGold, size: 9,),
                                  const SizedBox(width: 2),
                                  Text(_pkFmt(s['coins'] as int),
                                      style: const TextStyle(
                                          color: AppColors.coinGold,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,),),
                                ],
                              ),
                            ],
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

// --- Missions Panel -----------------------------------------------------------
class _MissionsPanel extends StatelessWidget {
  final List<Map<String, dynamic>> missions;
  final VoidCallback onClose;

  const _MissionsPanel({required this.missions, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 0,
      top: 160,
      bottom: 80,
      width: 210,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.88),
          borderRadius:
              const BorderRadius.horizontal(left: Radius.circular(16)),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
              child: Row(
                children: [
                  const Icon(Icons.task_alt_rounded,
                      color: AppColors.primary, size: 16,),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text('PK Missions',
                        style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,),),
                  ),
                  GestureDetector(
                    onTap: onClose,
                    child: const Icon(Icons.close_rounded,
                        color: AppColors.grey, size: 16,),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.border, height: 1),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: missions.length,
                itemBuilder: (_, i) {
                  final m = missions[i];
                  final progress = m['progress'] as int;
                  final target = m['target'] as int;
                  final ratio = (progress / target).clamp(0.0, 1.0);
                  final done = progress >= target;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: done
                          ? AppColors.success.withValues(alpha: 0.15)
                          : AppColors.surface.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: done
                            ? AppColors.success.withValues(alpha: 0.5)
                            : AppColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(m['title'] as String,
                                  style: TextStyle(
                                    color: done
                                        ? AppColors.success
                                        : AppColors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.monetization_on,
                                    color: AppColors.coinGold, size: 10,),
                                const SizedBox(width: 2),
                                Text('${m['reward']}',
                                    style: const TextStyle(
                                        color: AppColors.coinGold,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,),),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: ratio,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                done ? AppColors.success : AppColors.primary,),
                            minHeight: 5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text('$progress / $target',
                            style: const TextStyle(
                                color: AppColors.grey, fontSize: 9,),),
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

// --- Waiting Overlay ----------------------------------------------------------
class _WaitingOverlay extends StatelessWidget {
  final int countdown;
  const _WaitingOverlay({required this.countdown});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('?', style: TextStyle(fontSize: 64))
                .animate(onPlay: (c) => c.repeat())
                .scale(
                    duration: 600.ms,
                    begin: const Offset(0.9, 0.9),
                    end: const Offset(1.1, 1.1),)
                .then()
                .scale(
                    duration: 600.ms,
                    begin: const Offset(1.1, 1.1),
                    end: const Offset(0.9, 0.9),),
            const SizedBox(height: 16),
            const Text('PK Battle Starting!',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,),),
            const SizedBox(height: 12),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: AppColors.pkGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: AppColors.pkPurple.withValues(alpha: 0.6),
                      blurRadius: 20,
                      spreadRadius: 4,),
                ],
              ),
              child: Center(
                child: Text('$countdown',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,),),
              ),
            ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
            const SizedBox(height: 16),
            const Text('Get ready to send gifts!',
                style: TextStyle(color: Colors.white70, fontSize: 14),),
          ],
        ),
      ),
    );
  }
}

// --- Result Overlay -----------------------------------------------------------
class _ResultOverlay extends StatelessWidget {
  final bool hostWon;
  final _PkPhase phase;
  final String hostName;
  final String opponentName;
  final int hostScore;
  final int opponentScore;
  final int punishmentSeconds;
  final int sessionDiamonds;
  final bool isHost;
  final VoidCallback onClose;
  final VoidCallback onRematch;

  const _ResultOverlay({
    required this.hostWon,
    required this.phase,
    required this.hostName,
    required this.opponentName,
    required this.hostScore,
    required this.opponentScore,
    required this.punishmentSeconds,
    required this.sessionDiamonds,
    required this.isHost,
    required this.onClose,
    required this.onRematch,
  });

  @override
  Widget build(BuildContext context) {
    if (phase == _PkPhase.punishment) {
      return _PunishmentOverlay(
        loserName: hostWon ? opponentName : hostName,
        seconds: punishmentSeconds,
        onClose: onClose,
      );
    }

    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(hostWon ? '??' : '??', style: const TextStyle(fontSize: 72))
                .animate()
                .scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: 16),
            Text(
              hostWon ? 'VICTORY!' : 'DEFEAT',
              style: TextStyle(
                color: hostWon ? AppColors.coinGold : AppColors.error,
                fontSize: 32,
                fontWeight: FontWeight.w900,
                shadows: [
                  Shadow(
                      color: hostWon ? Colors.amber : Colors.red,
                      blurRadius: 16,),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 400.ms, delay: 300.ms)
                .slideY(begin: 0.3, end: 0),
            const SizedBox(height: 20),
            // Score card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ScoreCol(
                      name: hostName,
                      score: hostScore,
                      color: AppColors.primary,
                      isWinner: hostWon,),
                  const Text('VS',
                      style: TextStyle(
                          color: AppColors.grey,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,),),
                  _ScoreCol(
                      name: opponentName,
                      score: opponentScore,
                      color: AppColors.pkBlue,
                      isWinner: !hostWon,),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 400.ms, delay: 500.ms)
                .slideY(begin: 0.2, end: 0),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: onClose,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.grey),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12,),
                  ),
                  child: const Text('Leave',
                      style: TextStyle(color: AppColors.grey),),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: onRematch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12,),
                  ),
                  child: const Text('Rematch ??',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700,),),
                ),
              ],
            ).animate().fadeIn(duration: 400.ms, delay: 700.ms),
          ],
        ),
      ),
    );
  }
}

class _PunishmentOverlay extends StatelessWidget {
  final String loserName;
  final int seconds;
  final VoidCallback onClose;

  const _PunishmentOverlay(
      {required this.loserName, required this.seconds, required this.onClose,});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.red.withValues(alpha: 0.15),
      child: Align(
        alignment: Alignment.topCenter,
        child: SafeArea(
          child: Container(
            margin: const EdgeInsets.only(top: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient:
                  const LinearGradient(colors: [Colors.red, Colors.deepOrange]),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.red.withValues(alpha: 0.5), blurRadius: 16,),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('?? PUNISHMENT TIME! ??',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,),),
                const SizedBox(height: 4),
                Text('$loserName is being punished!',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12),),
                const SizedBox(height: 4),
                Text('${_pkTime(seconds)} remaining',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,),),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreCol extends StatelessWidget {
  final String name;
  final int score;
  final Color color;
  final bool isWinner;

  const _ScoreCol(
      {required this.name,
      required this.score,
      required this.color,
      required this.isWinner,});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (isWinner) const Text('??', style: TextStyle(fontSize: 20)),
        Text(name,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w700,),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,),
        const SizedBox(height: 4),
        Text(_pkFmt(score),
            style: TextStyle(
                color: color, fontSize: 20, fontWeight: FontWeight.w900,),),
        const Text('coins',
            style: TextStyle(color: AppColors.grey, fontSize: 10),),
      ],
    );
  }
}

// --- PK Challenge Sheet -------------------------------------------------------
class _PkChallengeSheet extends StatelessWidget {
  final Function(String hostId, String hostName) onChallenge;

  const _PkChallengeSheet({required this.onChallenge});

  @override
  Widget build(BuildContext context) {
    final hosts = MockData.users.take(6).toList();
    return Container(
      height: MediaQuery.of(context).size.height * 0.55,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Text('??', style: TextStyle(fontSize: 20)),
                SizedBox(width: 8),
                Text('Challenge a Host',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,),),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: hosts.length,
              itemBuilder: (_, i) {
                final h = hosts[i];
                return ListTile(
                  leading: ClipOval(
                    child: Image.network(h.avatar,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                            width: 44,
                            height: 44,
                            color: AppColors.card,
                            child: const Icon(Icons.person_rounded,
                                color: AppColors.grey,),),),
                  ),
                  title: Text(h.displayName,
                      style: const TextStyle(
                          color: AppColors.white, fontWeight: FontWeight.w700,),),
                  subtitle: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1,),
                        decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(4),),
                        child: const Text('LIVE',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.w800,),),
                      ),
                      const SizedBox(width: 6),
                      Text('Lv.${h.level}',
                          style: const TextStyle(
                              color: AppColors.grey, fontSize: 11,),),
                    ],
                  ),
                  trailing: ElevatedButton(
                    onPressed: () => onChallenge(h.uid, h.displayName),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6,),
                      minimumSize: Size.zero,
                    ),
                    child: const Text('PK!',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,),),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- Floating Heart Data & Animation -----------------------------------------
class _FloatingHeartAnim extends StatefulWidget {
  final _FloatingHeart heart;
  const _FloatingHeartAnim({required this.heart});
  @override
  State<_FloatingHeartAnim> createState() => _FloatingHeartAnimState();
}

class _FloatingHeartAnimState extends State<_FloatingHeartAnim>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<double> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400),);
    _opacity = Tween<double>(begin: 1, end: 0).animate(
        CurvedAnimation(parent: _ctrl, curve: const Interval(0.5, 1.0)),);
    _slide = Tween<double>(begin: 0, end: -120)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Positioned(
      left: w * widget.heart.x,
      bottom: 160,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Transform.translate(
          offset: Offset(0, _slide.value),
          child: Opacity(
            opacity: _opacity.value,
            child: const Text('??', style: TextStyle(fontSize: 22)),
          ),
        ),
      ),
    );
  }
}

// --- Floating Emoji Animation -------------------------------------------------
class _FloatingEmojiAnim extends StatefulWidget {
  final String emoji;
  final bool forHost;
  final double xFactor;
  const _FloatingEmojiAnim(
      {required this.emoji, required this.forHost, required this.xFactor,});
  @override
  State<_FloatingEmojiAnim> createState() => _FloatingEmojiAnimState();
}

class _FloatingEmojiAnimState extends State<_FloatingEmojiAnim>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<double> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200),);
    _opacity = Tween<double>(begin: 1, end: 0).animate(
        CurvedAnimation(parent: _ctrl, curve: const Interval(0.6, 1.0)),);
    _slide = Tween<double>(begin: 0, end: -100)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Positioned(
      left: w * widget.xFactor,
      bottom: 220,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Transform.translate(
          offset: Offset(0, _slide.value),
          child: Opacity(
            opacity: _opacity.value,
            child: Text(widget.emoji, style: const TextStyle(fontSize: 26)),
          ),
        ),
      ),
    );
  }
}

// --- Entry Banner -------------------------------------------------------------
class _PkEntryBanner extends StatelessWidget {
  final Map<String, dynamic> entry;
  const _PkEntryBanner({required this.entry});

  @override
  Widget build(BuildContext context) {
    final isGuardian = entry['isGuardian'] as bool? ?? false;
    final vipLevel = entry['vipLevel'] as int? ?? 0;
    return Positioned(
      top: 160,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient:
                isGuardian ? AppColors.goldGradient : AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: (isGuardian ? AppColors.coinGold : AppColors.primary)
                    .withValues(alpha: 0.5),
                blurRadius: 16,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipOval(
                child: Image.network(
                  entry['avatar'] as String,
                  width: 32,
                  height: 32,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 32,
                    height: 32,
                    color: AppColors.surface,
                    child: const Icon(Icons.person_rounded,
                        color: AppColors.grey, size: 16,),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    entry['name'] as String,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,),
                  ),
                  Text(
                    isGuardian
                        ? '??? Guardian entered'
                        : vipLevel > 0
                            ? '?? VIP$vipLevel entered'
                            : 'entered the room',
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                ],
              ),
              if (isGuardian) ...[
                const SizedBox(width: 8),
                const Text('???', style: TextStyle(fontSize: 18)),
              ],
            ],
          ),
        )
            .animate()
            .slideX(
                begin: -0.3, end: 0, duration: 400.ms, curve: Curves.easeOut,)
            .fadeIn(duration: 300.ms),
      ),
    );
  }
}

// --- PK Invite Banner ---------------------------------------------------------
class _PkInviteBanner extends StatelessWidget {
  final String inviterName;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _PkInviteBanner({
    required this.inviterName,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 200,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: AppColors.pkGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.pkPurple.withValues(alpha: 0.6),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          children: [
            const Text('??', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PK Challenge!',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,),),
                  Text('$inviterName wants to battle you',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 11),),
                ],
              ),
            ),
            GestureDetector(
              onTap: onDecline,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Decline',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,),),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onAccept,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Accept!',
                    style: TextStyle(
                        color: AppColors.pkPurple,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,),),
              ),
            ),
          ],
        ),
      )
          .animate()
          .slideY(begin: -0.3, end: 0, duration: 400.ms, curve: Curves.easeOut)
          .fadeIn(duration: 300.ms),
    );
  }
}

// --- Pinned Message -----------------------------------------------------------
class _PkPinnedMessage extends StatelessWidget {
  final String message;
  final VoidCallback onClose;

  const _PkPinnedMessage({required this.message, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 155,
      left: 10,
      right: 60,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.5), width: 1,),
        ),
        child: Row(
          children: [
            const Icon(Icons.push_pin_rounded,
                color: AppColors.primary, size: 13,),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            GestureDetector(
              onTap: onClose,
              child: const Icon(Icons.close_rounded,
                  color: AppColors.grey, size: 13,),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Poll Widget --------------------------------------------------------------
class _PkPollWidget extends StatelessWidget {
  final String question;
  final String hostName;
  final String opponentName;
  final int votesA;
  final int votesB;
  final bool hasVoted;
  final VoidCallback onVoteA;
  final VoidCallback onVoteB;
  final VoidCallback onClose;

  const _PkPollWidget({
    required this.question,
    required this.hostName,
    required this.opponentName,
    required this.votesA,
    required this.votesB,
    required this.hasVoted,
    required this.onVoteA,
    required this.onVoteB,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final total = votesA + votesB;
    final ratioA = total == 0 ? 0.5 : votesA / total;
    final ratioB = total == 0 ? 0.5 : votesB / total;

    return Positioned(
      left: 10,
      right: 10,
      bottom: 160,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.pkPurple.withValues(alpha: 0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text('??', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(question,
                      style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,),),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: const Icon(Icons.close_rounded,
                      color: AppColors.grey, size: 14,),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                // Option A
                Expanded(
                  child: GestureDetector(
                    onTap: hasVoted ? null : onVoteA,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: hasVoted
                            ? null
                            : [
                                BoxShadow(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.4),
                                    blurRadius: 8,),
                              ],
                      ),
                      child: Column(
                        children: [
                          Text(hostName,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,),
                          Text(
                              '${(ratioA * 100).toStringAsFixed(0)}% ($votesA)',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 10,),),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // VS divider
                const Text('VS',
                    style: TextStyle(
                        color: AppColors.grey,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,),),
                const SizedBox(width: 8),
                // Option B
                Expanded(
                  child: GestureDetector(
                    onTap: hasVoted ? null : onVoteB,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        gradient: AppColors.pkGradient,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: hasVoted
                            ? null
                            : [
                                BoxShadow(
                                    color:
                                        AppColors.pkBlue.withValues(alpha: 0.4),
                                    blurRadius: 8,),
                              ],
                      ),
                      child: Column(
                        children: [
                          Text(opponentName,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,),
                          Text(
                              '${(ratioB * 100).toStringAsFixed(0)}% ($votesB)',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 10,),),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (hasVoted) ...[
              const SizedBox(height: 8),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Stack(
                  children: [
                    Container(
                        height: 6,
                        decoration: const BoxDecoration(
                            gradient: AppColors.pkGradient,),),
                    AnimatedFractionallySizedBox(
                      duration: const Duration(milliseconds: 500),
                      widthFactor: ratioA,
                      child: Container(
                          height: 6,
                          decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,),),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              const Text('Thanks for voting!',
                  style: TextStyle(color: AppColors.grey, fontSize: 10),),
            ],
          ],
        ),
      ),
    );
  }
}

// --- Earnings Overlay ---------------------------------------------------------
class _PkEarningsOverlay extends StatelessWidget {
  final int diamonds;
  final int coins;
  final VoidCallback onClose;

  const _PkEarningsOverlay({
    required this.diamonds,
    required this.coins,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 160,
      right: 60,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: AppColors.diamondBlue.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
                color: AppColors.diamondBlue.withValues(alpha: 0.3),
                blurRadius: 12,),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.diamond_rounded,
                    color: AppColors.diamondBlue, size: 14,),
                const SizedBox(width: 5),
                const Expanded(
                  child: Text('Session Earnings',
                      style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,),),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: const Icon(Icons.close_rounded,
                      color: AppColors.grey, size: 13,),
                ),
              ],
            ),
            const Divider(color: AppColors.border, height: 10),
            _EarningRow(
              icon: Icons.diamond_rounded,
              color: AppColors.diamondBlue,
              label: 'Diamonds',
              value: _pkFmt(diamonds),
            ),
            const SizedBox(height: 6),
            _EarningRow(
              icon: Icons.monetization_on_rounded,
              color: AppColors.coinGold,
              label: 'Coins',
              value: _pkFmt(coins),
            ),
            const SizedBox(height: 6),
            _EarningRow(
              icon: Icons.attach_money_rounded,
              color: AppColors.success,
              label: 'Est. USD',
              value: '\$${(diamonds / 10000).toStringAsFixed(2)}',
            ),
            const Divider(color: AppColors.border, height: 10),
            const Text('70% host share',
                style: TextStyle(color: AppColors.grey, fontSize: 9),),
          ],
        ),
      ),
    );
  }
}

class _EarningRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _EarningRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 12),
        const SizedBox(width: 5),
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 10),),
        const Spacer(),
        Text(value,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w800, fontSize: 12,),),
      ],
    );
  }
}

// --- Beauty Panel -------------------------------------------------------------
class _PkBeautyPanel extends StatelessWidget {
  final double smoothing;
  final double whitening;
  final String selectedFilter;
  final ValueChanged<double> onSmoothing;
  final ValueChanged<double> onWhitening;
  final ValueChanged<String> onFilter;
  final VoidCallback onClose;

  const _PkBeautyPanel({
    required this.smoothing,
    required this.whitening,
    required this.selectedFilter,
    required this.onSmoothing,
    required this.onWhitening,
    required this.onFilter,
    required this.onClose,
  });

  static const _filters = [
    {'id': 'none', 'label': 'None', 'emoji': '?'},
    {'id': 'warm', 'label': 'Warm', 'emoji': '??'},
    {'id': 'cool', 'label': 'Cool', 'emoji': '??'},
    {'id': 'vivid', 'label': 'Vivid', 'emoji': '??'},
    {'id': 'rose', 'label': 'Rose', 'emoji': '??'},
    {'id': 'noir', 'label': 'Noir', 'emoji': '??'},
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 80,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.92),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: const Border(
              top: BorderSide(color: AppColors.border, width: 0.5),),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.face_retouching_natural,
                    color: AppColors.giftPink, size: 16,),
                const SizedBox(width: 6),
                const Text('Beauty',
                    style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,),),
                const Spacer(),
                GestureDetector(
                  onTap: onClose,
                  child: const Icon(Icons.close_rounded,
                      color: AppColors.grey, size: 18,),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _BeautySliderRow(
              label: 'Smooth',
              value: smoothing,
              color: AppColors.giftPink,
              onChanged: onSmoothing,
            ),
            const SizedBox(height: 8),
            _BeautySliderRow(
              label: 'Whiten',
              value: whitening,
              color: AppColors.white,
              onChanged: onWhitening,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                itemBuilder: (_, i) {
                  final f = _filters[i];
                  final sel = selectedFilter == f['id'];
                  return GestureDetector(
                    onTap: () => onFilter(f['id']!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 56,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: sel
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: sel ? AppColors.primary : AppColors.border,
                          width: sel ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(f['emoji']!,
                              style: const TextStyle(fontSize: 18),),
                          Text(f['label']!,
                              style: TextStyle(
                                  color:
                                      sel ? AppColors.primary : AppColors.grey,
                                  fontSize: 9,
                                  fontWeight:
                                      sel ? FontWeight.w700 : FontWeight.w400,),),
                        ],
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

class _BeautySliderRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;

  const _BeautySliderRow({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 52,
          child: Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 11,),),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: color,
              inactiveTrackColor: AppColors.border,
              thumbColor: color,
              overlayColor: color.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: value,
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 30,
          child: Text('${(value * 100).toInt()}',
              style: TextStyle(
                  color: color, fontSize: 10, fontWeight: FontWeight.w700,),
              textAlign: TextAlign.right,),
        ),
      ],
    );
  }
}

// --- Music Panel --------------------------------------------------------------
class _PkMusicPanel extends StatelessWidget {
  final bool isPlaying;
  final double volume;
  final String currentTrack;
  final VoidCallback onToggle;
  final ValueChanged<double> onVolume;
  final ValueChanged<String> onTrack;
  final VoidCallback onClose;

  const _PkMusicPanel({
    required this.isPlaying,
    required this.volume,
    required this.currentTrack,
    required this.onToggle,
    required this.onVolume,
    required this.onTrack,
    required this.onClose,
  });

  static const _tracks = [
    'Blinding Lights',
    'Stay',
    'Levitating',
    'Peaches',
    'Good 4 U',
    'Montero',
    'Kiss Me More',
    'Butter',
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 80,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.92),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: const Border(
              top: BorderSide(color: AppColors.border, width: 0.5),),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.music_note_rounded,
                    color: AppColors.pkBlue, size: 16,),
                const SizedBox(width: 6),
                const Text('Background Music',
                    style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,),),
                const Spacer(),
                GestureDetector(
                  onTap: onClose,
                  child: const Icon(Icons.close_rounded,
                      color: AppColors.grey, size: 18,),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Now playing row
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onToggle,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        gradient: AppColors.pkGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(currentTrack,
                            style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,),
                        const Text('Background Music',
                            style:
                                TextStyle(color: AppColors.grey, fontSize: 10),),
                      ],
                    ),
                  ),
                  // Volume
                  const Icon(Icons.volume_up_rounded,
                      color: AppColors.grey, size: 14,),
                  SizedBox(
                    width: 80,
                    child: SliderTheme(
                      data: const SliderThemeData(
                        trackHeight: 2,
                        thumbShape:
                            RoundSliderThumbShape(enabledThumbRadius: 6),
                        overlayShape:
                            RoundSliderOverlayShape(overlayRadius: 12),
                        activeTrackColor: AppColors.pkBlue,
                        inactiveTrackColor: AppColors.border,
                        thumbColor: AppColors.pkBlue,
                      ),
                      child: Slider(
                        value: volume,
                        onChanged: onVolume,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Track list
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _tracks.length,
                itemBuilder: (_, i) {
                  final t = _tracks[i];
                  final sel = currentTrack == t;
                  return GestureDetector(
                    onTap: () => onTrack(t),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 80,
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: sel
                            ? AppColors.pkBlue.withValues(alpha: 0.2)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: sel ? AppColors.pkBlue : AppColors.border,
                          width: sel ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            sel && isPlaying
                                ? Icons.equalizer_rounded
                                : Icons.music_note_rounded,
                            color: sel ? AppColors.pkBlue : AppColors.grey,
                            size: 22,
                          ),
                          const SizedBox(height: 4),
                          Text(t,
                              style: TextStyle(
                                  color: sel
                                      ? AppColors.pkBlue
                                      : AppColors.textSecondary,
                                  fontSize: 9,
                                  fontWeight:
                                      sel ? FontWeight.w700 : FontWeight.w400,),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,),
                        ],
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

