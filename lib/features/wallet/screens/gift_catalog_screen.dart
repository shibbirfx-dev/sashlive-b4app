import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Gift Catalog Screen ------------------------------------------------------
class GiftCatalogScreen extends StatefulWidget {
  const GiftCatalogScreen({super.key});
  @override
  State<GiftCatalogScreen> createState() => _GiftCatalogScreenState();
}

class _GiftCatalogScreenState extends State<GiftCatalogScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedCategory = 'all';
  String _sortBy = 'popular';

  static const _categories = [
    {'id': 'all', 'label': 'All', 'emoji': '🌐'},
    {'id': 'basic', 'label': 'Basic', 'emoji': '🌸'},
    {'id': 'premium', 'label': 'Premium', 'emoji': '⭐'},
    {'id': 'luxury', 'label': 'Luxury', 'emoji': '💎'},
    {'id': 'animated', 'label': 'Animated', 'emoji': '✨'},
    {'id': 'special', 'label': 'Special', 'emoji': '🎁'},
    {'id': 'seasonal', 'label': 'Seasonal', 'emoji': '🍀'},
  ];

  static const _sortOptions = [
    {'id': 'popular', 'label': 'Most Popular'},
    {'id': 'price_asc', 'label': 'Price: Low to High'},
    {'id': 'price_desc', 'label': 'Price: High to Low'},
    {'id': 'newest', 'label': 'Newest'},
  ];

  static final _allGifts = <_Gift>[
    const _Gift('g1', 'Rose', '🌹', 10, 'basic', false, false, true),
    const _Gift('g2', 'Heart', '❤️', 50, 'basic', false, false, false),
    const _Gift('g3', 'Kiss', '💋', 100, 'basic', false, false, false),
    const _Gift('g4', 'Teddy Bear', '🧸', 200, 'basic', false, false, false),
    const _Gift('g5', 'Ring', '💍', 500, 'premium', false, false, true),
    const _Gift('g6', 'Star', '⭐', 1000, 'premium', true, false, false),
    const _Gift('g7', 'Moon', '🌙', 2000, 'premium', true, false, false),
    const _Gift('g8', 'Planet', '🪐', 3000, 'premium', true, false, false),
    const _Gift('g9', 'Galaxy', '🌌', 5000, 'luxury', true, false, true),
    const _Gift('g10', 'Universe', '🌠', 10000, 'luxury', true, false, true),
    const _Gift('g11', 'Sports Car', '🏎️', 10000, 'luxury', true, false, true),
    const _Gift('g12', 'Yacht', '🛥️', 50000, 'luxury', true, false, true),
    const _Gift('g13', 'Castle', '🏰', 100000, 'luxury', true, false, false),
    const _Gift('g14', 'Rocket', '🚀', 5000, 'premium', true, true, false),
    const _Gift('g15', 'Rainbow', '🌈', 2000, 'animated', true, true, false),
    const _Gift('g16', 'Fireworks', '🎆', 3000, 'animated', true, false, true),
    const _Gift('g17', 'Crown', '👑', 20000, 'luxury', true, false, true),
    const _Gift('g18', 'Angel', '😇', 8000, 'special', true, true, false),
    const _Gift('g19', 'Dragon', '🐉', 30000, 'special', true, false, true),
    const _Gift(
      'g20',
      'Christmas Tree',
      '🎄',
      1500,
      'seasonal',
      false,
      true,
      false,
    ),
    const _Gift('g21', 'Snowflake', '❄️', 500, 'seasonal', false, true, false),
    const _Gift('g22', 'Unicorn', '🦄', 15000, 'special', true, false, true),
    const _Gift(
      'g23',
      'Diamond Ring',
      '💎',
      25000,
      'luxury',
      true,
      false,
      false,
    ),
    const _Gift(
      'g24',
      'Shooting Star',
      '🌠',
      7000,
      'animated',
      true,
      true,
      false,
    ),
  ];

  List<_Gift> get _filtered {
    var list = _selectedCategory == 'all'
        ? List<_Gift>.from(_allGifts)
        : _allGifts.where((g) => g.category == _selectedCategory).toList();
    switch (_sortBy) {
      case 'price_asc':
        list.sort((a, b) => a.coins.compareTo(b.coins));
        break;
      case 'price_desc':
        list.sort((a, b) => b.coins.compareTo(a.coins));
        break;
      case 'newest':
        list = list.where((g) => g.isNew).toList() +
            list.where((g) => !g.isNew).toList();
        break;
      default:
        list = list.where((g) => g.isHot).toList() +
            list.where((g) => !g.isHot).toList();
    }
    return list;
  }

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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          '🎁 Gift Catalog',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort_rounded, color: AppColors.white),
            color: AppColors.surface,
            onSelected: (v) => setState(() => _sortBy = v),
            itemBuilder: (_) => _sortOptions
                .map(
                  (s) => PopupMenuItem(
                    value: s['id'],
                    child: Text(
                      s['label']!,
                      style: TextStyle(
                        color: _sortBy == s['id']
                            ? AppColors.primary
                            : AppColors.white,
                        fontWeight: _sortBy == s['id']
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [Tab(text: 'All Gifts'), Tab(text: 'Combos')],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          Column(
            children: [
              // Category filter
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: _categories.length,
                  itemBuilder: (_, i) {
                    final cat = _categories[i];
                    final sel = _selectedCategory == cat['id'];
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedCategory = cat['id']!),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: sel ? AppColors.primaryGradient : null,
                          color: sel ? null : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: sel ? Colors.transparent : AppColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              cat['emoji']!,
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              cat['label']!,
                              style: TextStyle(
                                color: sel
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight:
                                    sel ? FontWeight.w700 : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: _filtered.length,
                  itemBuilder: (_, i) => _GiftCard(gift: _filtered[i]),
                ),
              ),
            ],
          ),
          _CombosTab(),
        ],
      ),
    );
  }
}

// --- Gift Card ----------------------------------------------------------------
class _GiftCard extends StatelessWidget {
  final _Gift gift;
  const _GiftCard({required this.gift});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child:
                        Text(gift.emoji, style: const TextStyle(fontSize: 40)),
                  ),
                  if (gift.isNew)
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'NEW',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  if (gift.isHot)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'HOT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  if (gift.isAnimated)
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('?', style: TextStyle(fontSize: 8)),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
              child: Column(
                children: [
                  Text(
                    gift.name,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.monetization_on_rounded,
                        color: AppColors.coinGold,
                        size: 11,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        _fmt(gift.coins),
                        style: const TextStyle(
                          color: AppColors.coinGold,
                          fontSize: 11,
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
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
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
            Text(gift.emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 12),
            Text(
              gift.name,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: AppColors.coinGold,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '${_fmt(gift.coins)} SC',
                  style: const TextStyle(
                    color: AppColors.coinGold,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                if (gift.isAnimated)
                  const _Tag('✨ Animated', AppColors.primary),
                if (gift.isNew) const _Tag('🆕 New', AppColors.success),
                if (gift.isHot) const _Tag('🔥 Hot', AppColors.error),
                _Tag(gift.category.toUpperCase(), AppColors.secondary),
              ],
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                Get.back();
                Get.snackbar(
                  '🎁 Gift Sent!',
                  '${gift.name} sent!',
                  backgroundColor: AppColors.success.withValues(alpha: 0.9),
                  colorText: Colors.white,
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
                    'Send Gift',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag(this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}

// --- Combos Tab ---------------------------------------------------------------
class _CombosTab extends StatelessWidget {
  static const _combos = [
    _Combo(
      'Love Combo',
      ['🌹', '❤️', '💋'],
      5100,
      15,
      'Perfect for expressing love',
    ),
    _Combo('VIP Combo', ['👑', '💎', '🌟'], 45000, 20, 'Show your VIP status'),
    _Combo('Party Combo', ['🎉', '🎁', '🎊'], 8500, 10, 'Celebrate in style'),
    _Combo(
      'Galaxy Combo',
      ['🌌', '🪐', '⭐'],
      25000,
      25,
      'Out of this world gifts',
    ),
    _Combo(
      'Dragon Combo',
      ['🐉', '🔥', '👑'],
      55000,
      30,
      'Legendary gift combo',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: _combos.length,
      itemBuilder: (_, i) {
        final combo = _combos[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withValues(alpha: 0.1),
                AppColors.secondary.withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Column(
                children: [
                  Row(
                    children: combo.gifts
                        .map((g) =>
                            Text(g, style: const TextStyle(fontSize: 24)))
                        .toList(),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '-${combo.discount}%',
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      combo.name,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      combo.description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          color: AppColors.coinGold,
                          size: 14,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          _fmt(combo.totalCoins),
                          style: const TextStyle(
                            color: AppColors.coinGold,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${combo.discount}% off)',
                          style: const TextStyle(
                            color: AppColors.success,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  Get.snackbar(
                    '🎁 Combo Sent!',
                    '${combo.name} sent!',
                    backgroundColor: AppColors.success.withValues(alpha: 0.9),
                    colorText: Colors.white,
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Send',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Data Models --------------------------------------------------------------
class _Gift {
  final String id, name, emoji, category;
  final int coins;
  final bool isAnimated, isNew, isHot;
  const _Gift(
    this.id,
    this.name,
    this.emoji,
    this.coins,
    this.category,
    this.isAnimated,
    this.isNew,
    this.isHot,
  );
}

class _Combo {
  final String name, description;
  final List<String> gifts;
  final int totalCoins, discount;
  const _Combo(
    this.name,
    this.gifts,
    this.totalCoins,
    this.discount,
    this.description,
  );
}
