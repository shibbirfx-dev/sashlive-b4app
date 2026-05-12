import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Duet Reel Screen - Side-by-side recording with existing reel
class DuetReelScreen extends StatefulWidget {
  const DuetReelScreen({super.key});
  @override
  State<DuetReelScreen> createState() => _DuetReelScreenState();
}

class _DuetReelScreenState extends State<DuetReelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedLayout = 'side_by_side';
  bool _isRecording = false;
  bool _isMuted = false;
  bool _isCameraFlipped = false;
  double _myVolume = 1.0;
  double _originalVolume = 0.7;
  int _recordingDuration = 0; // in seconds
  Timer? _recordingTimer;
  static const int _maxDuration = 30; // 30 seconds max for duet

  // The original reel being dueted
  final _originalReel = MockData.posts.firstWhere(
    (p) => p.type.name == 'reel',
    orElse: () => MockData.posts.first,
  );

  static const _layouts = [
    {
      'id': 'side_by_side',
      'label': 'Side by Side',
      'icon': Icons.view_column_rounded,
    },
    {
      'id': 'top_bottom',
      'label': 'Top & Bottom',
      'icon': Icons.view_stream_rounded,
    },
    {'id': 'react', 'label': 'React', 'icon': Icons.picture_in_picture_rounded},
    {
      'id': 'green_screen',
      'label': 'Green Screen',
      'icon': Icons.layers_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _recordingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            _buildTopBar(),
            // Preview area
            Expanded(child: _buildPreview()),
            // Controls
            _buildControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child:
                const Icon(Icons.close_rounded, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          const Text(
            'Duet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',
            ),
          ),
          const Spacer(),
          // Duration indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _isRecording
                  ? AppColors.error.withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isRecording ? AppColors.error : Colors.white54,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isRecording)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                if (_isRecording) const SizedBox(width: 6),
                Text(
                  '${_recordingDuration}s / ${_maxDuration}s',
                  style: TextStyle(
                    color: _isRecording ? AppColors.error : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Layout selector
          GestureDetector(
            onTap: () => _showLayoutSheet(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.view_column_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _layouts.firstWhere(
                        (l) => l['id'] == _selectedLayout)['label'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: _selectedLayout == 'side_by_side'
            ? Row(
                children: [
                  Expanded(child: _OriginalReelPreview(reel: _originalReel)),
                  Container(width: 2, color: Colors.black),
                  Expanded(
                      child: _MyCameraPreview(isFlipped: _isCameraFlipped)),
                ],
              )
            : _selectedLayout == 'top_bottom'
                ? Column(
                    children: [
                      Expanded(
                          child: _OriginalReelPreview(reel: _originalReel)),
                      Container(height: 2, color: Colors.black),
                      Expanded(
                        child: _MyCameraPreview(isFlipped: _isCameraFlipped),
                      ),
                    ],
                  )
                : _selectedLayout == 'react'
                    ? Stack(
                        children: [
                          _OriginalReelPreview(reel: _originalReel),
                          Positioned(
                            bottom: 16,
                            right: 16,
                            child: SizedBox(
                              width: 120,
                              height: 160,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: _MyCameraPreview(
                                    isFlipped: _isCameraFlipped),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Stack(
                        children: [
                          _MyCameraPreview(isFlipped: _isCameraFlipped),
                          Positioned.fill(
                            child: Opacity(
                              opacity: 0.5,
                              child: _OriginalReelPreview(reel: _originalReel),
                            ),
                          ),
                        ],
                      ),
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        children: [
          // Volume sliders
          Row(
            children: [
              const Icon(Icons.person_rounded, color: Colors.white54, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: AppColors.primary,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 6),
                    trackHeight: 3,
                  ),
                  child: Slider(
                    value: _myVolume,
                    onChanged: (v) => setState(() => _myVolume = v),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.music_note_rounded,
                color: Colors.white54,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.secondary,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: AppColors.secondary,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 6),
                    trackHeight: 3,
                  ),
                  child: Slider(
                    value: _originalVolume,
                    onChanged: (v) => setState(() => _originalVolume = v),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CtrlBtn(
                icon: _isCameraFlipped
                    ? Icons.flip_camera_ios_rounded
                    : Icons.flip_camera_android_rounded,
                label: 'Flip',
                onTap: () =>
                    setState(() => _isCameraFlipped = !_isCameraFlipped),
              ),
              _CtrlBtn(
                icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                label: _isMuted ? 'Unmute' : 'Mute',
                color: _isMuted ? AppColors.error : Colors.white,
                onTap: () => setState(() => _isMuted = !_isMuted),
              ),
              // Record button
              GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  if (_isRecording) {
                    // Stop recording
                    _recordingTimer?.cancel();
                    setState(() => _isRecording = false);
                    _showPublishSheet();
                  } else {
                    // Start recording
                    setState(() {
                      _isRecording = true;
                      _recordingDuration = 0;
                    });
                    _recordingTimer =
                        Timer.periodic(const Duration(seconds: 1), (t) {
                      if (!mounted) {
                        t.cancel();
                        return;
                      }
                      setState(() => _recordingDuration++);
                      if (_recordingDuration >= _maxDuration) {
                        t.cancel();
                        setState(() => _isRecording = false);
                        _showPublishSheet();
                      }
                    });
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _isRecording ? AppColors.error : Colors.white,
                      width: 4,
                    ),
                  ),
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: _isRecording ? 28 : 56,
                      height: _isRecording ? 28 : 56,
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius:
                            BorderRadius.circular(_isRecording ? 6 : 28),
                      ),
                    ),
                  ),
                ),
              ),
              _CtrlBtn(
                icon: Icons.auto_fix_high_rounded,
                label: 'Effects',
                onTap: () {},
              ),
              _CtrlBtn(
                icon: Icons.music_note_rounded,
                label: 'Sound',
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showLayoutSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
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
              'Choose Layout',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _layouts
                  .map(
                    (l) => GestureDetector(
                      onTap: () {
                        setState(() => _selectedLayout = l['id'] as String);
                        Get.back();
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: _selectedLayout == l['id']
                                  ? AppColors.primary.withValues(alpha: 0.2)
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _selectedLayout == l['id']
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: Icon(
                              l['icon'] as IconData,
                              color: _selectedLayout == l['id']
                                  ? AppColors.primary
                                  : AppColors.grey,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l['label'] as String,
                            style: TextStyle(
                              color: _selectedLayout == l['id']
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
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
    );
  }

  void _showPublishSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
            const SizedBox(height: 20),
            const Text('🎬', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text(
              'Duet Ready!',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your duet has been recorded. Ready to publish?',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                Get.back();
                Get.back();
                Get.snackbar(
                  '🎉 Duet Published!',
                  'Your duet reel has been published',
                  backgroundColor: AppColors.success.withValues(alpha: 0.9),
                  colorText: Colors.white,
                  duration: const Duration(seconds: 3),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Text(
                    'Publish Duet',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => Get.back(),
              child: const Text(
                'Discard',
                style: TextStyle(color: AppColors.error, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Original Reel Preview ----------------------------------------------------
class _OriginalReelPreview extends StatelessWidget {
  final PostModel reel;
  const _OriginalReelPreview({required this.reel});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          reel.mediaUrls.isNotEmpty
              ? reel.mediaUrls.first
              : 'https://picsum.photos/seed/duet/400/700',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFF1A1A1A),
            child: const Center(
              child: Icon(
                Icons.play_circle_outline_rounded,
                color: Colors.white38,
                size: 48,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 8,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              reel.userName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// --- My Camera Preview --------------------------------------------------------
class _MyCameraPreview extends StatelessWidget {
  final bool isFlipped;
  const _MyCameraPreview({required this.isFlipped});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: const Color(0xFF0D0D0D),
          child: const Center(
            child:
                Icon(Icons.videocam_rounded, color: Colors.white24, size: 48),
          ),
        ),
        Positioned(
          bottom: 8,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'You',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// --- Control Button -----------------------------------------------------------
class _CtrlBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _CtrlBtn({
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
