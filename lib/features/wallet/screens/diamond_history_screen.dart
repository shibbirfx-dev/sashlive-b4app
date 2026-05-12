import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Diamond History Screen ---------------------------------------------------
class DiamondHistoryScreen extends StatefulWidget {
  const DiamondHistoryScreen({super.key});
  @override
  State<DiamondHistoryScreen> createState() => _DiamondHistoryScreenState();
}

class _DiamondHistoryScreenState extends State<DiamondHistoryScreen> {
  String _filter = 'all';

  static const _filters = [
    {'id': 'all', 'label': 'All'},
    {'id': 'earned', 'label': 'Earned'},
    {'id': 'withdrawn', 'label': 'Withdrawn'},
    {'id': 'converted', 'label': 'Converted'},
  ];

  static final _transactions = [
    _DiamondTx(
      '1',
      'earned',
      'Gift from Luna Star ?',
      'Universe gift during live',
      5000,
      DateTime.now().subtract(const Duration(hours: 1)),
    ),
    _DiamondTx(
      '2',
      'earned',
      'Gift from Alex Gamer 💎',
      'Galaxy gift during stream',
      3000,
      DateTime.now().subtract(const Duration(hours: 3)),
    ),
    _DiamondTx(
      '3',
      'withdrawn',
      'Withdrawal to Bank',
      'PayPal withdrawal processed',
      -10000,
      DateTime.now().subtract(const Duration(days: 1)),
    ),
    _DiamondTx(
      '4',
      'earned',
      'Weekly Ranking Reward',
      'Top 3 host this week',
      8000,
      DateTime.now().subtract(const Duration(days: 2)),
    ),
    _DiamondTx(
      '5',
      'converted',
      'Converted to Coins',
      '5,000 diamonds ? 5,000 coins',
      -5000,
      DateTime.now().subtract(const Duration(days: 3)),
    ),
    _DiamondTx(
      '6',
      'earned',
      'Gift from Sofia 💎',
      'Dragon gift during PK battle',
      12000,
      DateTime.now().subtract(const Duration(days: 4)),
    ),
    _DiamondTx(
      '7',
      'withdrawn',
      'Withdrawal to PayPal',
      'Monthly payout',
      -20000,
      DateTime.now().subtract(const Duration(days: 7)),
    ),
    _DiamondTx(
      '8',
      'earned',
      'Creator Fund Bonus',
      'Monthly creator bonus',
      2000,
      DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  List<_DiamondTx> get _filtered => _filter == 'all'
      ? _transactions
      : _transactions.where((t) => t.type == _filter).toList();

  int get _totalEarned =>
      _transactions.where((t) => t.amount > 0).fold(0, (s, t) => s + t.amount);
  int get _totalWithdrawn => _transactions
      .where((t) => t.type == 'withdrawn')
      .fold(0, (s, t) => s + t.amount.abs());
  int get _balance => _totalEarned - _totalWithdrawn;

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
          'Diamond History',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.account_balance_rounded,
              color: AppColors.white,
            ),
            onPressed: () => Get.toNamed(AppRoutes.withdrawal),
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
                colors: [Color(0xFF00BFFF), Color(0xFF0080FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _DiamondStat(
                        'Balance', _fmt(_balance), Icons.diamond_rounded),
                    _DiamondStat(
                      'Earned',
                      _fmt(_totalEarned),
                      Icons.arrow_downward_rounded,
                    ),
                    _DiamondStat(
                      'Withdrawn',
                      _fmt(_totalWithdrawn),
                      Icons.account_balance_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.info_rounded,
                          color: Colors.white70, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        '${_fmt(_balance)} diamonds = \$${(_balance / 10000).toStringAsFixed(2)} USD',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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
                final sel = _filter == f['id'];
                return GestureDetector(
                  onTap: () => setState(() => _filter = f['id']!),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: sel
                          ? const LinearGradient(
                              colors: [Color(0xFF00BFFF), Color(0xFF0080FF)],
                            )
                          : null,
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
          // List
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
                              ? const Color(0xFF00BFFF).withValues(alpha: 0.12)
                              : AppColors.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isPositive
                              ? Icons.diamond_rounded
                              : Icons.arrow_upward_rounded,
                          color: isPositive
                              ? const Color(0xFF00BFFF)
                              : AppColors.error,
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
                            Icons.diamond_rounded,
                            color: Color(0xFF00BFFF),
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${isPositive ? '+' : '-'}${tx.amount}',
                            style: TextStyle(
                              color: isPositive
                                  ? const Color(0xFF00BFFF)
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
}

class _DiamondStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _DiamondStat(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Icon(icon, color: Colors.white70, size: 16),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins',
            ),
          ),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 9)),
        ],
      );
}

class _DiamondTx {
  final String id, type, title, subtitle;
  final int amount;
  final DateTime createdAt;
  const _DiamondTx(
    this.id,
    this.type,
    this.title,
    this.subtitle,
    this.amount,
    this.createdAt,
  );
}
