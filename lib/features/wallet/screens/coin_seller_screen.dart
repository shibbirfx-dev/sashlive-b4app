import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Coin Seller Screen  SashLive-style P2P coin marketplace
/// Users can buy/sell coins directly from verified sellers
class CoinSellerScreen extends StatefulWidget {
  const CoinSellerScreen({super.key});
  @override
  State<CoinSellerScreen> createState() => _CoinSellerScreenState();
}

class _CoinSellerScreenState extends State<CoinSellerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _selectedAmount = 1000;

  static const _amounts = [500, 1000, 2000, 5000, 10000, 50000];

  // Mock sellers
  static final _sellers = [
    {
      'name': 'CoinKing 💎',
      'avatar': 'https://i.pravatar.cc/150?img=20',
      'rating': 4.9,
      'trades': 1240,
      'price': 0.95,
      'available': 50000,
      'verified': true,
    },
    {
      'name': 'StarSeller ✨',
      'avatar': 'https://i.pravatar.cc/150?img=22',
      'rating': 4.8,
      'trades': 890,
      'price': 0.97,
      'available': 30000,
      'verified': true,
    },
    {
      'name': 'FastCoins 💎',
      'avatar': 'https://i.pravatar.cc/150?img=25',
      'rating': 4.7,
      'trades': 560,
      'price': 0.98,
      'available': 20000,
      'verified': false,
    },
    {
      'name': 'TrustTrade 🤝',
      'avatar': 'https://i.pravatar.cc/150?img=30',
      'rating': 4.6,
      'trades': 340,
      'price': 0.99,
      'available': 15000,
      'verified': true,
    },
    {
      'name': 'QuickSell ⚡',
      'avatar': 'https://i.pravatar.cc/150?img=35',
      'rating': 4.5,
      'trades': 210,
      'price': 1.00,
      'available': 10000,
      'verified': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) setState(() {});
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
        title: const Text('SashCoin Seller'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Get.toNamed(AppRoutes.coinHistory),
          ),
        ],
      ),
      body: Column(
        children: [
          // Balance card
          _buildBalanceCard(),
          // Tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              indicatorSize: TabBarIndicatorSize.label,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              tabs: const [
                Tab(text: '💎 Buy Coins'),
                Tab(text: '💎 Sell Coins'),
              ],
            ),
          ),
          // Amount selector
          _buildAmountSelector(),
          // Sellers list
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildSellersList(buying: true),
                _buildSellersList(buying: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Text('🪙', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Balance',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${MockData.currentUser.coins} Coins',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Top Up',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Amount',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _amounts.map((amount) {
              final sel = _selectedAmount == amount;
              return GestureDetector(
                onTap: () => setState(() => _selectedAmount = amount),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: sel ? AppColors.primaryGradient : null,
                    color: sel ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: sel ? Colors.transparent : AppColors.border,
                    ),
                  ),
                  child: Text(
                    _fmtCoins(amount),
                    style: TextStyle(
                      color: sel ? Colors.white : AppColors.grey,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildSellersList({required bool buying}) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _sellers.length,
      itemBuilder: (_, i) {
        final seller = _sellers[i];
        final price = seller['price'] as double;
        final usdCost = (_selectedAmount * price / 1000).toStringAsFixed(2);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              // Avatar
              Stack(
                children: [
                  ClipOval(
                    child: Image.network(
                      seller['avatar'] as String,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 44,
                        height: 44,
                        color: AppColors.card,
                        child: const Icon(
                          Icons.person_rounded,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ),
                  if (seller['verified'] as bool)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.background,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 9,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 10),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          seller['name'] as String,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        if (seller['verified'] as bool) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            color: AppColors.primary,
                            size: 13,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: AppColors.coinGold,
                          size: 12,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${seller['rating']}',
                          style: const TextStyle(
                            color: AppColors.coinGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${seller['trades']} trades',
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.monetization_on,
                          color: AppColors.coinGold,
                          size: 11,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${_fmtCoins(seller['available'] as int)} available',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Price + action
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$$usdCost',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    'for ${_fmtCoins(_selectedAmount)} coins',
                    style: const TextStyle(color: AppColors.grey, fontSize: 10),
                  ),
                  const SizedBox(height: 6),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _confirmTrade(seller, buying),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: buying
                              ? AppColors.primaryGradient
                              : AppColors.pkGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          buying ? 'Buy' : 'Sell',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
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
      },
    );
  }

  void _confirmTrade(Map<String, dynamic> seller, bool buying) {
    final price = seller['price'] as double;
    final usdCost = (_selectedAmount * price / 1000).toStringAsFixed(2);
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          buying ? '💎 Confirm Purchase' : '💎 Confirm Sale',
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TradeRow('Seller', seller['name'] as String),
            _TradeRow('Amount', '${_fmtCoins(_selectedAmount)} coins'),
            _TradeRow('Price', '\$$usdCost USD'),
            _TradeRow('Rate', '${(price * 100).toStringAsFixed(0)}% of market'),
          ],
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
              HapticFeedback.mediumImpact();
              Get.snackbar(
                buying ? '✅ Purchase Successful!' : '✅ Sale Successful!',
                buying
                    ? 'You received ${_fmtCoins(_selectedAmount)} coins!'
                    : 'You sold ${_fmtCoins(_selectedAmount)} coins!',
                backgroundColor: AppColors.success,
                colorText: Colors.white,
                duration: const Duration(seconds: 3),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  String _fmtCoins(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K';
    return n.toString();
  }
}

class _TradeRow extends StatelessWidget {
  final String label;
  final String value;
  const _TradeRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
