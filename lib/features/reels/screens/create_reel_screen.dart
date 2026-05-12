import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Create Reel Screen - Record or upload up to 30s with music overlay
class CreateReelScreen extends StatefulWidget {
  const CreateReelScreen({super.key});

  @override
  State<CreateReelScreen> createState() => _CreateReelScreenState();
}

class _CreateReelScreenState extends State<CreateReelScreen> {
  final _captionController = TextEditingController();
  String _selectedMusic = '';
  double _speed = 1.0;
  bool _isUploading = false;
  bool _hasVideo = false;
  bool _isRecording = false;
  int _recordingDuration = 0; // in seconds
  Timer? _recordingTimer;
  static const int _maxDuration = 30; // 30 seconds max

  final List<Map<String, dynamic>> _musicTracks = [
    {
      'id': 'm1',
      'title': 'Blinding Lights',
      'artist': 'The Weeknd',
      'duration': '3:20',
    },
    {
      'id': 'm2',
      'title': 'As It Was',
      'artist': 'Harry Styles',
      'duration': '2:37',
    },
    {
      'id': 'm3',
      'title': 'Flowers',
      'artist': 'Miley Cyrus',
      'duration': '3:21',
    },
    {
      'id': 'm4',
      'title': 'Anti-Hero',
      'artist': 'Taylor Swift',
      'duration': '3:20',
    },
    {'id': 'm5', 'title': 'Unholy', 'artist': 'Sam Smith', 'duration': '2:36'},
    {
      'id': 'm6',
      'title': 'Levitating',
      'artist': 'Dua Lipa',
      'duration': '3:23',
    },
    {'id': 'm7', 'title': 'Stay', 'artist': 'Kid LAROI', 'duration': '2:21'},
    {
      'id': 'm8',
      'title': 'Good 4 U',
      'artist': 'Olivia Rodrigo',
      'duration': '2:58',
    },
  ];

  final List<Map<String, dynamic>> _filters = [
    {'id': 'none', 'label': 'None', 'color': 0xFF9E9E9E},
    {'id': 'warm', 'label': 'Warm', 'color': 0xFFFF8C42},
    {'id': 'cool', 'label': 'Cool', 'color': 0xFF2575FC},
    {'id': 'vintage', 'label': 'Vintage', 'color': 0xFFCD7F32},
    {'id': 'vivid', 'label': 'Vivid', 'color': 0xFFFF4D8D},
    {'id': 'noir', 'label': 'Noir', 'color': 0xFF444444},
  ];

  String _selectedFilter = 'none';

  @override
  void dispose() {
    _captionController.dispose();
    _recordingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text('Create Reel', style: TextStyle(color: Colors.white)),
        actions: [
          if (_hasVideo)
            TextButton(
              onPressed: _isUploading ? null : _publish,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _isUploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Post',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: !_hasVideo ? _buildVideoSelector() : _buildEditor(),
    );
  }

  Widget _buildVideoSelector() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => setState(() => _hasVideo = true),
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.videocam_rounded,
                color: Colors.white,
                size: 56,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Record or Upload Reel',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Create a short reel up to 30 seconds',
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _UploadOption(
                icon: Icons.videocam_rounded,
                label: 'Record',
                color: AppColors.primary,
                onTap: () => setState(() => _hasVideo = true),
              ),
              const SizedBox(width: 20),
              _UploadOption(
                icon: Icons.photo_library_rounded,
                label: 'Gallery',
                color: AppColors.secondary,
                onTap: () => setState(() => _hasVideo = true),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEditor() {
    return Column(
      children: [
        // Video preview
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                color: const Color(0xFF1A1A2E),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.play_circle_outline_rounded,
                        color: AppColors.primary,
                        size: 80,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Video Preview',
                        style: TextStyle(color: Colors.white54, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),

              // Duration indicator + record toggle
              Positioned(
                top: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: _toggleRecording,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: _isRecording
                            ? AppColors.error.withValues(alpha: 0.85)
                            : Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              _isRecording ? AppColors.error : Colors.white38,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_isRecording)
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          Text(
                            _isRecording
                                ? '${_recordingDuration}s / ${_maxDuration}s  ■ Stop'
                                : '${_recordingDuration}s / ${_maxDuration}s  ● Record',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Right side tools
              Positioned(
                right: 12,
                top: 60,
                child: Column(
                  children: [
                    _SideTool(
                      icon: Icons.music_note_rounded,
                      label: 'Music',
                      onTap: () => _showMusicPicker(),
                    ),
                    const SizedBox(height: 16),
                    _SideTool(
                      icon: Icons.speed_rounded,
                      label: 'Speed',
                      onTap: () => _showSpeedPicker(),
                    ),
                    const SizedBox(height: 16),
                    _SideTool(
                      icon: Icons.filter_rounded,
                      label: 'Filter',
                      onTap: () => _showFilterPicker(),
                    ),
                    const SizedBox(height: 16),
                    _SideTool(
                      icon: Icons.text_fields_rounded,
                      label: 'Text',
                      onTap: () {},
                    ),
                    const SizedBox(height: 16),
                    _SideTool(
                      icon: Icons.emoji_emotions_rounded,
                      label: 'Sticker',
                      onTap: () {},
                    ),
                  ],
                ),
              ),

              // Music indicator
              if (_selectedMusic.isNotEmpty)
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.music_note_rounded,
                          color: AppColors.primary,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _selectedMusic,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Caption & settings
        Container(
          color: AppColors.background,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _captionController,
                style: const TextStyle(color: AppColors.white),
                maxLines: 2,
                maxLength: 150,
                decoration: InputDecoration(
                  hintText: 'Write a caption... #hashtags',
                  hintStyle: const TextStyle(color: AppColors.hintText),
                  filled: true,
                  fillColor: AppColors.inputFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Row(
                children: [
                  _SettingChip(
                    icon: Icons.public_rounded,
                    label: 'Public',
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 8),
                  _SettingChip(
                    icon: Icons.comment_rounded,
                    label: 'Comments On',
                    color: AppColors.info,
                  ),
                  SizedBox(width: 8),
                  _SettingChip(
                    icon: Icons.download_rounded,
                    label: 'Allow Save',
                    color: AppColors.success,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _toggleRecording() {
    if (_isRecording) {
      // Stop recording
      _recordingTimer?.cancel();
      setState(() => _isRecording = false);
    } else {
      // Start recording
      setState(() {
        _isRecording = true;
        _recordingDuration = 0;
      });
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        setState(() => _recordingDuration++);
        if (_recordingDuration >= _maxDuration) {
          t.cancel();
          setState(() => _isRecording = false);
        }
      });
    }
  }

  void _showMusicPicker() {
    Get.bottomSheet(
      Container(
        height: 400,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Choose Music',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.grey),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: _musicTracks.length,
                itemBuilder: (context, i) {
                  final track = _musicTracks[i];
                  final sel = _selectedMusic == track['title'];
                  return ListTile(
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: sel ? AppColors.primaryGradient : null,
                        color: sel ? null : AppColors.inputFill,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.music_note_rounded,
                        color: sel ? Colors.white : AppColors.grey,
                      ),
                    ),
                    title: Text(
                      track['title'] as String,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      track['artist'] as String,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    trailing: Text(
                      track['duration'] as String,
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                      ),
                    ),
                    onTap: () {
                      setState(() => _selectedMusic = track['title'] as String);
                      Get.back();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSpeedPicker() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Playback Speed',
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [0.3, 0.5, 1.0, 2.0, 3.0].map((s) {
                final sel = _speed == s;
                return GestureDetector(
                  onTap: () {
                    setState(() => _speed = s);
                    Get.back();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.primaryGradient : null,
                      color: sel ? null : AppColors.inputFill,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${s}x',
                      style: TextStyle(
                        color: sel ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterPicker() {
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
            const Text(
              'Filters',
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: _filters.map((f) {
                final sel = _selectedFilter == f['id'];
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedFilter = f['id'] as String);
                    Get.back();
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color:
                              Color(f['color'] as int).withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: sel
                                ? Color(f['color'] as int)
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        f['label'] as String,
                        style: TextStyle(
                          color: sel
                              ? Color(f['color'] as int)
                              : AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _publish() async {
    if (_captionController.text.trim().isEmpty) {
      Get.snackbar(
        'Caption Required',
        'Please add a caption to your reel',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return;
    }

    _recordingTimer?.cancel();
    setState(() => _isUploading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isUploading = false);
    Get.back();
    Get.snackbar(
      'Published!',
      'Your reel is now live 🎉',
      backgroundColor: AppColors.success,
      colorText: Colors.white,
    );
  }
}

class _UploadOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _UploadOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: 0.4)),
                  ),
                  child: Icon(icon, color: color, size: 32),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      );
}

class _SideTool extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SideTool({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      );
}

class _SettingChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _SettingChip({
    required this.icon,
    required this.label,
    required this.color,
  });
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
}
