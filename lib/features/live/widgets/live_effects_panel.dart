import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// SashLive-style Live Effects Panel  AR face effects + stickers
class LiveEffectsPanel extends StatefulWidget {
  final List<String> activeStickers;
  final Function(String) onStickerAdd;
  final Function(String) onStickerRemove;
  final VoidCallback onClose;

  const LiveEffectsPanel({
    super.key,
    required this.activeStickers,
    required this.onStickerAdd,
    required this.onStickerRemove,
    required this.onClose,
  });

  @override
  State<LiveEffectsPanel> createState() => _LiveEffectsPanelState();
}

class _LiveEffectsPanelState extends State<LiveEffectsPanel>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedArEffect = 'none';

  static const _arEffects = [
    {'id': 'none', 'name': 'None', 'emoji': '??'},
    {'id': 'cat_ears', 'name': 'Cat Ears', 'emoji': '??'},
    {'id': 'bunny', 'name': 'Bunny', 'emoji': '??'},
    {'id': 'crown', 'name': 'Crown', 'emoji': '??'},
    {'id': 'sunglasses', 'name': 'Shades', 'emoji': '??'},
    {'id': 'flowers', 'name': 'Flowers', 'emoji': '??'},
    {'id': 'stars', 'name': 'Stars', 'emoji': '?'},
    {'id': 'rainbow', 'name': 'Rainbow', 'emoji': '??'},
    {'id': 'fire', 'name': 'Fire', 'emoji': '??'},
    {'id': 'angel', 'name': 'Angel', 'emoji': '??'},
    {'id': 'devil', 'name': 'Devil', 'emoji': '??'},
    {'id': 'alien', 'name': 'Alien', 'emoji': '??'},
  ];

  static const _stickers = [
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
      height: 300,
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
                  '✨ Effects',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                if (widget.activeStickers.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${widget.activeStickers.length} active',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
          TabBar(
            controller: _tabCtrl,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            labelStyle:
                const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            tabs: const [Tab(text: '?? AR Effects'), Tab(text: '?? Stickers')],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildArEffectsTab(),
                _buildStickersTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArEffectsTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.9,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _arEffects.length,
      itemBuilder: (_, i) {
        final e = _arEffects[i];
        final sel = _selectedArEffect == e['id'];
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selectedArEffect = e['id'] as String);
          },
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
                Text(
                  e['emoji'] as String,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 4),
                Text(
                  e['name'] as String,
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
    );
  }

  Widget _buildStickersTab() {
    return Column(
      children: [
        // Active stickers row
        if (widget.activeStickers.isNotEmpty)
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                const Text(
                  'Active: ',
                  style: TextStyle(color: AppColors.grey, fontSize: 11),
                ),
                Expanded(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: widget.activeStickers
                        .map(
                          (s) => GestureDetector(
                            onTap: () => widget.onStickerRemove(s),
                            child: Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    s,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.close_rounded,
                                    color: AppColors.primary,
                                    size: 10,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        // Sticker grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: _stickers.length,
            itemBuilder: (_, i) {
              final s = _stickers[i];
              final isActive = widget.activeStickers.contains(s);
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  if (isActive) {
                    widget.onStickerRemove(s);
                  } else {
                    widget.onStickerAdd(s);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isActive ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Center(
                    child: Text(s, style: const TextStyle(fontSize: 20)),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
