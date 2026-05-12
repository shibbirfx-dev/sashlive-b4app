import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// SashLive-style Voice Effects Panel ? 12 effects + audio enhancements
class LiveVoiceEffects extends StatefulWidget {
  final Function(String effect) onEffectChange;
  final VoidCallback onClose;

  const LiveVoiceEffects({
    super.key,
    required this.onEffectChange,
    required this.onClose,
  });

  @override
  State<LiveVoiceEffects> createState() => _LiveVoiceEffectsState();
}

class _LiveVoiceEffectsState extends State<LiveVoiceEffects>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedEffect = 'none';
  bool _noiseCancellation = true;
  bool _echoCancellation = true;
  double _reverbLevel = 0.3;
  bool _bgMusicOn = false;
  double _bgMusicVolume = 0.7;
  int _selectedTrack = 0;

  static const _effects = [
    {'id': 'none', 'name': 'Original', 'emoji': '??', 'color': 0xFF888888},
    {'id': 'male', 'name': 'Male', 'emoji': '??', 'color': 0xFF2575FC},
    {'id': 'female', 'name': 'Female', 'emoji': '??', 'color': 0xFFFF4D8D},
    {'id': 'child', 'name': 'Child', 'emoji': '??', 'color': 0xFFFF8C42},
    {'id': 'robot', 'name': 'Robot', 'emoji': '??', 'color': 0xFF11998E},
    {'id': 'echo', 'name': 'Echo', 'emoji': '??', 'color': 0xFF6A11CB},
    {'id': 'reverb', 'name': 'Reverb', 'emoji': '??', 'color': 0xFF9C27B0},
    {'id': 'monster', 'name': 'Monster', 'emoji': '??', 'color': 0xFFFF0844},
    {'id': 'helium', 'name': 'Helium', 'emoji': '??', 'color': 0xFFFFD700},
    {'id': 'deep', 'name': 'Deep', 'emoji': '??', 'color': 0xFF0050AA},
    {'id': 'cave', 'name': 'Cave', 'emoji': '??', 'color': 0xFF333333},
    {'id': 'chorus', 'name': 'Chorus', 'emoji': '??', 'color': 0xFFE91E63},
  ];

  static const _tracks = [
    {'name': 'Blinding Lights', 'artist': 'The Weeknd'},
    {'name': 'Starboy', 'artist': 'The Weeknd'},
    {'name': 'Shape of You', 'artist': 'Ed Sheeran'},
    {'name': 'Levitating', 'artist': 'Dua Lipa'},
    {'name': 'Stay', 'artist': 'The Kid LAROI'},
    {'name': 'Peaches', 'artist': 'Justin Bieber'},
    {'name': 'Good 4 U', 'artist': 'Olivia Rodrigo'},
    {'name': 'Montero', 'artist': 'Lil Nas X'},
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 340,
      decoration: const BoxDecoration(
        color: Color(0xEE1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                const Text(
                  '??? Audio',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Semantics(
                  label: 'Dismiss',
                  button: true,
                  child: GestureDetector(
                    onTap: widget.onClose,
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.grey,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabCtrl,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            labelStyle:
                const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            tabs: const [
              Tab(text: 'Voice FX'),
              Tab(text: 'Enhance'),
              Tab(text: 'Music'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildVoiceFxTab(),
                _buildEnhanceTab(),
                _buildMusicTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceFxTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.9,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _effects.length,
      itemBuilder: (_, i) {
        final e = _effects[i];
        final sel = _selectedEffect == e['id'];
        final color = Color(e['color'] as int);
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selectedEffect = e['id'] as String);
            widget.onEffectChange(e['id'] as String);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: sel ? color.withValues(alpha: 0.2) : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: sel ? color : AppColors.border,
                width: sel ? 2 : 1,
              ),
              boxShadow: sel
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  e['emoji'] as String,
                  style: const TextStyle(fontSize: 22),
                ),
                const SizedBox(height: 4),
                Text(
                  e['name'] as String,
                  style: TextStyle(
                    color: sel ? color : AppColors.grey,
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
    );
  }

  Widget _buildEnhanceTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ToggleRow(
          'Noise Cancellation',
          '??',
          _noiseCancellation,
          (v) => setState(() => _noiseCancellation = v),
        ),
        const SizedBox(height: 8),
        _ToggleRow(
          'Echo Cancellation',
          '??',
          _echoCancellation,
          (v) => setState(() => _echoCancellation = v),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Text('🎵', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            const Text(
              'Reverb',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            Expanded(
              child: Slider(
                value: _reverbLevel,
                onChanged: (v) => setState(() => _reverbLevel = v),
                activeColor: AppColors.primary,
                inactiveColor: AppColors.border,
              ),
            ),
            Text(
              '${(_reverbLevel * 100).toInt()}%',
              style: const TextStyle(color: AppColors.grey, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMusicTab() {
    return Column(
      children: [
        // Toggle + volume
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              const Text('🎵', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              const Text(
                'Background Music',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Switch(
                value: _bgMusicOn,
                onChanged: (v) => setState(() => _bgMusicOn = v),
                activeThumbColor: AppColors.primary,
              ),
            ],
          ),
        ),
        if (_bgMusicOn) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(
                  Icons.volume_down_rounded,
                  color: AppColors.grey,
                  size: 18,
                ),
                Expanded(
                  child: Slider(
                    value: _bgMusicVolume,
                    onChanged: (v) => setState(() => _bgMusicVolume = v),
                    activeColor: AppColors.primary,
                    inactiveColor: AppColors.border,
                  ),
                ),
                const Icon(
                  Icons.volume_up_rounded,
                  color: AppColors.grey,
                  size: 18,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _tracks.length,
              itemBuilder: (_, i) {
                final t = _tracks[i];
                final sel = _selectedTrack == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedTrack = i),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: sel ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          sel
                              ? Icons.pause_circle_rounded
                              : Icons.play_circle_rounded,
                          color: sel ? AppColors.primary : AppColors.grey,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t['name']!,
                                style: TextStyle(
                                  color: sel
                                      ? AppColors.white
                                      : AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                t['artist']!,
                                style: const TextStyle(
                                  color: AppColors.grey,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (sel)
                          const Icon(
                            Icons.graphic_eq_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ] else
          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('🎵', style: TextStyle(fontSize: 40)),
                  SizedBox(height: 8),
                  Text(
                    'Enable background music',
                    style: TextStyle(color: AppColors.grey, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final String emoji;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow(this.label, this.emoji, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.white, fontSize: 13),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}
