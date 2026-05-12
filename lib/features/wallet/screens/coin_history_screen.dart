import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Coin History Screen ------------------------------------------------------
class CoinHistoryScreen extends StatefulWidget {
  const CoinHistoryScreen({super.key});
  @override
  State<CoinHistoryScreen> createState() => _CoinHistoryScreenState();
}

class _CoinHistoryScreenState extends State<CoinHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedFilter = 'all';

  static const _filters = [
    {'id': 'all', 'label': 'All'},
    {'id': 'earned', 'label': 'Earned'},
    {'id': 'spent', 'label': 'Spent'},
    {'id': 'received', 'label': 'Received'},
  ];

  static final _transactions = [
    _CoinTx(
      id: '1',
      type: 'earned',
      title: 'Gift Received',
      subtitle: 'From Luna Star ⭐ during live stream',
      amount: 5000,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    _CoinTx(
      id: '2',
      type: 'spent',
      title: 'Gift Sent',
      subtitle: 'Universe gift to Sofia 🌌',
      amount: -5000,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    _CoinTx(
      id: '3',
      type: 'earned',
      title: 'Daily Check-in',
      subtitle: 'Day 7 streak bonus',
      amount: 200,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    _CoinTx(
      id: '4',
      type: 'earned',
      title: 'Mission Completed',
      subtitle: 'Stream for 60 minutes',
      amount: 500,
      createdAt: DateTime.now().subtract(const Duration(hours: 8)),
    ),
    _CoinTx(
      id: '5',
      type: 'spent',
      title: 'VIP Subscription',
      subtitle: 'Gold VIP monthly',
      amount: -799,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    _CoinTx(
      id: '6',
      type: 'received',
      title: 'Referral Bonus',
      subtitle: 'Friend joined using your code',
      amount: 500,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
    ),
    _CoinTx(
      id: '7',
      type: 'earned',
      title: 'Top Gifter Reward',
      subtitle: 'Weekly ranking #3',
      amount: 10000,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    _CoinTx(
      id: '8',
      type: 'spent',
      title: 'Shop Purchase',
      subtitle: 'Galaxy Frame',
      amount: -800,
      createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
    ),
    _CoinTx(
      id: '9',
      type: 'earned',
      title: 'Coin Purchase',
      subtitle: '10,000 coin package',
      amount: 10000,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    _CoinTx(
      id: '10',
      type: 'spent',
      title: 'Battle Pass',
      subtitle: 'Season 1 Premium',
      amount: -980,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
  ];

  List<_CoinTx> get _filtered {
    if (_selectedFilter == 'all') return _transactions;
    return _transactions.where((t) => t.type == _selectedFilter).toList();
  }

  int get _totalEarned =>
      _transactions.where((t) => t.amount > 0).fold(0, (s, t) => s + t.amount);
  int get _totalSpent => _transactions
      .where((t) => t.amount < 0)
      .fold(0, (s, t) => s + t.amount.abs());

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
          '🪙 SashCoin History',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded, color: AppColors.white),
            onPressed: () {
              _showFilterSheet(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SumStat(
                    'Total Earned',
                    _fmt(_totalEarned),
                    AppColors.success,
                    Icons.arrow_downward_rounded,
                  ),
                ),
                Container(width: 1, height: 40, color: Colors.white12),
                Expanded(
                  child: _SumStat(
                    'Total Spent',
                    _fmt(_totalSpent),
                    AppColors.error,
                    Icons.arrow_upward_rounded,
                  ),
                ),
                Container(width: 1, height: 40, color: Colors.white12),
                Expanded(
                  child: _SumStat(
                    'Net',
                    _fmt(_totalEarned - _totalSpent),
                    AppColors.coinGold,
                    Icons.monetization_on_rounded,
                  ),
                ),
              ],
            ),
          ),
          // Filter chips
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _filters.length,
              itemBuilder: (_, i) {
                final f = _filters[i];
                final sel = _selectedFilter == f['id'];
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = f['id']!),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.primaryGradient : null,
                      color: sel ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: sel ? Colors.transparent : AppColors.border,
                      ),
                    ),
                    child: Text(
                      f['label']!,
                      style: TextStyle(
                        color: sel ? Colors.white : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Transaction list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final tx = _filtered[i];
                final isPositive = tx.amount > 0;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isPositive
                              ? AppColors.success.withValues(alpha: 0.12)
                              : AppColors.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isPositive
                              ? Icons.arrow_downward_rounded
                              : Icons.arrow_upward_rounded,
                          color:
                              isPositive ? AppColors.success : AppColors.error,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tx.title,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              tx.subtitle,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              _timeAgo(tx.createdAt),
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: AppColors.coinGold,
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${isPositive ? '+' : '-'}${tx.amount}',
                            style: TextStyle(
                              color: isPositive
                                  ? AppColors.success
                                  : AppColors.error,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Transactions',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _filters.map((f) {
                  final sel = _selectedFilter == f['id'];
                  return GestureDetector(
                    onTap: () {
                      setModalState(() {});
                      setState(() => _selectedFilter = f['id']!);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: sel ? AppColors.primaryGradient : null,
                        color: sel ? null : AppColors.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: sel ? Colors.transparent : AppColors.border,
                        ),
                      ),
                      child: Text(
                        f['label']!,
                        style: TextStyle(
                          color: sel ? Colors.white : AppColors.textSecondary,
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Get.back(),
                  child: const Text(
                    'Apply Filter',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SumStat extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;
  const _SumStat(this.label, this.value, this.color, this.icon);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins',
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 9),
            textAlign: TextAlign.center,
          ),
        ],
      );
}

class _CoinTx {
  final String id, type, title, subtitle;
  final int amount;
  final DateTime createdAt;
  const _CoinTx({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.createdAt,
  });
}
