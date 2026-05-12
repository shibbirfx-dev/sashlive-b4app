import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Stickers Store  SashLive-style sticker packs for chat and live
class StickersStoreScreen extends StatefulWidget {
  const StickersStoreScreen({super.key});
  @override
  State<StickersStoreScreen> createState() => _StickersStoreScreenState();
}

class _StickersStoreScreenState extends State<StickersStoreScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  static const _tabs = ['All Packs', 'Owned', 'Free'];

  static final _packs = [
    {
      'id': 'pack_love',
      'name': 'Love & Hearts',
      'preview': ['❤️', '💕', '💖', '💗', '💝', '💘'],
      'price': 0,
      'owned': true,
      'count': 12,
      'color': const Color(0xFFFF4D8D),
    },
    {
      'id': 'pack_fun',
      'name': 'Fun & Funny',
      'preview': ['😂', '🤣', '😜', '🤪', '😝', '🙃'],
      'price': 0,
      'owned': true,
      'count': 16,
      'color': const Color(0xFFFF8C42),
    },
    {
      'id': 'pack_animals',
      'name': 'Cute Animals',
      'preview': ['🐱', '🐶', '🐰', '🐼', '🦊', '🐨'],
      'price': 100,
      'owned': false,
      'count': 20,
      'color': const Color(0xFF4CAF50),
    },
    {
      'id': 'pack_food',
      'name': 'Yummy Food',
      'preview': ['🍕', '🍔', '🍜', '🍣', '🍰', '🧁'],
      'price': 100,
      'owned': false,
      'count': 18,
      'color': const Color(0xFFFF9800),
    },
    {
      'id': 'pack_galaxy',
      'name': 'Galaxy & Space',
      'preview': ['🌌', '⭐', '🚀', '🌙', '🪐', '☄️'],
      'price': 200,
      'owned': false,
      'count': 15,
      'color': const Color(0xFF6A11CB),
    },
    {
      'id': 'pack_sports',
      'name': 'Sports & Games',
      'preview': ['⚽', '🏀', '🎮', '🏆', '🎯', '🎲'],
      'price': 150,
      'owned': false,
      'count': 14,
      'color': const Color(0xFF2196F3),
    },
    {
      'id': 'pack_vip',
      'name': 'VIP Exclusive',
      'preview': ['👑', '💎', '✨', '🌟', '💫', '🎊'],
      'price': 500,
      'owned': false,
      'count': 24,
      'color': const Color(0xFFFFD700),
      'vipRequired': 2,
    },
    {
      'id': 'pack_seasonal',
      'name': 'Seasonal Special',
      'preview': ['🎄', '🎃', '🎆', '🌸', '☃️', '🎑'],
      'price': 0,
      'owned': false,
      'count': 10,
      'color': const Color(0xFFE91E63),
      'eventOnly': true,
    },
  ];

  String _selectedTab = 'All Packs';
  String? _expandedPack;

  List<Map<String, dynamic>> get _filteredPacks {
    switch (_selectedTab) {
      case 'Owned':
        return _packs.where((p) => p['owned'] as bool).toList();
      case 'Free':
        return _packs.where((p) => p['price'] == 0).toList();
      default:
        return _packs;
    }
  }

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) {
        setState(() => _selectedTab = _tabs[_tabCtrl.index]);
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Sticker Store'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700),
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredPacks.length,
        itemBuilder: (_, i) {
          final pack = _filteredPacks[i];
          final isExpanded = _expandedPack == pack['id'];
          return _PackCard(
            pack: pack,
            isExpanded: isExpanded,
            onToggle: () => setState(() {
              _expandedPack = isExpanded ? null : pack['id'] as String;
            }),
            onBuy: () => _buyPack(pack),
          );
        },
      ),
    );
  }

  void _buyPack(Map<String, dynamic> pack) {
    final price = pack['price'] as int;
    final vipRequired = pack['vipRequired'] as int?;
    final eventOnly = pack['eventOnly'] as bool? ?? false;

    if (eventOnly) {
      Get.snackbar('Event Only', 'Available during special events only',
          backgroundColor: AppColors.surface, colorText: AppColors.white,);
      return;
    }

    if (vipRequired != null) {
      Get.snackbar(
          'VIP Required', 'You need VIP Level $vipRequired to unlock this pack',
          backgroundColor: AppColors.surface, colorText: AppColors.white,);
      return;
    }

    if (price == 0) {
      setState(() => (pack as Map)['owned'] = true);
      Get.snackbar(
          '? Added!', '${pack['name']} stickers added to your collection',
          backgroundColor: AppColors.success, colorText: Colors.white,);
      return;
    }

    final mock = MockService.enabled ? Get.find<MockService>() : null;
    if (mock != null && !mock.spendCoins(price)) {
      Get.snackbar('Not Enough Coins', 'You need $price coins',
          backgroundColor: AppColors.error, colorText: Colors.white,);
      return;
    }

    setState(() => (pack as Map)['owned'] = true);
    Get.snackbar('? Purchased!', '${pack['name']} pack unlocked!',
        backgroundColor: AppColors.success, colorText: Colors.white,);
  }
}

class _PackCard extends StatelessWidget {
  final Map<String, dynamic> pack;
  final bool isExpanded;
  final VoidCallback onToggle;
  final VoidCallback onBuy;

  const _PackCard({
    required this.pack,
    required this.isExpanded,
    required this.onToggle,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final color = pack['color'] as Color;
    final owned = pack['owned'] as bool;
    final price = pack['price'] as int;
    final preview = pack['preview'] as List<String>;
    final vipRequired = pack['vipRequired'] as int?;
    final eventOnly = pack['eventOnly'] as bool? ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: owned ? color.withValues(alpha: 0.4) : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          // Header
          GestureDetector(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Preview emojis
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withValues(alpha: 0.3)),
                    ),
                    child: GridView.count(
                      crossAxisCount: 3,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(4),
                      children: preview
                          .take(6)
                          .map((e) => Center(
                                child: Text(e,
                                    style: const TextStyle(fontSize: 12),),
                              ),)
                          .toList(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(pack['name'] as String,
                                style: const TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,),),
                            if (vipRequired != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1,),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.accent.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text('VIP$vipRequired+',
                                    style: const TextStyle(
                                        color: AppColors.accent,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,),),
                              ),
                            ],
                            if (eventOnly) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1,),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text('EVENT',
                                    style: TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,),),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text('${pack['count']} stickers',
                            style: const TextStyle(
                                color: AppColors.grey, fontSize: 11,),),
                        const SizedBox(height: 4),
                        Text(
                          owned
                              ? '? In your collection'
                              : price == 0
                                  ? 'Free'
                                  : '$price ??',
                          style: TextStyle(
                              color: owned
                                  ? AppColors.success
                                  : price == 0
                                      ? AppColors.success
                                      : AppColors.coinGold,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,),
                        ),
                      ],
                    ),
                  ),
                  // Action
                  if (!owned)
                    GestureDetector(
                      onTap: onBuy,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8,),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          price == 0 ? 'Get' : 'Buy',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,),
                        ),
                      ),
                    )
                  else
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.grey,
                    ),
                ],
              ),
            ),
          ),
          // Expanded sticker grid
          if (isExpanded && owned)
            Container(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 6,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: [
                      ...preview,
                      ...preview.reversed,
                    ]
                        .take(pack['count'] as int)
                        .map((e) => Container(
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(e,
                                    style: const TextStyle(fontSize: 20),),
                              ),
                            ),)
                        .toList(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

