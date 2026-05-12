import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Withdrawal History Screen ------------------------------------------------
class WithdrawalHistoryScreen extends StatefulWidget {
  const WithdrawalHistoryScreen({super.key});
  @override
  State<WithdrawalHistoryScreen> createState() =>
      _WithdrawalHistoryScreenState();
}

class _WithdrawalHistoryScreenState extends State<WithdrawalHistoryScreen> {
  String _filter = 'all';

  static const _filters = [
    {'id': 'all', 'label': 'All'},
    {'id': 'pending', 'label': 'Pending'},
    {'id': 'completed', 'label': 'Completed'},
    {'id': 'failed', 'label': 'Failed'},
  ];

  static final _withdrawals = [
    _Withdrawal(
      'w1',
      'PayPal',
      'paypal@example.com',
      50.00,
      'completed',
      DateTime.now().subtract(const Duration(days: 2)),
      '3-5 business days',
    ),
    _Withdrawal(
      'w2',
      'Chase Bank',
      '****4521',
      100.00,
      'completed',
      DateTime.now().subtract(const Duration(days: 7)),
      '1-3 business days',
    ),
    _Withdrawal(
      'w3',
      'PayPal',
      'paypal@example.com',
      25.00,
      'pending',
      DateTime.now().subtract(const Duration(hours: 6)),
      'Processing...',
    ),
    _Withdrawal(
      'w4',
      'Chase Bank',
      '****4521',
      75.00,
      'completed',
      DateTime.now().subtract(const Duration(days: 14)),
      '1-3 business days',
    ),
    _Withdrawal(
      'w5',
      'PayPal',
      'paypal@example.com',
      30.00,
      'failed',
      DateTime.now().subtract(const Duration(days: 20)),
      'Account verification required',
    ),
  ];

  List<_Withdrawal> get _filtered => _filter == 'all'
      ? _withdrawals
      : _withdrawals.where((w) => w.status == _filter).toList();

  double get _totalWithdrawn => _withdrawals
      .where((w) => w.status == 'completed')
      .fold(0.0, (s, w) => s + w.amount);
  double get _pendingAmount => _withdrawals
      .where((w) => w.status == 'pending')
      .fold(0.0, (s, w) => s + w.amount);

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
          'Withdrawal History',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.withdrawal),
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Withdraw',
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
      body: Column(
        children: [
          // Summary
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _WithdrawStat(
                    'Total Withdrawn',
                    '\$${_totalWithdrawn.toStringAsFixed(2)}',
                    Icons.account_balance_rounded,
                  ),
                ),
                Container(width: 1, height: 40, color: Colors.white24),
                Expanded(
                  child: _WithdrawStat(
                    'Pending',
                    '\$${_pendingAmount.toStringAsFixed(2)}',
                    Icons.pending_rounded,
                  ),
                ),
                Container(width: 1, height: 40, color: Colors.white24),
                Expanded(
                  child: _WithdrawStat(
                    'Withdrawals',
                    '${_withdrawals.length}',
                    Icons.receipt_long_rounded,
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
          // List
          Expanded(
            child: _filtered.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('📋', style: TextStyle(fontSize: 48)),
                        SizedBox(height: 12),
                        Text(
                          'No withdrawals found',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) {
                      final w = _filtered[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: w.status == 'pending'
                              ? AppColors.warning.withValues(alpha: 0.06)
                              : AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: w.status == 'pending'
                                ? AppColors.warning.withValues(alpha: 0.3)
                                : AppColors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: _statusColor(w.status)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _statusIcon(w.status),
                                color: _statusColor(w.status),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    w.method,
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    w.account,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                                  Text(
                                    w.note,
                                    style: TextStyle(
                                      color: _statusColor(w.status),
                                      fontSize: 10,
                                    ),
                                  ),
                                  Text(
                                    _timeAgo(w.createdAt),
                                    style: const TextStyle(
                                      color: AppColors.grey,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '\$${w.amount.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusColor(w.status)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    w.status.toUpperCase(),
                                    style: TextStyle(
                                      color: _statusColor(w.status),
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                    ),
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

  Color _statusColor(String s) {
    switch (s) {
      case 'completed':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'failed':
        return AppColors.error;
      default:
        return AppColors.grey;
    }
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'completed':
        return Icons.check_circle_rounded;
      case 'pending':
        return Icons.pending_rounded;
      case 'failed':
        return Icons.cancel_rounded;
      default:
        return Icons.help_rounded;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    return '${diff.inMinutes}m ago';
  }
}

class _WithdrawStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _WithdrawStat(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Icon(icon, color: Colors.white70, size: 16),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins',
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 9),
            textAlign: TextAlign.center,
          ),
        ],
      );
}

class _Withdrawal {
  final String id, method, account, status, note;
  final double amount;
  final DateTime createdAt;
  const _Withdrawal(
    this.id,
    this.method,
    this.account,
    this.amount,
    this.status,
    this.createdAt,
    this.note,
  );
}
