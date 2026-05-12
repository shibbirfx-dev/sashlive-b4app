import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/features/wallet/controllers/wallet_controller.dart'
    as sashlive_wallet;

// --- P2P Coin Trading Screen --------------------------------------------------
class P2PTradingScreen extends StatefulWidget {
  const P2PTradingScreen({super.key});
  @override
  State<P2PTradingScreen> createState() => _P2PTradingScreenState();
}

class _P2PTradingScreenState extends State<P2PTradingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _amountCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  String _tradeType = 'buy'; // buy or sell
  String _selectedPayment = 'Bank Transfer';

  static const _paymentMethods = [
    'Bank Transfer',
    'PayPal',
    'Venmo',
    'Cash App',
    'Crypto',
  ];

  // Mock P2P listings
  static final _listings = [
    const _P2PListing(
      id: 'l1',
      sellerName: 'Luna Star',
      sellerAvatar: 'https://i.pravatar.cc/150?img=5',
      sellerRating: 4.9,
      sellerTrades: 234,
      coins: 10000,
      priceUsd: 0.95,
      minOrder: 1000,
      maxOrder: 10000,
      paymentMethods: ['Bank Transfer', 'PayPal'],
      isOnline: true,
      type: 'sell',
    ),
    const _P2PListing(
      id: 'l2',
      sellerName: 'Alex Gamer',
      sellerAvatar: 'https://i.pravatar.cc/150?img=8',
      sellerRating: 4.7,
      sellerTrades: 89,
      coins: 50000,
      priceUsd: 0.92,
      minOrder: 5000,
      maxOrder: 50000,
      paymentMethods: ['Venmo', 'Cash App'],
      isOnline: false,
      type: 'sell',
    ),
    const _P2PListing(
      id: 'l3',
      sellerName: 'Sofia',
      sellerAvatar: 'https://i.pravatar.cc/150?img=9',
      sellerRating: 5.0,
      sellerTrades: 456,
      coins: 25000,
      priceUsd: 0.98,
      minOrder: 2000,
      maxOrder: 25000,
      paymentMethods: ['Bank Transfer', 'Crypto'],
      isOnline: true,
      type: 'buy',
    ),
    const _P2PListing(
      id: 'l4',
      sellerName: 'Kai 🌟',
      sellerAvatar: 'https://i.pravatar.cc/150?img=12',
      sellerRating: 4.8,
      sellerTrades: 167,
      coins: 15000,
      priceUsd: 0.94,
      minOrder: 1500,
      maxOrder: 15000,
      paymentMethods: ['PayPal', 'Venmo'],
      isOnline: true,
      type: 'buy',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _amountCtrl.dispose();
    _priceCtrl.dispose();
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
          'P2P Trading',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded, color: AppColors.white),
            onPressed: () => Get.toNamed(AppRoutes.transactions),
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
          tabs: const [
            Tab(text: 'Buy SashCoins'),
            Tab(text: 'Sell SashCoins'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _ListingsTab(
            listings: _listings.where((l) => l.type == 'sell').toList(),
            type: 'buy',
          ),
          _ListingsTab(
            listings: _listings.where((l) => l.type == 'buy').toList(),
            type: 'sell',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateListing(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Post Ad',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  void _showCreateListing(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: _CreateListingSheet(
          tradeType: _tradeType,
          amountCtrl: _amountCtrl,
          priceCtrl: _priceCtrl,
          selectedPayment: _selectedPayment,
          paymentMethods: _paymentMethods,
          onTypeChange: (t) => setState(() => _tradeType = t),
          onPaymentChange: (p) => setState(() => _selectedPayment = p),
          onPost: () {
            Get.back();
            Get.snackbar(
              '✅ Ad Posted!',
              'Your P2P listing is now live',
              backgroundColor: AppColors.success.withValues(alpha: 0.9),
              colorText: Colors.white,
              duration: const Duration(seconds: 3),
            );
          },
        ),
      ),
    );
  }
}

// --- Listings Tab -------------------------------------------------------------
class _ListingsTab extends StatelessWidget {
  final List<_P2PListing> listings;
  final String type;
  const _ListingsTab({required this.listings, required this.type});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Market rate banner
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.trending_up_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Market Rate',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                  Text(
                    '10,000 SashCoins = \$1.00 USD',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '+2.3%',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Listings
        Expanded(
          child: listings.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.swap_horiz_rounded,
                        color: AppColors.grey,
                        size: 56,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No listings available',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: listings.length,
                  itemBuilder: (_, i) => _ListingCard(
                    listing: listings[i],
                    actionLabel: type == 'buy' ? 'Buy' : 'Sell',
                  ),
                ),
        ),
      ],
    );
  }
}

// --- Listing Card -------------------------------------------------------------
class _ListingCard extends StatelessWidget {
  final _P2PListing listing;
  final String actionLabel;
  const _ListingCard({required this.listing, required this.actionLabel});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: NetworkImage(listing.sellerAvatar),
                  ),
                  if (listing.isOnline)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.online,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.background, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.sellerName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: AppColors.coinGold,
                          size: 12,
                        ),
                        Text(
                          ' ${listing.sellerRating}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        const Text(
                          ' \u00B7 ',
                          style: TextStyle(color: AppColors.grey, fontSize: 11),
                        ),
                        Text(
                          '${listing.sellerTrades} trades',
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${listing.priceUsd.toStringAsFixed(3)}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const Text(
                    'per 1,000 SC',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Available',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          color: AppColors.coinGold,
                          size: 12,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          _fmt(listing.coins),
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Limit',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      '${_fmt(listing.minOrder)} - ${_fmt(listing.maxOrder)}',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _showTradeSheet(context),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    actionLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Payment methods
          Row(
            children: [
              const Text(
                'Payment: ',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
              ...listing.paymentMethods.map(
                (p) => Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    p,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 9,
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

  void _showTradeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _TradeSheet(listing: listing, actionLabel: actionLabel),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Trade Sheet --------------------------------------------------------------
class _TradeSheet extends StatefulWidget {
  final _P2PListing listing;
  final String actionLabel;
  const _TradeSheet({required this.listing, required this.actionLabel});
  @override
  State<_TradeSheet> createState() => _TradeSheetState();
}

class _TradeSheetState extends State<_TradeSheet> {
  final _amountCtrl = TextEditingController();
  double get _usdAmount {
    final coins = int.tryParse(_amountCtrl.text) ?? 0;
    return coins * widget.listing.priceUsd / 1000;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${widget.actionLabel} SashCoins',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'From ${widget.listing.sellerName} ? \$${widget.listing.priceUsd.toStringAsFixed(3)}/1K coins',
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            // Amount input
            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.white, fontSize: 16),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Enter coin amount...',
                hintStyle: const TextStyle(color: AppColors.grey),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
                prefixIcon: const Icon(
                  Icons.monetization_on_rounded,
                  color: AppColors.coinGold,
                ),
                suffixText: 'SC',
                suffixStyle: const TextStyle(color: AppColors.grey),
              ),
            ),
            const SizedBox(height: 10),
            // USD equivalent
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'You pay:',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '\$${_usdAmount.toStringAsFixed(2)} USD',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () async {
                HapticFeedback.mediumImpact();
                final amount = int.tryParse(_amountCtrl.text) ?? 0;
                if (amount <= 0) return;

                // We assume WalletController is imported
                final controller = Get.find<sashlive_wallet.WalletController>();
                final type =
                    widget.actionLabel.toLowerCase() == 'buy' ? 'buy' : 'sell';

                Get.back(); // close sheet

                final success = await controller.initiateP2PTrade(
                  listingId: widget.listing.id,
                  tradeType: type,
                  amount: amount,
                );

                if (success) {
                  Get.snackbar(
                    '🤝 Trade Initiated!',
                    'Your trade request has been sent to ${widget.listing.sellerName}',
                    backgroundColor: AppColors.success.withValues(alpha: 0.9),
                    colorText: Colors.white,
                    duration: const Duration(seconds: 3),
                  );
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    'Confirm ${widget.actionLabel}',
                    style: const TextStyle(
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
}

// --- Create Listing Sheet -----------------------------------------------------
class _CreateListingSheet extends StatelessWidget {
  final String tradeType;
  final TextEditingController amountCtrl;
  final TextEditingController priceCtrl;
  final String selectedPayment;
  final List<String> paymentMethods;
  final Function(String) onTypeChange;
  final Function(String) onPaymentChange;
  final VoidCallback onPost;

  const _CreateListingSheet({
    required this.tradeType,
    required this.amountCtrl,
    required this.priceCtrl,
    required this.selectedPayment,
    required this.paymentMethods,
    required this.onTypeChange,
    required this.onPaymentChange,
    required this.onPost,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Post P2P Ad',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 16),
          // Type selector
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => onTypeChange('buy'),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      gradient:
                          tradeType == 'buy' ? AppColors.primaryGradient : null,
                      color: tradeType == 'buy' ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: tradeType == 'buy'
                            ? Colors.transparent
                            : AppColors.border,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'I want to Buy',
                        style: TextStyle(
                          color: tradeType == 'buy'
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => onTypeChange('sell'),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      gradient: tradeType == 'sell'
                          ? AppColors.primaryGradient
                          : null,
                      color: tradeType == 'sell' ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: tradeType == 'sell'
                            ? Colors.transparent
                            : AppColors.border,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'I want to Sell',
                        style: TextStyle(
                          color: tradeType == 'sell'
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: amountCtrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: AppColors.white),
            decoration: InputDecoration(
              hintText: 'Coin amount...',
              hintStyle: const TextStyle(color: AppColors.grey),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              prefixIcon: const Icon(
                Icons.monetization_on_rounded,
                color: AppColors.coinGold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: priceCtrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: AppColors.white),
            decoration: InputDecoration(
              hintText: 'Price per 1,000 SC (USD)...',
              hintStyle: const TextStyle(color: AppColors.grey),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              prefixIcon: const Icon(
                Icons.attach_money_rounded,
                color: AppColors.success,
              ),
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: onPost,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Text(
                  'Post Ad',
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
    );
  }
}

class _P2PListing {
  final String id;
  final String sellerName;
  final String sellerAvatar;
  final double sellerRating;
  final int sellerTrades;
  final int coins;
  final double priceUsd;
  final int minOrder;
  final int maxOrder;
  final List<String> paymentMethods;
  final bool isOnline;
  final String type;
  const _P2PListing({
    required this.id,
    required this.sellerName,
    required this.sellerAvatar,
    required this.sellerRating,
    required this.sellerTrades,
    required this.coins,
    required this.priceUsd,
    required this.minOrder,
    required this.maxOrder,
    required this.paymentMethods,
    required this.isOnline,
    required this.type,
  });
}
