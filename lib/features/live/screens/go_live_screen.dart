import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/models/live_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/live_controller.dart';

// --- Data ---------------------------------------------------------------------
const _voiceEffects = [
  {'id': 'original', 'label': 'Original', 'icon': '🎤'},
  {'id': 'male', 'label': 'Male', 'icon': '👨'},
  {'id': 'female', 'label': 'Female', 'icon': '👩'},
  {'id': 'child', 'label': 'Child', 'icon': '🧒'},
  {'id': 'robot', 'label': 'Robot', 'icon': '🤖'},
  {'id': 'echo', 'label': 'Echo', 'icon': '🔊'},
  {'id': 'reverb', 'label': 'Reverb', 'icon': '🎵'},
  {'id': 'monster', 'label': 'Monster', 'icon': '👹'},
  {'id': 'helium', 'label': 'Helium', 'icon': '🎈'},
  {'id': 'deep', 'label': 'Deep', 'icon': '🌊'},
  {'id': 'cave', 'label': 'Cave', 'icon': '🏔️'},
  {'id': 'chorus', 'label': 'Chorus', 'icon': '🎶'},
];

const _colorFilters = [
  {'id': 'none', 'label': 'None', 'emoji': '⭕', 'color': 0xFF888888},
  {'id': 'warm', 'label': 'Warm', 'emoji': '🌅', 'color': 0xFFFF8C42},
  {'id': 'cool', 'label': 'Cool', 'emoji': '❄️', 'color': 0xFF2575FC},
  {'id': 'vivid', 'label': 'Vivid', 'emoji': '🌈', 'color': 0xFFFF4D8D},
  {'id': 'vintage', 'label': 'Vintage', 'emoji': '📷', 'color': 0xFFCD7F32},
  {'id': 'noir', 'label': 'Noir', 'emoji': '🎬', 'color': 0xFF444444},
  {'id': 'rose', 'label': 'Rose', 'emoji': '🌸', 'color': 0xFFFF69B4},
  {'id': 'forest', 'label': 'Forest', 'emoji': '🌿', 'color': 0xFF228B22},
];

const _arEffects = [
  {'id': 'none', 'label': 'None', 'emoji': '⭕'},
  {'id': 'cat_ears', 'label': 'Cat Ears', 'emoji': '🐱'},
  {'id': 'bunny', 'label': 'Bunny', 'emoji': '🐰'},
  {'id': 'crown', 'label': 'Crown', 'emoji': '👑'},
  {'id': 'sunglasses', 'label': 'Sunglasses', 'emoji': '😎'},
  {'id': 'flowers', 'label': 'Flowers', 'emoji': '🌸'},
  {'id': 'stars', 'label': 'Stars', 'emoji': '⭐'},
  {'id': 'rainbow', 'label': 'Rainbow', 'emoji': '🌈'},
  {'id': 'fire', 'label': 'Fire', 'emoji': '🔥'},
  {'id': 'angel', 'label': 'Angel', 'emoji': '😇'},
  {'id': 'devil', 'label': 'Devil', 'emoji': '😈'},
  {'id': 'alien', 'label': 'Alien', 'emoji': '👽'},
];

const _stickers = [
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
];

const _soundEffects = [
  {'label': '?? Applause', 'id': 'applause'},
  {'label': '?? Laugh', 'id': 'laugh'},
  {'label': '?? Cheer', 'id': 'cheer'},
  {'label': '?? Boo', 'id': 'boo'},
  {'label': '?? Bell', 'id': 'bell'},
  {'label': '?? Boom', 'id': 'boom'},
  {'label': '?? Fanfare', 'id': 'fanfare'},
  {'label': '?? Gasp', 'id': 'gasp'},
];

const _bgMusicTracks = [
  {'title': 'Blinding Lights', 'artist': 'The Weeknd', 'emoji': '🎵'},
  {'title': 'Levitating', 'artist': 'Dua Lipa', 'emoji': '✨'},
  {'title': 'Stay', 'artist': 'Kid LAROI', 'emoji': '🎶'},
  {'title': 'Peaches', 'artist': 'Justin Bieber', 'emoji': '🍑'},
  {'title': 'Good 4 U', 'artist': 'Olivia Rodrigo', 'emoji': '💥'},
  {'title': 'Montero', 'artist': 'Lil Nas X', 'emoji': '🌈'},
  {'title': 'Kiss Me More', 'artist': 'Doja Cat', 'emoji': '💋'},
  {'title': 'Butter', 'artist': 'BTS', 'emoji': '🧈'},
];

// --- Screen -------------------------------------------------------------------
class GoLiveScreen extends StatefulWidget {
  const GoLiveScreen({super.key});
  @override
  State<GoLiveScreen> createState() => _GoLiveScreenState();
}

class _GoLiveScreenState extends State<GoLiveScreen>
    with TickerProviderStateMixin {
  late TabController _tabCtrl;
  late TabController _modeTabCtrl; // Live | Party bottom tabs
  final _titleCtrl = TextEditingController();

  // Setup
  LiveType _type = LiveType.public;
  bool _isPrivate = false;
  int _maxSeats = 8;
  final List<String> _selectedTags = [];

  // Party mode
  bool _partyIsVideo = false; // false = Voice, true = Video
  int _partyGridLayout = 0; // 0=2x2, 1=3x2, 2=3x3, 3=4x3, 4=5x3

  // Beauty
  bool _beautyOn = false;
  double _smoothing = 0.5;
  double _whitening = 0.3;
  double _rosiness = 0.2;
  double _sharpening = 0.4;
  double _eyeEnlarge = 0.2;
  double _faceSlim = 0.2;
  String _colorFilter = 'none';
  String _arEffect = 'none';
  final List<String> _activeStickers = [];

  // Audio
  String _voiceEffect = 'original';
  bool _musicOn = false;
  double _musicVolume = 0.7;
  String? _selectedTrack;
  bool _noiseCancel = true;
  bool _echoCancellation = true;
  bool _reverbOn = false;
  double _reverbLevel = 0.3;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _modeTabCtrl = TabController(length: 2, vsync: this);
    _modeTabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _modeTabCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<LiveController>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldExit = await Get.dialog<bool>(
          AlertDialog(
            backgroundColor: AppColors.surface,
            title: const Text(
              'Cancel Setup?',
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: const Text(
              'Are you sure you want to cancel the live stream setup?',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text(
                  'Stay',
                  style: TextStyle(color: AppColors.grey),
                ),
              ),
              TextButton(
                onPressed: () => Get.back(result: true),
                child: const Text(
                  'Cancel Setup',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
        );
        if (shouldExit == true) Get.back();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Go Live'),
          leading: IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Get.back(),
          ),
        ),
        body: Column(
          children: [
            _CameraPreview(
              beautyOn: _beautyOn,
              arEffect: _arEffect,
              colorFilter: _colorFilter,
              stickers: _activeStickers,
              onFlip: () => setState(() {}),
            ),
            // Tab bar
            Container(
              color: AppColors.surface,
              child: TabBar(
                controller: _tabCtrl,
                indicatorColor: AppColors.primary,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.grey,
                labelStyle:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                tabs: const [
                  Tab(text: 'Setup'),
                  Tab(text: '✨ Beauty'),
                  Tab(text: '🎵 Audio'),
                  Tab(text: '🎭 Effects'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _SetupTab(
                    titleCtrl: _titleCtrl,
                    selectedType: _type,
                    isPrivate: _isPrivate,
                    maxSeats: _maxSeats,
                    selectedTags: _selectedTags,
                    onTypeChanged: (t) => setState(() => _type = t),
                    onPrivateChanged: (v) => setState(() => _isPrivate = v),
                    onSeatsChanged: (s) => setState(() => _maxSeats = s),
                    onTagToggle: (tag) => setState(() {
                      _selectedTags.contains(tag)
                          ? _selectedTags.remove(tag)
                          : _selectedTags.add(tag);
                    }),
                  ),
                  _BeautyTab(
                    beautyOn: _beautyOn,
                    smoothing: _smoothing,
                    whitening: _whitening,
                    rosiness: _rosiness,
                    sharpening: _sharpening,
                    eyeEnlarge: _eyeEnlarge,
                    faceSlim: _faceSlim,
                    colorFilter: _colorFilter,
                    onBeautyToggle: (v) => setState(() => _beautyOn = v),
                    onSmoothing: (v) => setState(() => _smoothing = v),
                    onWhitening: (v) => setState(() => _whitening = v),
                    onRosiness: (v) => setState(() => _rosiness = v),
                    onSharpening: (v) => setState(() => _sharpening = v),
                    onEyeEnlarge: (v) => setState(() => _eyeEnlarge = v),
                    onFaceSlim: (v) => setState(() => _faceSlim = v),
                    onFilterSelect: (f) => setState(() => _colorFilter = f),
                  ),
                  _AudioTab(
                    voiceEffect: _voiceEffect,
                    musicOn: _musicOn,
                    musicVolume: _musicVolume,
                    selectedTrack: _selectedTrack,
                    noiseCancel: _noiseCancel,
                    echoCancellation: _echoCancellation,
                    reverbOn: _reverbOn,
                    reverbLevel: _reverbLevel,
                    onVoiceEffect: (e) => setState(() => _voiceEffect = e),
                    onMusicToggle: (v) => setState(() => _musicOn = v),
                    onVolumeChange: (v) => setState(() => _musicVolume = v),
                    onTrackSelect: (t) => setState(() => _selectedTrack = t),
                    onNoiseCancelToggle: (v) =>
                        setState(() => _noiseCancel = v),
                    onEchoToggle: (v) => setState(() => _echoCancellation = v),
                    onReverbToggle: (v) => setState(() => _reverbOn = v),
                    onReverbLevel: (v) => setState(() => _reverbLevel = v),
                  ),
                  _EffectsTab(
                    arEffect: _arEffect,
                    activeStickers: _activeStickers,
                    onArEffect: (e) => setState(() => _arEffect = e),
                    onStickerAdd: (s) => setState(() {
                      if (!_activeStickers.contains(s)) _activeStickers.add(s);
                    }),
                    onStickerRemove: (s) =>
                        setState(() => _activeStickers.remove(s)),
                  ),
                ],
              ),
            ),
            // -- Big Go Live button at bottom ------------------------------
            _LivePartyTabBar(
              tabCtrl: _modeTabCtrl,
              isPartyMode: _modeTabCtrl.index == 1,
              partyIsVideo: _partyIsVideo,
              partyGridLayout: _partyGridLayout,
              onGoLive: () => _startLive(ctrl),
              onHoldParty: () => _startParty(ctrl),
              onPartyModeToggle: (isVideo) =>
                  setState(() => _partyIsVideo = isVideo),
              onGridLayoutChange: (idx) =>
                  setState(() => _partyGridLayout = idx),
            ),
          ],
        ),
      ), // PopScope
    );
  }

  Future<void> _startLive(LiveController ctrl) async {
    // Validate title first
    if (_titleCtrl.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a stream title',
        backgroundColor: AppColors.error,
      );
      return;
    }

    // Sanitize title � strip HTML/script injection characters
    final sanitizedTitle =
        _titleCtrl.text.trim().replaceAll(RegExp('[<>"\u0027&]'), '').trim();
    if (sanitizedTitle.isEmpty) {
      Get.snackbar(
        'Error',
        'Stream title contains invalid characters',
        backgroundColor: AppColors.error,
      );
      return;
    }

    // Level 5 requirement � enforced in both mock and production
    try {
      final authCtrl = Get.find<AuthController>();
      final user = authCtrl.currentUser.value;
      if (user != null && user.level < 5) {
        _showLevelRequirementDialog(user.level);
        return;
      }
    } catch (_) {}

    await ctrl.startLive(
      title: sanitizedTitle,
      type: _type,
      password: _isPrivate ? 'private' : null,
    );
    Get.offNamed(AppRoutes.watchLive, arguments: ctrl.currentLive.value);
  }

  Future<void> _startParty(LiveController ctrl) async {
    // Use title or default
    final title = _titleCtrl.text.trim().isEmpty
        ? 'Party Room'
        : _titleCtrl.text.trim().replaceAll(RegExp('[<>"\u0027&]'), '').trim();

    await ctrl.startLive(
      title: title,
      type: _partyIsVideo ? LiveType.videoRoom : LiveType.audioRoom,
      password: _isPrivate ? 'private' : null,
    );
    Get.offNamed(AppRoutes.partyRoom);
  }

  void _showLevelRequirementDialog(int currentLevel) {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('??', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              const Text(
                'Level 5 Required',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You need to reach Level 5 to go live.\nYou are currently Level $currentLevel.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Watch streams, chat, and send gifts to earn XP and level up!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.grey, fontSize: 12),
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
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        Get.toNamed(AppRoutes.levelRewards);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Level Up',
                          textAlign: TextAlign.center,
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
      ),
    );
  }
}

// --- Camera Preview -----------------------------------------------------------
class _CameraPreview extends StatelessWidget {
  final bool beautyOn;
  final String arEffect, colorFilter;
  final List<String> stickers;
  final VoidCallback? onFlip;
  const _CameraPreview({
    required this.beautyOn,
    required this.arEffect,
    required this.colorFilter,
    required this.stickers,
    this.onFlip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A0A2E), Color(0xFF0D0D1A)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.videocam_rounded, size: 44, color: AppColors.grey),
                  SizedBox(height: 6),
                  Text(
                    'Camera Preview',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Color filter overlay
          if (colorFilter != 'none')
            Positioned.fill(
              child: Container(
                color: Color(
                  _colorFilters.firstWhere(
                    (f) => f['id'] == colorFilter,
                    orElse: () => {'color': 0x00000000},
                  )['color'] as int,
                ).withValues(alpha: 0.25),
              ),
            ),
          // AR effect badge
          if (arEffect != 'none')
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.overlay,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _arEffects.firstWhere(
                        (e) => e['id'] == arEffect,
                        orElse: () => {'emoji': '⭕'},
                      )['emoji'] as String,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _arEffects.firstWhere(
                        (e) => e['id'] == arEffect,
                        orElse: () => {'label': ''},
                      )['label'] as String,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // Beauty badge
          if (beautyOn)
            Positioned(
              top: 12,
              right: 60,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.face_retouching_natural,
                      color: AppColors.white,
                      size: 13,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Beauty',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // Active stickers
          if (stickers.isNotEmpty)
            Positioned(
              bottom: 12,
              left: 12,
              child: Row(
                children: stickers
                    .take(6)
                    .map((s) => Text(s, style: const TextStyle(fontSize: 22)))
                    .toList(),
              ),
            ),
          // Camera controls
          Positioned(
            bottom: 12,
            right: 12,
            child: Row(
              children: [
                _CamBtn(
                  icon: Icons.flip_camera_ios_rounded,
                  onTap: onFlip ?? () {},
                ),
                const SizedBox(width: 8),
                _CamBtn(
                    icon: Icons.flash_off_rounded,
                    onTap: () {
                      Get.snackbar('Flash',
                          'Flash toggle is not supported in preview mode.',
                          backgroundColor: AppColors.surface,
                          colorText: Colors.white);
                    }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Setup Tab ----------------------------------------------------------------
class _SetupTab extends StatelessWidget {
  final TextEditingController titleCtrl;
  final LiveType selectedType;
  final bool isPrivate;
  final int maxSeats;
  final List<String> selectedTags;
  final ValueChanged<LiveType> onTypeChanged;
  final ValueChanged<bool> onPrivateChanged;
  final ValueChanged<int> onSeatsChanged;
  final ValueChanged<String> onTagToggle;

  const _SetupTab({
    required this.titleCtrl,
    required this.selectedType,
    required this.isPrivate,
    required this.maxSeats,
    required this.selectedTags,
    required this.onTypeChanged,
    required this.onPrivateChanged,
    required this.onSeatsChanged,
    required this.onTagToggle,
  });

  static const _types = [
    {
      'type': LiveType.public,
      'icon': Icons.videocam_rounded,
      'label': 'Video Live',
      'desc': 'Solo video stream',
      'color': AppColors.primary,
    },
    {
      'type': LiveType.audioRoom,
      'icon': Icons.mic_rounded,
      'label': 'Party Room',
      'desc': 'Multi-guest audio',
      'color': AppColors.secondary,
    },
    {
      'type': LiveType.videoRoom,
      'icon': Icons.video_camera_front_rounded,
      'label': 'Video Room',
      'desc': 'Multi-guest video',
      'color': AppColors.pkBlue,
    },
    {
      'type': LiveType.pkBattle,
      'icon': Icons.sports_kabaddi_rounded,
      'label': 'PK Battle',
      'desc': '1v1 challenge',
      'color': AppColors.pkPurple,
    },
  ];

  static const _tags = [
    'Music',
    'Gaming',
    'Dance',
    'Chat',
    'Cooking',
    'Art',
    'Fitness',
    'Travel',
    'Comedy',
    'Education',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -- Cover Photo ----------------------------------------------
          const _Label('Cover Photo'),
          GestureDetector(
            onTap: () => Get.snackbar(
              '?? Cover Photo',
              'Tap to select a cover photo from your gallery',
              backgroundColor: AppColors.surface,
              colorText: AppColors.white,
            ),
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.border,
                  style: BorderStyle.solid,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 80,
                    height: 100,
                    decoration: const BoxDecoration(
                      color: AppColors.inputFill,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_rounded,
                          color: AppColors.primary,
                          size: 28,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Add Cover',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Add a cover photo',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'An attractive cover photo brings more viewers to your stream',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.grey,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const _Label('Stream Title'),
          TextField(
            controller: titleCtrl,
            style: const TextStyle(color: AppColors.white),
            maxLength: 60,
            decoration: InputDecoration(
              hintText:
                  'Say something... (e.g. "Chat with me" or "Music night")',
              hintStyle: const TextStyle(color: AppColors.hintText),
              filled: true,
              fillColor: AppColors.inputFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              counterStyle: const TextStyle(color: AppColors.textSecondary),
              suffixIcon: const Icon(
                Icons.edit_rounded,
                color: AppColors.grey,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const _Label('Live Mode'),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _types.length,
            itemBuilder: (_, i) {
              final opt = _types[i];
              final sel = selectedType == opt['type'];
              final color = opt['color'] as Color;
              return GestureDetector(
                onTap: () => onTypeChanged(opt['type'] as LiveType),
                child: Container(
                  decoration: BoxDecoration(
                    color:
                        sel ? color.withValues(alpha: 0.15) : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: sel ? color : AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        opt['icon'] as IconData,
                        color: sel ? color : AppColors.grey,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opt['label'] as String,
                            style: TextStyle(
                              color: sel ? color : AppColors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (opt.containsKey('desc'))
                            Text(
                              opt['desc'] as String,
                              style: TextStyle(
                                color: sel
                                    ? color.withValues(alpha: 0.7)
                                    : AppColors.hintText,
                                fontSize: 9,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (selectedType == LiveType.audioRoom ||
              selectedType == LiveType.videoRoom) ...[
            const SizedBox(height: 16),
            const _Label('Max Seats'),
            Row(
              children: [2, 4, 6, 8, 16].map((s) {
                final sel = maxSeats == s;
                return GestureDetector(
                  onTap: () => onSeatsChanged(s),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.primaryGradient : null,
                      color: sel ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: sel ? AppColors.transparent : AppColors.border,
                      ),
                    ),
                    child: Text(
                      '$s',
                      style: TextStyle(
                        color: sel ? AppColors.white : AppColors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 16),
          _ToggleTile(
            icon: Icons.lock_outline_rounded,
            title: 'Private Stream',
            subtitle: 'Only invited users can join',
            value: isPrivate,
            onChanged: onPrivateChanged,
          ),
          const SizedBox(height: 16),
          const _Label('Tags (Category)'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tags.map((tag) {
              final sel = selectedTags.contains(tag);
              return GestureDetector(
                onTap: () => onTagToggle(tag),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: sel ? AppColors.primaryGradient : null,
                    color: sel ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: sel ? AppColors.transparent : AppColors.border,
                    ),
                  ),
                  child: Text(
                    '#$tag',
                    style: TextStyle(
                      color: sel ? AppColors.white : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Share before going live
          const _Label('Share Before Going Live'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Text(
                  'Invite friends to watch your stream:',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                ...[
                  {
                    'icon': Icons.chat_rounded,
                    'color': const Color(0xFF25D366),
                    'label': 'WA',
                  },
                  {
                    'icon': Icons.facebook_rounded,
                    'color': const Color(0xFF1877F2),
                    'label': 'FB',
                  },
                  {
                    'icon': Icons.link_rounded,
                    'color': AppColors.grey,
                    'label': 'Link',
                  },
                ].map(
                  (p) => GestureDetector(
                    onTap: () => Get.snackbar(
                      '?? Shared',
                      'Link shared via ${p['label']}!',
                      backgroundColor: AppColors.surface,
                      colorText: AppColors.white,
                    ),
                    child: Container(
                      margin: const EdgeInsets.only(left: 8),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: (p['color'] as Color).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: (p['color'] as Color).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Icon(
                        p['icon'] as IconData,
                        color: p['color'] as Color,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Beauty Tab ---------------------------------------------------------------
class _BeautyTab extends StatelessWidget {
  final bool beautyOn;
  final double smoothing, whitening, rosiness, sharpening, eyeEnlarge, faceSlim;
  final String colorFilter;
  final ValueChanged<bool> onBeautyToggle;
  final ValueChanged<double> onSmoothing,
      onWhitening,
      onRosiness,
      onSharpening,
      onEyeEnlarge,
      onFaceSlim;
  final ValueChanged<String> onFilterSelect;

  const _BeautyTab({
    required this.beautyOn,
    required this.smoothing,
    required this.whitening,
    required this.rosiness,
    required this.sharpening,
    required this.eyeEnlarge,
    required this.faceSlim,
    required this.colorFilter,
    required this.onBeautyToggle,
    required this.onSmoothing,
    required this.onWhitening,
    required this.onRosiness,
    required this.onSharpening,
    required this.onEyeEnlarge,
    required this.onFaceSlim,
    required this.onFilterSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Master toggle
          _ToggleTile(
            icon: Icons.face_retouching_natural,
            title: 'Beauty Mode',
            subtitle: 'Real-time skin enhancement',
            value: beautyOn,
            onChanged: onBeautyToggle,
          ),
          const SizedBox(height: 20),

          if (beautyOn) ...[
            // -- Retouching sliders --------------------------------------
            const _Label('Retouching'),
            _BeautySlider(
              label: '? Smoothing',
              value: smoothing,
              color: AppColors.primary,
              onChanged: onSmoothing,
            ),
            _BeautySlider(
              label: '? Whitening',
              value: whitening,
              color: AppColors.white,
              onChanged: onWhitening,
            ),
            _BeautySlider(
              label: '?? Rosiness',
              value: rosiness,
              color: AppColors.giftPink,
              onChanged: onRosiness,
            ),
            _BeautySlider(
              label: '?? Sharpening',
              value: sharpening,
              color: AppColors.secondary,
              onChanged: onSharpening,
            ),
            const SizedBox(height: 16),

            // -- Face reshape --------------------------------------------
            const _Label('Face Reshape'),
            _BeautySlider(
              label: '??? Eye Enlarge',
              value: eyeEnlarge,
              color: AppColors.diamondBlue,
              onChanged: onEyeEnlarge,
            ),
            _BeautySlider(
              label: '? Face Slim',
              value: faceSlim,
              color: AppColors.pkPurple,
              onChanged: onFaceSlim,
            ),
            const SizedBox(height: 20),

            // -- Color filters -------------------------------------------
            const _Label('Color Filters'),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _colorFilters.length,
                itemBuilder: (_, i) {
                  final f = _colorFilters[i];
                  final sel = colorFilter == f['id'];
                  final color = Color(f['color'] as int);
                  return GestureDetector(
                    onTap: () => onFilterSelect(f['id'] as String),
                    child: Container(
                      width: 64,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: sel
                            ? color.withValues(alpha: 0.2)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sel ? color : AppColors.border,
                          width: sel ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            f['emoji'] as String,
                            style: const TextStyle(fontSize: 22),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            f['label'] as String,
                            style: TextStyle(
                              color: sel ? color : AppColors.grey,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ] else
            const _DisabledHint(
              icon: Icons.face_retouching_off,
              text: 'Enable Beauty Mode to access retouching tools',
            ),
        ],
      ),
    );
  }
}

// --- Audio Tab ----------------------------------------------------------------
class _AudioTab extends StatelessWidget {
  final String voiceEffect;
  final bool musicOn, noiseCancel, echoCancellation, reverbOn;
  final double musicVolume, reverbLevel;
  final String? selectedTrack;
  final ValueChanged<String> onVoiceEffect, onTrackSelect;
  final ValueChanged<bool> onMusicToggle,
      onNoiseCancelToggle,
      onEchoToggle,
      onReverbToggle;
  final ValueChanged<double> onVolumeChange, onReverbLevel;

  const _AudioTab({
    required this.voiceEffect,
    required this.musicOn,
    required this.musicVolume,
    required this.selectedTrack,
    required this.noiseCancel,
    required this.echoCancellation,
    required this.reverbOn,
    required this.reverbLevel,
    required this.onVoiceEffect,
    required this.onMusicToggle,
    required this.onVolumeChange,
    required this.onTrackSelect,
    required this.onNoiseCancelToggle,
    required this.onEchoToggle,
    required this.onReverbToggle,
    required this.onReverbLevel,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -- Voice effects ---------------------------------------------
          const _Label('Voice Effects'),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.88,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: _voiceEffects.length,
            itemBuilder: (_, i) {
              final e = _voiceEffects[i];
              final sel = voiceEffect == e['id'];
              return GestureDetector(
                onTap: () => onVoiceEffect(e['id'] as String),
                child: Container(
                  decoration: BoxDecoration(
                    color: sel
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: sel ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        e['icon'] as String,
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        e['label'] as String,
                        style: TextStyle(
                          color:
                              sel ? AppColors.primary : AppColors.textSecondary,
                          fontSize: 10,
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // -- Audio enhancements ----------------------------------------
          const _Label('Audio Enhancements'),
          _ToggleTile(
            icon: Icons.noise_control_off_rounded,
            title: 'Noise Cancellation',
            subtitle: 'Remove background noise',
            value: noiseCancel,
            onChanged: onNoiseCancelToggle,
          ),
          const SizedBox(height: 8),
          _ToggleTile(
            icon: Icons.speaker_rounded,
            title: 'Echo Cancellation',
            subtitle: 'Prevent audio feedback',
            value: echoCancellation,
            onChanged: onEchoToggle,
          ),
          const SizedBox(height: 8),
          _ToggleTile(
            icon: Icons.surround_sound_rounded,
            title: 'Reverb',
            subtitle: 'Add room reverb effect',
            value: reverbOn,
            onChanged: onReverbToggle,
          ),
          if (reverbOn) ...[
            const SizedBox(height: 8),
            _BeautySlider(
              label: '?? Reverb Level',
              value: reverbLevel,
              color: AppColors.secondary,
              onChanged: onReverbLevel,
            ),
          ],
          const SizedBox(height: 20),

          // -- Background music ------------------------------------------
          const _Label('Background Music'),
          _ToggleTile(
            icon: Icons.music_note_rounded,
            title: 'Background Music',
            subtitle: 'Play music during stream',
            value: musicOn,
            onChanged: onMusicToggle,
          ),
          if (musicOn) ...[
            const SizedBox(height: 12),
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
                    child:
                        Slider(value: musicVolume, onChanged: onVolumeChange),
                  ),
                ),
                const Icon(
                  Icons.volume_up_rounded,
                  color: AppColors.white,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  '${(musicVolume * 100).round()}%',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Track list
            ..._bgMusicTracks.map((track) {
              final sel = selectedTrack == track['title'];
              return GestureDetector(
                onTap: () => onTrackSelect(track['title'] as String),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: sel
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: sel ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        track['emoji'] as String,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track['title'] as String,
                              style: TextStyle(
                                color:
                                    sel ? AppColors.primary : AppColors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              track['artist'] as String,
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (sel)
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.pause_rounded,
                            color: AppColors.white,
                            size: 16,
                          ),
                        )
                      else
                        const Icon(
                          Icons.play_circle_outline_rounded,
                          color: AppColors.grey,
                          size: 26,
                        ),
                    ],
                  ),
                ),
              );
            }),
          ],
          const SizedBox(height: 20),

          // -- Sound effects ---------------------------------------------
          const _Label('Sound Effects'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _soundEffects
                .map(
                  (e) => GestureDetector(
                    onTap: () => Get.snackbar(
                      '?? ${e['label']}',
                      'Sound effect played!',
                      snackPosition: SnackPosition.TOP,
                      backgroundColor: AppColors.surface,
                      colorText: AppColors.white,
                      duration: const Duration(seconds: 1),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        e['label'] as String,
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
        ],
      ),
    );
  }
}

// --- Effects Tab --------------------------------------------------------------
class _EffectsTab extends StatelessWidget {
  final String arEffect;
  final List<String> activeStickers;
  final ValueChanged<String> onArEffect;
  final ValueChanged<String> onStickerAdd, onStickerRemove;

  const _EffectsTab({
    required this.arEffect,
    required this.activeStickers,
    required this.onArEffect,
    required this.onStickerAdd,
    required this.onStickerRemove,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -- AR Effects ------------------------------------------------
          const _Label('AR Face Effects'),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.9,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: _arEffects.length,
            itemBuilder: (_, i) {
              final e = _arEffects[i];
              final sel = arEffect == e['id'];
              return GestureDetector(
                onTap: () => onArEffect(e['id'] as String),
                child: Container(
                  decoration: BoxDecoration(
                    color: sel
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: sel ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        e['emoji'] as String,
                        style: const TextStyle(fontSize: 26),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        e['label'] as String,
                        style: TextStyle(
                          color: sel ? AppColors.primary : AppColors.grey,
                          fontSize: 9,
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // -- Stickers --------------------------------------------------
          const _Label('Stickers'),
          if (activeStickers.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Active Stickers',
                    style: TextStyle(color: AppColors.grey, fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: activeStickers
                        .map(
                          (s) => GestureDetector(
                            onTap: () => onStickerRemove(s),
                            child: Stack(
                              children: [
                                Text(s, style: const TextStyle(fontSize: 28)),
                                Positioned(
                                  top: -2,
                                  right: -2,
                                  child: Container(
                                    width: 14,
                                    height: 14,
                                    decoration: const BoxDecoration(
                                      color: AppColors.error,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      color: AppColors.white,
                                      size: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _stickers
                .map(
                  (s) => GestureDetector(
                    onTap: () => onStickerAdd(s),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: activeStickers.contains(s)
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: activeStickers.contains(s)
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Center(
                        child: Text(s, style: const TextStyle(fontSize: 26)),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),

          // -- Special effects info --------------------------------------
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.white,
                  size: 24,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Special Effects',
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Exclusive effects unlock at VIP Level 3+',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.lock_rounded, color: AppColors.grey, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Shared helpers -----------------------------------------------------------
class _BeautySlider extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;
  const _BeautySlider({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: color,
                inactiveTrackColor: AppColors.border,
                thumbColor: color,
                trackHeight: 3,
                overlayColor: color.withValues(alpha: 0.2),
              ),
              child: Slider(value: value, onChanged: onChanged),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '${(value * 100).round()}%',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.grey, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppColors.primary,
            ),
          ],
        ),
      );
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}

class _DisabledHint extends StatelessWidget {
  final IconData icon;
  final String text;
  const _DisabledHint({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(icon, size: 56, color: AppColors.border),
              const SizedBox(height: 14),
              Text(
                text,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}

class _CamBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CamBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: AppColors.overlay,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.white, size: 18),
        ),
      );
}

// --- Live / Party Tab Bar (bottom switcher matching Poppo Live) ---------------
class _LivePartyTabBar extends StatelessWidget {
  final TabController tabCtrl;
  final bool isPartyMode;
  final bool partyIsVideo;
  final int partyGridLayout;
  final VoidCallback onGoLive;
  final VoidCallback onHoldParty;
  final ValueChanged<bool> onPartyModeToggle;
  final ValueChanged<int> onGridLayoutChange;

  const _LivePartyTabBar({
    required this.tabCtrl,
    required this.isPartyMode,
    required this.partyIsVideo,
    required this.partyGridLayout,
    required this.onGoLive,
    required this.onHoldParty,
    required this.onPartyModeToggle,
    required this.onGridLayoutChange,
  });

  // Grid layout icons: each is a mini grid representation
  static const _gridLayouts = [
    {'cols': 2, 'rows': 2, 'label': '2×2', 'seats': 4},
    {'cols': 3, 'rows': 2, 'label': '3×2', 'seats': 6},
    {'cols': 3, 'rows': 3, 'label': '3×3', 'seats': 9},
    {'cols': 4, 'rows': 3, 'label': '4×3', 'seats': 12},
    {'cols': 5, 'rows': 3, 'label': '5×3', 'seats': 15, 'isNew': true},
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Party-specific controls (only shown in Party mode)
            if (isPartyMode) ...[
              const SizedBox(height: 12),
              // Video / Voice toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ModeToggleBtn(
                    label: 'Video',
                    isSelected: partyIsVideo,
                    onTap: () => onPartyModeToggle(true),
                  ),
                  const SizedBox(width: 12),
                  _ModeToggleBtn(
                    label: 'Voice',
                    isSelected: !partyIsVideo,
                    onTap: () => onPartyModeToggle(false),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Grid layout selector
              SizedBox(
                height: 56,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _gridLayouts.length,
                  itemBuilder: (_, i) {
                    final layout = _gridLayouts[i];
                    final isSelected = partyGridLayout == i;
                    final isNew = layout['isNew'] as bool? ?? false;
                    return GestureDetector(
                      onTap: () => onGridLayoutChange(i),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 12),
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary.withValues(alpha: 0.15)
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: _GridIcon(
                                cols: layout['cols'] as int,
                                rows: layout['rows'] as int,
                                isSelected: isSelected,
                              ),
                            ),
                          ),
                          if (isNew)
                            Positioned(
                              top: -4,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.error,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'New',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Action row: settings + main button + more
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  // Settings / flip
                  _QuickBtn(
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    onTap: () {},
                  ),
                  const SizedBox(width: 12),
                  // Main action button
                  Expanded(
                    child: GestureDetector(
                      onTap: isPartyMode ? onHoldParty : onGoLive,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: isPartyMode
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xFF6A11CB),
                                    Color(0xFF2575FC),
                                  ],
                                )
                              : AppColors.liveGradient,
                          borderRadius: BorderRadius.circular(26),
                          boxShadow: [
                            BoxShadow(
                              color: (isPartyMode
                                      ? const Color(0xFF6A11CB)
                                      : AppColors.primary)
                                  .withValues(alpha: 0.5),
                              blurRadius: 16,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isPartyMode ? Icons.people_rounded : Icons.circle,
                              color: AppColors.white,
                              size: isPartyMode ? 20 : 10,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isPartyMode ? 'Hold a party' : 'Go live',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // More options
                  _QuickBtn(
                    icon: Icons.more_horiz_rounded,
                    label: 'More',
                    onTap: () {},
                  ),
                ],
              ),
            ),
            // Live | Party tab switcher
            Container(
              decoration: const BoxDecoration(
                border: Border(
                    top: BorderSide(color: AppColors.border, width: 0.5)),
              ),
              child: TabBar(
                controller: tabCtrl,
                indicatorColor: AppColors.white,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.label,
                labelColor: AppColors.white,
                unselectedLabelColor: AppColors.grey,
                labelStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(text: 'Live'),
                  Tab(text: 'Party'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Mode Toggle Button -------------------------------------------------------
class _ModeToggleBtn extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _ModeToggleBtn(
      {required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                )
              : null,
          color: isSelected ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.grey,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// --- Grid Icon (mini grid visualization) -------------------------------------
class _GridIcon extends StatelessWidget {
  final int cols;
  final int rows;
  final bool isSelected;
  const _GridIcon(
      {required this.cols, required this.rows, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        rows,
        (r) => Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              cols,
              (c) => Container(
                width: (36 / cols) - 2,
                height: (36 / rows) - 2,
                margin: const EdgeInsets.only(right: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.6)
                      : AppColors.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- Quick Button (shared) ---------------------------------------------------

class _QuickBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, color: AppColors.white, size: 22),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
