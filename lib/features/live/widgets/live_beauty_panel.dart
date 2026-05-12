import 'package:flutter/material.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// SashLive-style Beauty Filter Panel  retouching + color filters
class LiveBeautyPanel extends StatefulWidget {
  final bool beautyOn;
  final double beautyLevel;
  final Function(bool) onToggle;
  final Function(double) onLevelChange;
  final VoidCallback onClose;

  const LiveBeautyPanel({
    super.key,
    required this.beautyOn,
    required this.beautyLevel,
    required this.onToggle,
    required this.onLevelChange,
    required this.onClose,
  });

  @override
  State<LiveBeautyPanel> createState() => _LiveBeautyPanelState();
}

class _LiveBeautyPanelState extends State<LiveBeautyPanel>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedFilter = 'none';

  // Retouching sliders
  double _smoothing = 0.5;
  double _whitening = 0.3;
  double _rosiness = 0.2;
  double _sharpening = 0.4;
  double _eyeEnlarge = 0.3;
  double _faceSlim = 0.2;

  static const _colorFilters = [
    {'id': 'none', 'name': 'None', 'emoji': '?'},
    {'id': 'warm', 'name': 'Warm', 'emoji': '??'},
    {'id': 'cool', 'name': 'Cool', 'emoji': '??'},
    {'id': 'vivid', 'name': 'Vivid', 'emoji': '??'},
    {'id': 'vintage', 'name': 'Vintage', 'emoji': '??'},
    {'id': 'noir', 'name': 'Noir', 'emoji': '??'},
    {'id': 'rose', 'name': 'Rose', 'emoji': '??'},
    {'id': 'forest', 'name': 'Forest', 'emoji': '??'},
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      decoration: const BoxDecoration(
        color: Color(0xEE1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle + header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                const Text(
                  '✨ Beauty',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                // Master toggle
                Row(
                  children: [
                    Text(
                      widget.beautyOn ? 'ON' : 'OFF',
                      style: TextStyle(
                        color: widget.beautyOn
                            ? AppColors.success
                            : AppColors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Switch(
                      value: widget.beautyOn,
                      onChanged: widget.onToggle,
                      activeThumbColor: AppColors.primary,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
                const SizedBox(width: 8),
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
          // Tabs
          TabBar(
            controller: _tabCtrl,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            labelStyle:
                const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            tabs: const [Tab(text: 'Retouch'), Tab(text: 'Filters')],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildRetouchTab(),
                _buildFiltersTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetouchTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _Slider(
          'Smoothing',
          _smoothing,
          Icons.face_retouching_natural,
          (v) => setState(() => _smoothing = v),
        ),
        _Slider(
          'Whitening',
          _whitening,
          Icons.brightness_high_rounded,
          (v) => setState(() => _whitening = v),
        ),
        _Slider(
          'Rosiness',
          _rosiness,
          Icons.favorite_rounded,
          (v) => setState(() => _rosiness = v),
        ),
        _Slider(
          'Sharpening',
          _sharpening,
          Icons.auto_fix_high_rounded,
          (v) => setState(() => _sharpening = v),
        ),
        _Slider(
          'Eye Enlarge',
          _eyeEnlarge,
          Icons.remove_red_eye_rounded,
          (v) => setState(() => _eyeEnlarge = v),
        ),
        _Slider(
          'Face Slim',
          _faceSlim,
          Icons.face_rounded,
          (v) => setState(() => _faceSlim = v),
        ),
      ],
    );
  }

  Widget _buildFiltersTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.9,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _colorFilters.length,
      itemBuilder: (_, i) {
        final f = _colorFilters[i];
        final sel = _selectedFilter == f['id'];
        return GestureDetector(
          onTap: () => setState(() => _selectedFilter = f['id']!),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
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
                  f['name']!,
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
    );
  }
}

class _Slider extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final ValueChanged<double> onChanged;

  const _Slider(this.label, this.value, this.icon, this.onChanged);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 16),
          const SizedBox(width: 8),
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: const SliderThemeData(
                trackHeight: 3,
                activeTrackColor: AppColors.primary,
                inactiveTrackColor: AppColors.border,
                thumbColor: AppColors.primary,
              ),
              child: Slider(value: value, onChanged: onChanged),
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '${(value * 100).toInt()}%',
              style: const TextStyle(color: AppColors.grey, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
