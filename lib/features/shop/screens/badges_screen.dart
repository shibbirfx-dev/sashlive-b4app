import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Badges Shop  SashLive-style profile badges
class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});
  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int? _equippedBadge;

  static const _categories = ['All', 'Profile', 'Chat', 'Live', 'Special'];

  static final _badges = [
    {
      'id': 0,
      'name': 'Newcomer',
      'emoji': '🌱',
      'desc': 'Just getting started',
      'price': 0,
      'category': 'Profile',
      'owned': true,
      'color': const Color(0xFF4CAF50),
    },
    {
      'id': 1,
      'name': 'Verified',
      'emoji': '✅',
      'desc': 'Identity verified',
      'price': 0,
      'category': 'Profile',
      'owned': true,
      'color': const Color(0xFF2196F3),
    },
    {
      'id': 2,
      'name': 'Star Host',
      'emoji': '⭐',
      'desc': 'Top performing host',
      'price': 500,
      'category': 'Profile',
      'owned': false,
      'color': const Color(0xFFFFD700),
    },
    {
      'id': 3,
      'name': 'Super Fan',
      'emoji': '🔥',
      'desc': 'Dedicated supporter',
      'price': 300,
      'category': 'Profile',
      'owned': false,
      'color': const Color(0xFFFF5722),
    },
    {
      'id': 4,
      'name': 'Chatterbox',
      'emoji': '💬',
      'desc': 'Active in chat',
      'price': 200,
      'category': 'Chat',
      'owned': false,
      'color': const Color(0xFF9C27B0),
    },
    {
      'id': 5,
      'name': 'Gifter',
      'emoji': '🎁',
      'desc': 'Generous gift sender',
      'price': 400,
      'category': 'Chat',
      'owned': false,
      'color': const Color(0xFFFF4D8D),
    },
    {
      'id': 6,
      'name': 'Streamer',
      'emoji': '📡',
      'desc': 'Regular live streamer',
      'price': 300,
      'category': 'Live',
      'owned': false,
      'color': const Color(0xFFE91E63),
    },
    {
      'id': 7,
      'name': 'PK Champion',
      'emoji': '⚔️',
      'desc': 'Won 10+ PK battles',
      'price': 800,
      'category': 'Live',
      'owned': false,
      'color': const Color(0xFF673AB7),
    },
    {
      'id': 8,
      'name': 'Party Host',
      'emoji': '🎉',
      'desc': 'Hosted 5+ party rooms',
      'price': 600,
      'category': 'Live',
      'owned': false,
      'color': const Color(0xFFFF9800),
    },
    {
      'id': 9,
      'name': 'Diamond VIP',
      'emoji': '💎',
      'desc': 'Diamond tier member',
      'price': 0,
      'category': 'Special',
      'owned': false,
      'color': const Color(0xFF00BCD4),
      'vipRequired': 5,
    },
    {
      'id': 10,
      'name': 'Legend',
      'emoji': '🏆',
      'desc': 'Legendary status',
      'price': 2000,
      'category': 'Special',
      'owned': false,
      'color': const Color(0xFFFFD700),
    },
    {
      'id': 11,
      'name': 'Anniversary',
      'emoji': '🎂',
      'desc': '1 year on platform',
      'price': 0,
      'category': 'Special',
      'owned': false,
      'color': const Color(0xFFFF4D8D),
      'eventOnly': true,
    },
  ];

  String _selectedCategory = 'All';

  List<Map<String, dynamic>> get _filteredBadges {
    if (_selectedCategory == 'All') return _badges;
    return _badges.where((b) => b['category'] == _selectedCategory).toList();
  }

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _categories.length, vsync: this);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) {
        setState(() => _selectedCategory = _categories[_tabCtrl.index]);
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
        title: const Text('Badges'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          tabs: _categories.map((c) => Tab(text: c)).toList(),
        ),
      ),
      body: Column(
        children: [
          // Equipped badge preview
          if (_equippedBadge != null) _buildEquippedPreview(),
          // Badge grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: _filteredBadges.length,
              itemBuilder: (_, i) {
                final badge = _filteredBadges[i];
                return _BadgeCard(
                  badge: badge,
                  isEquipped: _equippedBadge == badge['id'],
                  onTap: () => _handleBadgeTap(badge),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquippedPreview() {
    final badge = _badges.firstWhere((b) => b['id'] == _equippedBadge);
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF1A0A2E), Color(0xFF2D1B4E)],),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(badge['emoji'] as String, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Equipped: ${badge['name']}',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,),),
                Text(badge['desc'] as String,
                    style:
                        const TextStyle(color: AppColors.grey, fontSize: 11),),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _equippedBadge = null),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppColors.error.withValues(alpha: 0.4)),
              ),
              child: const Text('Remove',
                  style: TextStyle(
                      color: AppColors.error,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,),),
            ),
          ),
        ],
      ),
    );
  }

  void _handleBadgeTap(Map<String, dynamic> badge) {
    final owned = badge['owned'] as bool;
    final price = badge['price'] as int;
    final eventOnly = badge['eventOnly'] as bool? ?? false;
    final vipRequired = badge['vipRequired'] as int?;

    if (eventOnly) {
      Get.snackbar('Event Only', 'This badge is only available during events',
          backgroundColor: AppColors.surface, colorText: AppColors.white,);
      return;
    }

    if (vipRequired != null) {
      Get.snackbar('VIP Required',
          'You need VIP Level $vipRequired to unlock this badge',
          backgroundColor: AppColors.surface, colorText: AppColors.white,);
      return;
    }

    if (!owned && price > 0) {
      _showBuyDialog(badge);
      return;
    }

    if (owned) {
      setState(() => _equippedBadge = badge['id'] as int);
      Get.snackbar('? Equipped', '${badge['name']} badge equipped!',
          backgroundColor: AppColors.primary, colorText: Colors.white,);
    }
  }

  void _showBuyDialog(Map<String, dynamic> badge) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Text(badge['emoji'] as String,
                style: const TextStyle(fontSize: 24),),
            const SizedBox(width: 8),
            Text(badge['name'] as String,
                style: const TextStyle(color: AppColors.white),),
          ],
        ),
        content: Text(
          'Buy this badge for ${badge['price']} coins?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child:
                const Text('Cancel', style: TextStyle(color: AppColors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              final mock = MockService.enabled ? Get.find<MockService>() : null;
              if (mock != null && !mock.spendCoins(badge['price'] as int)) {
                Get.snackbar(
                    'Not Enough Coins', 'You need ${badge['price']} coins',
                    backgroundColor: AppColors.error, colorText: Colors.white,);
                return;
              }
              setState(() {
                (badge as Map)['owned'] = true;
                _equippedBadge = badge['id'] as int;
              });
              Get.snackbar('? Purchased!',
                  '${badge['name']} badge unlocked and equipped!',
                  backgroundColor: AppColors.success, colorText: Colors.white,);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Buy'),
          ),
        ],
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  final Map<String, dynamic> badge;
  final bool isEquipped;
  final VoidCallback onTap;

  const _BadgeCard({
    required this.badge,
    required this.isEquipped,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = badge['color'] as Color;
    final owned = badge['owned'] as bool;
    final eventOnly = badge['eventOnly'] as bool? ?? false;
    final vipRequired = badge['vipRequired'] as int?;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isEquipped ? AppColors.primary : AppColors.border,
            width: isEquipped ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: color.withValues(alpha: 0.4), width: 2,),
                    ),
                    child: Center(
                      child: Text(badge['emoji'] as String,
                          style: const TextStyle(fontSize: 24),),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(badge['name'] as String,
                      style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,),
                  const SizedBox(height: 2),
                  Text(
                    owned
                        ? (isEquipped ? '? Equipped' : 'Owned')
                        : eventOnly
                            ? '?? Event'
                            : vipRequired != null
                                ? 'VIP$vipRequired+'
                                : '${badge['price']} ??',
                    style: TextStyle(
                        color: owned
                            ? (isEquipped
                                ? AppColors.primary
                                : AppColors.success)
                            : AppColors.grey,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            if (!owned && !eventOnly && vipRequired == null)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.lock_rounded,
                      color: AppColors.grey, size: 10,),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

