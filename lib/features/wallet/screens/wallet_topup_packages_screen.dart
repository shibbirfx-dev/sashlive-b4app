import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/wallet_controller.dart';

// --- Wallet Top-up Packages Screen -------------------------------------------
class WalletTopupPackagesScreen extends StatefulWidget {
  const WalletTopupPackagesScreen({super.key});
  @override
  State<WalletTopupPackagesScreen> createState() =>
      _WalletTopupPackagesScreenState();
}

class _WalletTopupPackagesScreenState extends State<WalletTopupPackagesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _selectedPackage = 2;
  String _selectedPayment = 'card';
  bool _isProcessing = false;

  static const _packages = [
    _Package(
        coins: 100,
        price: 0.99,
        bonus: 0,
        tag: null,
        popular: false,
        savings: null),
    _Package(
        coins: 500,
        price: 4.99,
        bonus: 50,
        tag: null,
        popular: false,
        savings: '10%'),
    _Package(
        coins: 1000,
        price: 9.99,
        bonus: 150,
        tag: 'BEST VALUE',
        popular: true,
        savings: '15%'),
    _Package(
        coins: 3000,
        price: 24.99,
        bonus: 600,
        tag: null,
        popular: false,
        savings: '20%'),
    _Package(
        coins: 5000,
        price: 49.99,
        bonus: 1000,
        tag: 'POPULAR',
        popular: false,
        savings: '20%'),
    _Package(
        coins: 10000,
        price: 99.99,
        bonus: 3000,
        tag: null,
        popular: false,
        savings: '30%'),
    _Package(
        coins: 50000,
        price: 449.99,
        bonus: 20000,
        tag: 'MEGA',
        popular: false,
        savings: '40%'),
  ];

  static const _paymentMethods = [
    _Payment('card', 'Credit / Debit Card', Icons.credit_card_rounded,
        AppColors.primary),
    _Payment('paypal', 'PayPal', Icons.account_balance_wallet_rounded,
        Color(0xFF003087)),
    _Payment('apple', 'Apple Pay', Icons.apple_rounded, Colors.white),
    _Payment(
        'google', 'Google Pay', Icons.g_mobiledata_rounded, Color(0xFF4285F4)),
    _Payment('crypto', 'Crypto (USDT)', Icons.currency_bitcoin_rounded,
        Color(0xFFF7931A)),
  ];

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

  Future<void> _purchase() async {
    HapticFeedback.mediumImpact();
    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isProcessing = false);
    final pkg = _packages[_selectedPackage];
    final total = pkg.coins + pkg.bonus;
    Get.snackbar(
      '\uD83C\uDF89 Purchase Successful!',
      'You received $total coins (${pkg.coins} + ${pkg.bonus} bonus)',
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final pkg = _packages[_selectedPackage];
    final wallet = Get.find<WalletController>();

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
          'Top-up SashCoins',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Obx(() => Row(
                  children: [
                    const Icon(Icons.monetization_on_rounded,
                        color: AppColors.coinGold, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${wallet.coins.value}',
                      style: const TextStyle(
                        color: AppColors.coinGold,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                )),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(text: '\uD83D\uDCE6 Packages'),
            Tab(text: '\uD83C\uDF1F Special Offers'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _PackagesTab(
            packages: _packages,
            selectedIndex: _selectedPackage,
            onSelect: (i) => setState(() => _selectedPackage = i),
            selectedPayment: _selectedPayment,
            onPaymentSelect: (p) => setState(() => _selectedPayment = p),
            paymentMethods: _paymentMethods,
          ),
          const _SpecialOffersTab(),
        ],
      ),
      bottomNavigationBar: _tabCtrl.index == 0
          ? _PurchaseBar(
              pkg: pkg, isProcessing: _isProcessing, onPurchase: _purchase)
          : null,
    );
  }
}

// --- Packages Tab -------------------------------------------------------------
class _PackagesTab extends StatelessWidget {
  final List<_Package> packages;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final String selectedPayment;
  final ValueChanged<String> onPaymentSelect;
  final List<_Payment> paymentMethods;

  const _PackagesTab({
    required this.packages,
    required this.selectedIndex,
    required this.onSelect,
    required this.selectedPayment,
    required this.onPaymentSelect,
    required this.paymentMethods,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        // First-time bonus banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              Text('\uD83C\uDF81', style: TextStyle(fontSize: 28)),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'First Top-up Bonus!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Get 2\u00D7 coins on your first purchase today',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Text(
                '2\u00D7\nBONUS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Select Package',
          style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.35,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: packages.length,
          itemBuilder: (_, i) => _PackageCard(
            pkg: packages[i],
            isSelected: i == selectedIndex,
            onTap: () => onSelect(i),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Payment Method',
          style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        ...paymentMethods.map(
          (pm) => _PaymentTile(
            payment: pm,
            isSelected: selectedPayment == pm.id,
            onTap: () => onPaymentSelect(pm.id),
          ),
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            Icon(Icons.lock_rounded, color: AppColors.success, size: 14),
            SizedBox(width: 6),
            Text(
              '256-bit SSL encrypted \u00B7 Secure checkout',
              style: TextStyle(color: AppColors.grey, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }
}

// --- Package Card -------------------------------------------------------------
class _PackageCard extends StatelessWidget {
  final _Package pkg;
  final bool isSelected;
  final VoidCallback onTap;

  const _PackageCard(
      {required this.pkg, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.15)
              : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            if (pkg.tag != null)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: pkg.popular
                        ? AppColors.primaryGradient
                        : const LinearGradient(
                            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                          ),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(13),
                      bottomLeft: Radius.circular(10),
                    ),
                  ),
                  child: Text(
                    pkg.tag!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.monetization_on_rounded,
                          color: AppColors.coinGold, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        _fmt(pkg.coins),
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                  if (pkg.bonus > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      '+${_fmt(pkg.bonus)} bonus',
                      style: const TextStyle(
                          color: AppColors.success,
                          fontSize: 10,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                  const Spacer(),
                  Row(
                    children: [
                      Text(
                        '\$${pkg.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700),
                      ),
                      if (pkg.savings != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Save ${pkg.savings}',
                            style: const TextStyle(
                                color: AppColors.success,
                                fontSize: 9,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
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

  String _fmt(int n) {
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(n % 1000 == 0 ? 0 : 1)}K';
    }
    return '$n';
  }
}

// --- Payment Tile -------------------------------------------------------------
class _PaymentTile extends StatelessWidget {
  final _Payment payment;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentTile(
      {required this.payment, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.08)
              : AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(payment.icon, color: payment.color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                payment.label,
                style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 18),
          ],
        ),
      ),
    );
  }
}

// --- Special Offers Tab -------------------------------------------------------
class _SpecialOffersTab extends StatelessWidget {
  const _SpecialOffersTab();

  static const _offers = [
    _Offer(
        '\uD83C\uDF89 Weekend Bonus',
        'Get 50% extra coins this weekend only!',
        '50% EXTRA',
        Color(0xFFFF4D8D),
        '23:45:12'),
    _Offer(
        '\uD83D\uDC8E VIP Exclusive',
        'VIP members get 2\u00D7 coins on all purchases',
        '2\u00D7 COINS',
        Color(0xFFFFD700),
        null),
    _Offer(
        '\uD83C\uDF82 Birthday Special',
        'Double coins on your birthday month',
        '2\u00D7 BONUS',
        Color(0xFF9C27B0),
        null),
    _Offer(
        '\uD83D\uDC65 Referral Reward',
        'Earn 200 coins for each friend you invite',
        '200 COINS',
        Color(0xFF4CAF50),
        null),
    _Offer(
        '\uD83D\uDCE6 Monthly Bundle',
        'Subscribe monthly for 30% off all top-ups',
        '30% OFF',
        Color(0xFF2196F3),
        null),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: _offers.map((o) => _OfferCard(offer: o)).toList(),
    );
  }
}

// --- Offer Card ---------------------------------------------------------------
class _OfferCard extends StatelessWidget {
  final _Offer offer;
  const _OfferCard({required this.offer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: offer.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: offer.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(offer.title.split(' ').first,
                  style: const TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.title.split(' ').skip(1).join(' '),
                  style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  offer.description,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11),
                ),
                if (offer.countdown != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.timer_rounded,
                          color: AppColors.warning, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        'Ends in ${offer.countdown}',
                        style: const TextStyle(
                            color: AppColors.warning,
                            fontSize: 10,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: offer.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: offer.color.withValues(alpha: 0.4)),
            ),
            child: Text(
              offer.badge,
              style: TextStyle(
                  color: offer.color,
                  fontSize: 10,
                  fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Purchase Bar -------------------------------------------------------------
class _PurchaseBar extends StatelessWidget {
  final _Package pkg;
  final bool isProcessing;
  final VoidCallback onPurchase;

  const _PurchaseBar(
      {required this.pkg,
      required this.isProcessing,
      required this.onPurchase});

  @override
  Widget build(BuildContext context) {
    final total = pkg.coins + pkg.bonus;
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('You receive',
                  style: TextStyle(color: AppColors.grey, fontSize: 11)),
              Row(
                children: [
                  const Icon(Icons.monetization_on_rounded,
                      color: AppColors.coinGold, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '$total SC',
                    style: const TextStyle(
                      color: AppColors.coinGold,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
              if (pkg.bonus > 0)
                Text(
                  '+${pkg.bonus} bonus included',
                  style:
                      const TextStyle(color: AppColors.success, fontSize: 10),
                ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: isProcessing ? null : onPurchase,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                gradient: isProcessing ? null : AppColors.primaryGradient,
                color: isProcessing ? AppColors.border : null,
                borderRadius: BorderRadius.circular(28),
                boxShadow: isProcessing
                    ? null
                    : [
                        BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4))
                      ],
              ),
              child: isProcessing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.white),
                    )
                  : Text(
                      'Pay \$${pkg.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        fontFamily: 'Poppins',
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Data Classes -------------------------------------------------------------
class _Package {
  final int coins, bonus;
  final double price;
  final String? tag, savings;
  final bool popular;
  const _Package({
    required this.coins,
    required this.price,
    required this.bonus,
    required this.tag,
    required this.popular,
    required this.savings,
  });
}

class _Payment {
  final String id, label;
  final IconData icon;
  final Color color;
  const _Payment(this.id, this.label, this.icon, this.color);
}

class _Offer {
  final String title, description, badge;
  final Color color;
  final String? countdown;
  const _Offer(
      this.title, this.description, this.badge, this.color, this.countdown);
}
