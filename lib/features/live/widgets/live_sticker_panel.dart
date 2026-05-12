import 'package:flutter/material.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Sticker/Emoji panel for live rooms - SashLive style
class LiveStickerPanel extends StatefulWidget {
  final Function(String sticker) onStickerSelected;
  final VoidCallback onClose;

  const LiveStickerPanel({
    super.key,
    required this.onStickerSelected,
    required this.onClose,
  });

  @override
  State<LiveStickerPanel> createState() => _LiveStickerPanelState();
}

class _LiveStickerPanelState extends State<LiveStickerPanel>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _selectedCategory = 0;

  static const _categories = [
    {
      'label': '😀 Emoji',
      'stickers': [
        '😀',
        '😂',
        '🥰',
        '😍',
        '🤩',
        '😎',
        '🥳',
        '😜',
        '🤪',
        '😏',
        '🥺',
        '😭',
        '😤',
        '🤬',
        '😱',
        '🤯',
        '🥴',
        '😴',
        '🤑',
        '🤗',
      ],
    },
    {
      'label': '❤️ Love',
      'stickers': [
        '❤️',
        '🧡',
        '💛',
        '💚',
        '💙',
        '💜',
        '🖤',
        '🤍',
        '💕',
        '💞',
        '💓',
        '💗',
        '💖',
        '💘',
        '💝',
        '💟',
        '♥️',
        '💔',
        '❣️',
        '💌',
      ],
    },
    {
      'label': '🎉 Party',
      'stickers': [
        '🎉',
        '🎊',
        '🎈',
        '🎁',
        '🎀',
        '🎆',
        '🎇',
        '✨',
        '🌟',
        '⭐',
        '🏆',
        '🥇',
        '🎖️',
        '🏅',
        '🎗️',
        '🎫',
        '🎟️',
        '🎪',
        '🎭',
        '🎨',
      ],
    },
    {
      'label': '🔥 Hot',
      'stickers': [
        '🔥',
        '💥',
        '⚡',
        '🌊',
        '🌪️',
        '❄️',
        '🌈',
        '☀️',
        '🌙',
        '⭐',
        '💫',
        '✨',
        '🌠',
        '🌌',
        '🌋',
        '🌊',
        '🏔️',
        '🌅',
        '🌄',
        '🌃',
      ],
    },
    {
      'label': '🎮 Games',
      'stickers': [
        '🎮',
        '🕹️',
        '🎲',
        '🃏',
        '🎯',
        '🎳',
        '🎰',
        '🎱',
        '🏆',
        '🥇',
        '🎖️',
        '🏅',
        '⚽',
        '🏀',
        '🏈',
        '⚾',
        '🎾',
        '🏐',
        '🏉',
        '🎿',
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _categories.length, vsync: this);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) {
        setState(() => _selectedCategory = _tabCtrl.index);
      }
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stickers = _categories[_selectedCategory]['stickers'] as List<String>;

    return Container(
      height: 280,
      decoration: const BoxDecoration(
        color: Color(0xEE1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),),
          ),
          // Category tabs
          TabBar(
            controller: _tabCtrl,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            labelStyle:
                const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            tabs: _categories
                .map((c) => Tab(text: c['label'] as String))
                .toList(),
          ),
          // Sticker grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: stickers.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () {
                  widget.onStickerSelected(stickers[i]);
                  widget.onClose();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child:
                        Text(stickers[i], style: const TextStyle(fontSize: 22)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

