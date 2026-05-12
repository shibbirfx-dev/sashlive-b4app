import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_strings.dart';
import '../models/gift_model.dart';
import '../theme/app_colors.dart';

class GiftPanel extends StatefulWidget {
  final Function(GiftModel) onGiftSelected;
  final VoidCallback onClose;
  final int? userCoins;
  final bool isHost;
  final VoidCallback? onLuckyBag;
  final VoidCallback? onGiftWall;

  const GiftPanel({
    super.key,
    required this.onGiftSelected,
    required this.onClose,
    this.userCoins,
    this.isHost = false,
    this.onLuckyBag,
    this.onGiftWall,
  });

  @override
  State<GiftPanel> createState() => _GiftPanelState();
}

class _GiftPanelState extends State<GiftPanel>
    with SingleTickerProviderStateMixin {
  GiftCategory? _selectedCategory;
  GiftModel? _selectedGift;
  int _sendCount = 1;
  late TabController _tabCtrl;

  static const _categories = [
    {'id': 'all', 'label': '🎁 All'},
    {'id': 'basic', 'label': '💝 Basic'},
    {'id': 'premium', 'label': '💎 Premium'},
    {'id': 'luxury', 'label': '👑 Luxury'},
    {'id': 'epic', 'label': '🔥 Epic'},
    {'id': 'legendary', 'label': '⭐ Legend'},
    {'id': 'vip', 'label': '✨ VIP'},
    {'id': 'special', 'label': '🎊 Special'},
  ];

  static const _sendCounts = [1, 5, 10, 99];

  List<GiftModel> get _filteredGifts {
    if (_selectedCategory == null) return GiftModel.defaultGifts;
    return GiftModel.defaultGifts
        .where((g) => g.category == _selectedCategory)
        .toList();
  }

  int get _totalCost => (_selectedGift?.coins ?? 0) * _sendCount;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _categories.length, vsync: this);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) {
        final id = _categories[_tabCtrl.index]['id']!;
        setState(() {
          _selectedCategory = id == 'all' ? null : GiftCategory.fromString(id);
        });
      }
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _sendGift() {
    if (_selectedGift == null) return;
    HapticFeedback.mediumImpact();
    for (int i = 0; i < _sendCount; i++) {
      widget.onGiftSelected(_selectedGift!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.isHost ? 380 : 320,
      decoration: const BoxDecoration(
        color: Color(0xF21A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          if (widget.isHost) _buildHostActions(),
          _buildCategoryTabs(),
          Expanded(child: _buildGiftsGrid()),
          _buildSendBar(),
        ],
      ),
    );
  }

  Widget _buildHostActions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: _buildHostActionButton(
              icon: Icons.card_giftcard,
              label: 'Lucky Bag',
              gradient: LinearGradient(
                colors: [Colors.orange.shade600, Colors.red.shade600],
              ),
              onTap: widget.onLuckyBag,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildHostActionButton(
              icon: Icons.auto_awesome,
              label: 'Gift Wall',
              gradient: LinearGradient(
                colors: [Colors.purple.shade600, Colors.pink.shade600],
              ),
              onTap: widget.onGiftWall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHostActionButton({
    required IconData icon,
    required String label,
    required Gradient gradient,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          const Text(
            'Send Gift',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.coinGold.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: AppColors.coinGold.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: AppColors.coinGold,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.userCoins != null
                      ? '${_fmt(widget.userCoins!)} ${AppStrings.sashCoinShort}'
                      : 'Top Up',
                  style: const TextStyle(
                    color: AppColors.coinGold,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: widget.onClose,
            child: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.grey,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 36,
      child: TabBar(
        controller: _tabCtrl,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.label,
        indicatorWeight: 2,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.grey,
        labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        tabs: _categories.map((c) => Tab(text: c['label'])).toList(),
      ),
    );
  }

  Widget _buildGiftsGrid() {
    final gifts = _filteredGifts;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        childAspectRatio: 0.82,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: gifts.length,
      itemBuilder: (_, i) {
        final gift = gifts[i];
        final isSelected = _selectedGift?.id == gift.id;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selectedGift = gift);
          },
          onDoubleTap: () {
            setState(() => _selectedGift = gift);
            _sendGift();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: isSelected
                  ? _giftColor(gift.category).withValues(alpha: 0.2)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color:
                    isSelected ? _giftColor(gift.category) : AppColors.border,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: _giftColor(gift.category).withValues(alpha: 0.3),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(
                    child: ExcludeSemantics(
                      child: gift.imageUrl.startsWith('assets/')
                          ? Image.asset(
                              gift.imageUrl,
                              width: 36,
                              height: 36,
                              errorBuilder: (_, __, ___) =>
                                  _GiftEmoji(gift.category),
                            )
                          : _GiftEmoji(gift.category),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 0, 2, 3),
                  child: Column(
                    children: [
                      Text(
                        gift.name,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: AppColors.coinGold,
                            size: 9,
                          ),
                          const SizedBox(width: 1),
                          Text(
                            _fmt(gift.coins),
                            style: const TextStyle(
                              color: AppColors.coinGold,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSendBar() {
    final hasGift = _selectedGift != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          ..._sendCounts.map((count) {
            final sel = _sendCount == count;
            return GestureDetector(
              onTap: () => setState(() => _sendCount = count),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(right: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: sel ? AppColors.primaryGradient : null,
                  color: sel ? null : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: sel ? Colors.transparent : AppColors.border,
                  ),
                ),
                child: Text(
                  'x$count',
                  style: TextStyle(
                    color: sel ? Colors.white : AppColors.grey,
                    fontSize: 11,
                    fontWeight: sel ? FontWeight.w800 : FontWeight.w400,
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          if (hasGift)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: AppColors.coinGold,
                    size: 13,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${_fmt(_totalCost)} ${AppStrings.sashCoinShort}',
                    style: const TextStyle(
                      color: AppColors.coinGold,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          GestureDetector(
            onTap: hasGift ? _sendGift : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
              decoration: BoxDecoration(
                gradient: hasGift ? AppColors.primaryGradient : null,
                color: hasGift ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: hasGift
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
              child: Text(
                hasGift ? 'Send 🎁' : 'Select',
                style: TextStyle(
                  color: hasGift ? Colors.white : AppColors.grey,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _giftColor(GiftCategory category) {
    switch (category) {
      case GiftCategory.basic:
        return AppColors.giftPink;
      case GiftCategory.premium:
        return AppColors.diamondBlue;
      case GiftCategory.luxury:
        return AppColors.secondary;
      case GiftCategory.epic:
        return AppColors.pkPurple;
      case GiftCategory.legendary:
        return AppColors.coinGold;
    }
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _GiftEmoji extends StatelessWidget {
  final GiftCategory category;
  const _GiftEmoji(this.category);

  String get _emoji {
    switch (category) {
      case GiftCategory.basic:
        return '🌹';
      case GiftCategory.premium:
        return '💎';
      case GiftCategory.luxury:
        return '👑';
      case GiftCategory.epic:
        return '🔥';
      case GiftCategory.legendary:
        return '⭐';
    }
  }

  @override
  Widget build(BuildContext context) =>
      Text(_emoji, style: const TextStyle(fontSize: 28));
}
