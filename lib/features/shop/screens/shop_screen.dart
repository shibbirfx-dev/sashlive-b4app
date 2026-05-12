import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/constants/app_strings.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../wallet/controllers/wallet_controller.dart';
import '../controllers/shop_controller.dart';

String _fmtCoins(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return n.toString();
}

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Lazily find or create ShopController
  ShopController get _shopCtrl {
    if (!Get.isRegistered<ShopController>()) {
      Get.put(ShopController());
    }
    return Get.find<ShopController>();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    // Ensure shop data is loaded
    _shopCtrl.loadShopData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wallet = Get.find<WalletController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Obx(
              () => GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.buyCoins),
                child: Row(
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: AppColors.coinGold,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_fmtCoins(wallet.coins.value)} ${AppStrings.sashCoinShort}',
                      style: const TextStyle(
                        color: AppColors.coinGold,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        '+',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: '🖼️ Frames'),
            Tab(text: '✨ Entry FX'),
            Tab(text: '💬 Bubbles'),
            Tab(text: '🎭 Themes'),
            Tab(text: '🏅 Badges'),
            Tab(text: '😄 Stickers'),
            Tab(text: '🎁 Gifts'),
          ],
        ),
      ),
      body: Obx(() {
        if (_shopCtrl.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return TabBarView(
          controller: _tabController,
          children: [
            _ControllerShopGrid(
              category: ShopCategory.frames,
              ctrl: _shopCtrl,
              fallbackItems: _frameItems,
            ),
            _ControllerShopGrid(
              category: ShopCategory.entryAnimations,
              ctrl: _shopCtrl,
              fallbackItems: _entryItems,
            ),
            const _ShopRedirect(
              title: 'Chat Bubbles',
              subtitle: 'Customize your chat bubble style',
              emoji: '💬',
              route: AppRoutes.chatBubbles,
              items: _bubbleItems,
            ),
            const _ShopRedirect(
              title: 'Room Themes',
              subtitle: 'Customize your live room background',
              emoji: '🎭',
              route: AppRoutes.roomThemes,
              items: _themeItems,
            ),
            const _ShopRedirect(
              title: 'Badges',
              subtitle: 'Show off your achievements',
              emoji: '🏅',
              route: AppRoutes.badges,
              items: _badgeItems,
            ),
            const _ShopRedirect(
              title: 'Sticker Packs',
              subtitle: 'Express yourself with stickers',
              emoji: '😄',
              route: AppRoutes.stickersStore,
              items: _stickerItems,
            ),
            const _ShopGrid(category: 'gifts', items: _giftItems),
          ],
        );
      }),
    );
  }

  static const List<Map<String, dynamic>> _frameItems = [
    {
      'name': 'Golden Crown',
      'icon': '👑',
      'price': 500,
      'gradient': [0xFFFFD700, 0xFFFFA500],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'Pink Hearts',
      'icon': '💕',
      'price': 300,
      'gradient': [0xFFFF4D8D, 0xFFFF8C42],
      'isNew': true,
      'isHot': false,
    },
    {
      'name': 'Galaxy',
      'icon': '🌌',
      'price': 800,
      'gradient': [0xFF6A11CB, 0xFF2575FC],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'Neon Glow',
      'icon': '💡',
      'price': 400,
      'gradient': [0xFF00C853, 0xFF00BCD4],
      'isNew': true,
      'isHot': false,
    },
    {
      'name': 'Fire Ring',
      'icon': '🔥',
      'price': 600,
      'gradient': [0xFFFF0844, 0xFFFFB199],
      'isNew': false,
      'isHot': false,
    },
    {
      'name': 'Diamond',
      'icon': '💎',
      'price': 1000,
      'gradient': [0xFF00BFFF, 0xFF0080FF],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'Rainbow',
      'icon': '🌈',
      'price': 350,
      'gradient': [0xFFFF4D8D, 0xFF6A11CB],
      'isNew': false,
      'isHot': false,
    },
    {
      'name': 'Sakura',
      'icon': '🌸',
      'price': 250,
      'gradient': [0xFFFF69B4, 0xFFFFB6C1],
      'isNew': true,
      'isHot': false,
    },
  ];

  static const List<Map<String, dynamic>> _entryItems = [
    {
      'name': 'Royal Entrance',
      'icon': '👑',
      'price': 800,
      'gradient': [0xFFFFD700, 0xFFFFA500],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'Fireworks',
      'icon': '🎆',
      'price': 600,
      'gradient': [0xFFFF4D8D, 0xFFFF8C42],
      'isNew': false,
      'isHot': false,
    },
    {
      'name': 'Space Ship',
      'icon': '🚀',
      'price': 1000,
      'gradient': [0xFF6A11CB, 0xFF2575FC],
      'isNew': true,
      'isHot': true,
    },
    {
      'name': 'Dragon',
      'icon': '🐉',
      'price': 1500,
      'gradient': [0xFFFF0844, 0xFFFFB199],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'Angel Wings',
      'icon': '👼',
      'price': 700,
      'gradient': [0xFF00BFFF, 0xFF0080FF],
      'isNew': false,
      'isHot': false,
    },
    {
      'name': 'Lightning',
      'icon': '⚡',
      'price': 500,
      'gradient': [0xFFFFD700, 0xFFFF8C42],
      'isNew': true,
      'isHot': false,
    },
  ];

  static const List<Map<String, dynamic>> _bubbleItems = [
    {
      'name': 'Bubble Pink',
      'icon': '💬',
      'price': 200,
      'gradient': [0xFFFF4D8D, 0xFFFF8C42],
      'isNew': false,
      'isHot': false,
    },
    {
      'name': 'Galaxy Chat',
      'icon': '🌌',
      'price': 400,
      'gradient': [0xFF6A11CB, 0xFF2575FC],
      'isNew': true,
      'isHot': false,
    },
    {
      'name': 'Gold VIP',
      'icon': '👑',
      'price': 600,
      'gradient': [0xFFFFD700, 0xFFFFA500],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'Neon Green',
      'icon': '💚',
      'price': 300,
      'gradient': [0xFF00C853, 0xFF00BCD4],
      'isNew': false,
      'isHot': false,
    },
  ];

  static const List<Map<String, dynamic>> _themeItems = [
    {
      'name': 'Dark Galaxy',
      'icon': '🌌',
      'price': 1000,
      'gradient': [0xFF6A11CB, 0xFF2575FC],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'Sunset',
      'icon': '🌅',
      'price': 800,
      'gradient': [0xFFFF4D8D, 0xFFFF8C42],
      'isNew': true,
      'isHot': false,
    },
    {
      'name': 'Ocean',
      'icon': '🌊',
      'price': 700,
      'gradient': [0xFF00BFFF, 0xFF0080FF],
      'isNew': false,
      'isHot': false,
    },
    {
      'name': 'Forest',
      'icon': '🌲',
      'price': 600,
      'gradient': [0xFF00C853, 0xFF4CAF50],
      'isNew': false,
      'isHot': false,
    },
  ];

  static const List<Map<String, dynamic>> _badgeItems = [
    {
      'name': 'Star Host',
      'icon': '⭐',
      'price': 500,
      'gradient': [0xFFFFD700, 0xFFFFA500],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'PK Champ',
      'icon': '⚔️',
      'price': 800,
      'gradient': [0xFF6A11CB, 0xFF2575FC],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'Gifter',
      'icon': '🎁',
      'price': 400,
      'gradient': [0xFFFF4D8D, 0xFFFF8C42],
      'isNew': true,
      'isHot': false,
    },
    {
      'name': 'Legend',
      'icon': '👑',
      'price': 2000,
      'gradient': [0xFFFFD700, 0xFFFFA500],
      'isNew': false,
      'isHot': true,
    },
  ];

  static const List<Map<String, dynamic>> _stickerItems = [
    {
      'name': 'Love Pack',
      'icon': '❤️',
      'price': 0,
      'gradient': [0xFFFF4D8D, 0xFFFF8C42],
      'isNew': false,
      'isHot': false,
    },
    {
      'name': 'Animals',
      'icon': '🐱',
      'price': 100,
      'gradient': [0xFF4CAF50, 0xFF8BC34A],
      'isNew': true,
      'isHot': false,
    },
    {
      'name': 'Galaxy',
      'icon': '🌌',
      'price': 200,
      'gradient': [0xFF6A11CB, 0xFF2575FC],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'VIP Pack',
      'icon': '💎',
      'price': 500,
      'gradient': [0xFFFFD700, 0xFFFFA500],
      'isNew': false,
      'isHot': true,
    },
  ];

  static const List<Map<String, dynamic>> _giftItems = [
    {
      'name': 'Super Rose',
      'icon': '🌹',
      'price': 10,
      'gradient': [0xFFFF4D8D, 0xFFFF8C42],
      'isNew': false,
      'isHot': false,
    },
    {
      'name': 'Magic Wand',
      'icon': '🪄',
      'price': 100,
      'gradient': [0xFF6A11CB, 0xFF2575FC],
      'isNew': true,
      'isHot': false,
    },
    {
      'name': 'Rocket Ship',
      'icon': '🚀',
      'price': 500,
      'gradient': [0xFFFF0844, 0xFFFFB199],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'Crown',
      'icon': '👑',
      'price': 1000,
      'gradient': [0xFFFFD700, 0xFFFFA500],
      'isNew': false,
      'isHot': true,
    },
    {
      'name': 'Unicorn',
      'icon': '🦄',
      'price': 2000,
      'gradient': [0xFFFF4D8D, 0xFF6A11CB],
      'isNew': true,
      'isHot': true,
    },
    {
      'name': 'Galaxy',
      'icon': '🌌',
      'price': 5000,
      'gradient': [0xFF6A11CB, 0xFF2575FC],
      'isNew': false,
      'isHot': true,
    },
  ];
}

class _ShopGrid extends StatelessWidget {
  final String category;
  final List<Map<String, dynamic>> items;
  const _ShopGrid({required this.category, required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.82,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => _ShopItem(item: items[index]),
    );
  }
}

/// Grid that renders items from [ShopController], falling back to static
/// [fallbackItems] when the controller has no data for the category.
class _ControllerShopGrid extends StatelessWidget {
  final ShopCategory category;
  final ShopController ctrl;
  final List<Map<String, dynamic>> fallbackItems;

  const _ControllerShopGrid({
    required this.category,
    required this.ctrl,
    required this.fallbackItems,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ctrlItems =
          ctrl.allItems.where((i) => i.category == category).toList();

      // Use controller items if available, otherwise fall back to static list
      if (ctrlItems.isNotEmpty) {
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.82,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: ctrlItems.length,
          itemBuilder: (_, i) => _ControllerShopItemCard(
            item: ctrlItems[i],
            ctrl: ctrl,
          ),
        );
      }

      // Fallback to static items
      return GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.82,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: fallbackItems.length,
        itemBuilder: (_, i) => _ShopItem(item: fallbackItems[i]),
      );
    });
  }
}

/// Card for a [ShopItem] from [ShopController] — shows owned/equipped state.
class _ControllerShopItemCard extends StatelessWidget {
  final ShopItem item;
  final ShopController ctrl;
  const _ControllerShopItemCard({required this.item, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isEquipped
              ? AppColors.primary
              : item.isOwned
                  ? AppColors.success.withValues(alpha: 0.5)
                  : AppColors.border,
          width: item.isEquipped ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(14)),
                  ),
                  child: Center(
                    child: Text(
                      item.name.isNotEmpty ? item.name[0] : '?',
                      style: const TextStyle(fontSize: 44, color: Colors.white),
                    ),
                  ),
                ),
                if (item.isNew)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('NEW',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800)),
                    ),
                  ),
                if (item.isOwned)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: item.isEquipped
                            ? AppColors.primary
                            : AppColors.success,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.isEquipped ? 'ON' : '✓',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.monetization_on_rounded,
                            color: AppColors.coinGold, size: 14),
                        const SizedBox(width: 3),
                        Text(
                          item.price == 0
                              ? 'FREE'
                              : '${_fmtCoins(item.price)} ${AppStrings.sashCoinShort}',
                          style: TextStyle(
                            color: item.price == 0
                                ? AppColors.success
                                : AppColors.coinGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () async {
                        if (item.isOwned) {
                          if (item.isEquipped) {
                            await ctrl.unequipItem(item);
                          } else {
                            await ctrl.equipItem(item);
                          }
                        } else {
                          await ctrl.purchaseItem(item);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: item.isEquipped
                              ? const LinearGradient(
                                  colors: [Colors.grey, Colors.grey])
                              : AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.isEquipped
                              ? 'Unequip'
                              : item.isOwned
                                  ? 'Equip'
                                  : 'Buy',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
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
    );
  }
}

/// A shop tab that shows a preview grid + a button to open the full dedicated screen
class _ShopRedirect extends StatelessWidget {
  final String title, subtitle, emoji, route;
  final List<Map<String, dynamic>> items;

  const _ShopRedirect({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.route,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Banner
        GestureDetector(
          onTap: () => Get.toNamed(route),
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Browse All',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Preview grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.82,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) => _ShopItem(item: items[i]),
          ),
        ),
      ],
    );
  }
}

class _ShopItem extends StatelessWidget {
  final Map<String, dynamic> item;
  const _ShopItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final wallet = Get.find<WalletController>();
    final colors =
        (item['gradient'] as List).map((c) => Color(c as int)).toList();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: colors),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(14)),
                  ),
                  child: Center(
                    child: Text(
                      item['icon'] as String,
                      style: const TextStyle(fontSize: 44),
                    ),
                  ),
                ),
                if (item['isNew'] == true)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'NEW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                if (item['isHot'] == true)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'HOT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Text(
                  item['name'] as String,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          color: AppColors.coinGold,
                          size: 14,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          item['price'] as int == 0
                              ? 'FREE'
                              : '${_fmtCoins(item['price'] as int)} ${AppStrings.sashCoinShort}',
                          style: TextStyle(
                            color: item['price'] as int == 0
                                ? AppColors.success
                                : AppColors.coinGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () async {
                        final price = item['price'] as int;
                        final name = item['name'] as String;
                        final success =
                            await wallet.purchaseShopItem(name, price);
                        if (success) {
                          Get.snackbar(
                            price == 0 ? '🎉 Free!' : '✅ Purchased!',
                            '$name added to your inventory! ${price == 0 ? '' : '(-${_fmtCoins(price)} ${AppStrings.sashCoinShort})'}',
                            backgroundColor: AppColors.success,
                            colorText: Colors.white,
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: colors),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Buy',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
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
    );
  }
}
