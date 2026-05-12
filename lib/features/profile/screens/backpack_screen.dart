import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Backpack item data -------------------------------------------------------
final _backpackItems = [
  // Gift cards
  {
    'id': 'bp_001',
    'type': 'gift_card',
    'name': 'Rose Gift Card',
    'emoji': '🌹',
    'value': '10 Roses',
    'coins': 10,
    'qty': 5,
    'color': 0xFFFF4D8D,
    'expiry': '30 days',
    'usable': true,
  },
  {
    'id': 'bp_002',
    'type': 'gift_card',
    'name': 'Heart Gift Card',
    'emoji': '❤️',
    'value': '5 Hearts',
    'coins': 25,
    'qty': 2,
    'color': 0xFFFF4444,
    'expiry': '14 days',
    'usable': true,
  },
  {
    'id': 'bp_003',
    'type': 'gift_card',
    'name': 'Diamond Ring Card',
    'emoji': '💍',
    'value': '1 Diamond Ring',
    'coins': 100,
    'qty': 1,
    'color': 0xFF00BFFF,
    'expiry': '7 days',
    'usable': true,
  },
  // Reward vouchers
  {
    'id': 'bp_004',
    'type': 'voucher',
    'name': 'Coin Voucher',
    'emoji': '🪙',
    'value': '500 Coins',
    'coins': 500,
    'qty': 1,
    'color': 0xFFFFD700,
    'expiry': '7 days',
    'usable': true,
  },
  {
    'id': 'bp_005',
    'type': 'voucher',
    'name': 'VIP Trial',
    'emoji': '👑',
    'value': '3-Day Gold VIP',
    'coins': 0,
    'qty': 1,
    'color': 0xFFFFD700,
    'expiry': '3 days',
    'usable': true,
  },
  // Frames & effects
  {
    'id': 'bp_006',
    'type': 'frame',
    'name': 'Star Frame',
    'emoji': '⭐',
    'value': 'Profile Frame',
    'coins': 0,
    'qty': 1,
    'color': 0xFFFF8C42,
    'expiry': '30 days',
    'usable': true,
  },
  {
    'id': 'bp_007',
    'type': 'effect',
    'name': 'Galaxy Entry',
    'emoji': '🌌',
    'value': 'Entry Animation',
    'coins': 0,
    'qty': 1,
    'color': 0xFF6A11CB,
    'expiry': '15 days',
    'usable': true,
  },
  // Task rewards
  {
    'id': 'bp_008',
    'type': 'reward',
    'name': 'Task Reward',
    'emoji': '🎁',
    'value': '200 Coins',
    'coins': 200,
    'qty': 3,
    'color': 0xFF00C853,
    'expiry': '14 days',
    'usable': true,
  },
  // Expired
  {
    'id': 'bp_009',
    'type': 'gift_card',
    'name': 'Yacht Card',
    'emoji': '🛥️',
    'value': '1 Yacht',
    'coins': 1000,
    'qty': 1,
    'color': 0xFF888888,
    'expiry': 'Expired',
    'usable': false,
  },
];

const _tabs = ['All', 'Gift Cards', 'Vouchers', 'Frames', 'Rewards'];

class BackpackScreen extends StatefulWidget {
  const BackpackScreen({super.key});
  @override
  State<BackpackScreen> createState() => _BackpackScreenState();
}

class _BackpackScreenState extends State<BackpackScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final RxList<Map<String, dynamic>> _items = RxList.from(_backpackItems);

  List<Map<String, dynamic>> _filtered(String tab) {
    if (tab == 'All') return _items;
    final typeMap = {
      'Gift Cards': 'gift_card',
      'Vouchers': 'voucher',
      'Frames': 'frame',
      'Rewards': 'reward',
    };
    final type = typeMap[tab];
    if (type == null) return _items;
    // 'Frames' tab should show both 'frame' and 'effect' types
    if (type == 'frame') {
      return _items
          .where((i) => i['type'] == 'frame' || i['type'] == 'effect')
          .toList();
    }
    return _items.where((i) => i['type'] == type).toList();
  }

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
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
        title: const Text('Backpack'),
        backgroundColor: AppColors.background,
        elevation: 0,
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: Column(
        children: [
          // Summary bar
          _SummaryBar(items: _items),
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: _tabs.map((tab) {
                return Obx(() {
                  final filtered = _filtered(tab);
                  if (filtered.isEmpty) {
                    return _EmptyBackpack(tab: tab);
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.all(14),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _BackpackCard(
                      item: filtered[i],
                      onUse: () => _useItem(filtered[i]),
                    ),
                  );
                });
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  void _useItem(Map<String, dynamic> item) {
    if (item['usable'] == false) {
      Get.snackbar(
        'Expired',
        'This item has expired.',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return;
    }
    Get.bottomSheet(
      _UseItemSheet(
        item: item,
        onConfirm: () {
          Get.back();
          final idx = _items.indexWhere((i) => i['id'] == item['id']);
          if (idx >= 0) {
            final qty = (item['qty'] as int) - 1;
            if (qty <= 0) {
              _items.removeAt(idx);
            } else {
              final updated = Map<String, dynamic>.from(_items[idx]);
              updated['qty'] = qty;
              _items[idx] = updated;
            }
          }
          Get.snackbar(
            '✅ Used!',
            '${item['name']} has been applied.',
            backgroundColor: AppColors.success,
            colorText: Colors.white,
          );
        },
      ),
      backgroundColor: Colors.transparent,
    );
  }
}

// --- Summary Bar --------------------------------------------------------------
class _SummaryBar extends StatelessWidget {
  final RxList<Map<String, dynamic>> items;
  const _SummaryBar({required this.items});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = items.length;
      final usable = items.where((i) => i['usable'] == true).length;
      final expiring = items.where((i) {
        final e = i['expiry'] as String;
        return e.contains('day') && int.tryParse(e.split(' ').first) != null
            ? int.parse(e.split(' ').first) <= 3
            : false;
      }).length;

      return Container(
        margin: const EdgeInsets.fromLTRB(14, 8, 14, 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E0A3C), Color(0xFF2A1050)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _SumCell('Total Items', '$total', AppColors.white),
            Container(width: 1, height: 28, color: AppColors.border),
            _SumCell('Usable', '$usable', AppColors.success),
            Container(width: 1, height: 28, color: AppColors.border),
            _SumCell('Expiring Soon', '$expiring', AppColors.warning),
          ],
        ),
      );
    });
  }
}

class _SumCell extends StatelessWidget {
  final String label, value;
  final Color color;
  const _SumCell(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.grey, fontSize: 10),
          ),
        ],
      );
}

// --- Backpack Card ------------------------------------------------------------
class _BackpackCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onUse;
  const _BackpackCard({required this.item, required this.onUse});

  @override
  Widget build(BuildContext context) {
    final color = Color(item['color'] as int);
    final usable = item['usable'] as bool;
    final qty = item['qty'] as int;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onUse();
      },
      child: Container(
        decoration: BoxDecoration(
          color: usable ? color.withValues(alpha: 0.08) : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: usable ? color.withValues(alpha: 0.35) : AppColors.border,
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Emoji + qty
                  Row(
                    children: [
                      Text(
                        item['emoji'] as String,
                        style: const TextStyle(fontSize: 28),
                      ),
                      const Spacer(),
                      if (qty > 1)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '×$qty',
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    item['name'] as String,
                    style: TextStyle(
                      color: usable ? AppColors.white : AppColors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item['value'] as String,
                    style: TextStyle(
                      color: usable ? color : AppColors.grey,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Expiry + use button
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item['expiry'] as String,
                          style: TextStyle(
                            color: usable ? AppColors.warning : AppColors.error,
                            fontSize: 9,
                          ),
                        ),
                      ),
                      if (usable)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Use',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Expired overlay
            if (!usable)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text(
                      'EXPIRED',
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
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
}

// --- Use Item Sheet -----------------------------------------------------------
class _UseItemSheet extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onConfirm;
  const _UseItemSheet({required this.item, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    final color = Color(item['color'] as int);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
          const SizedBox(height: 16),
          Text(item['emoji'] as String, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 10),
          Text(
            item['name'] as String,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item['value'] as String,
            style: TextStyle(color: color, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            'Expires: ${item['expiry']}',
            style: const TextStyle(color: AppColors.warning, fontSize: 12),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Text(
                      'Cancel',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    onConfirm();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Use Now',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Empty State --------------------------------------------------------------
class _EmptyBackpack extends StatelessWidget {
  final String tab;
  const _EmptyBackpack({required this.tab});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📦', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              'No $tab items',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Complete tasks or buy from the shop',
              style: TextStyle(color: AppColors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                Get.back();
                Get.toNamed(AppRoutes.shop);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Go to Shop',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}
