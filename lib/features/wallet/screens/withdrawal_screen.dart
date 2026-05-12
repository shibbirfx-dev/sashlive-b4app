import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/services/commission_service.dart';
import 'package:sashlive/core/services/withdrawal_gateway_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/wallet_controller.dart';

// --- Payment method data (User Specified Gateways) -----------------------
const _payMethods = [
  // USDT (TRC20) - Most popular and fastest (15 minutes)
  {
    'id': 'usdt_trc20',
    'name': 'USDT (TRC20)',
    'emoji': '⚡',
    'color': 0xFF00CF9B,
    'hint': 'TRON wallet address (T...)',
    'country': 'INT',
    'processingTime': '~15 minutes',
    'fee': '0% (No fee)',
    'description': 'Fastest - TRON blockchain',
  },
  // EPay - Bangladesh users (exchange to bKash/Nagad)
  {
    'id': 'epay',
    'name': 'ePay',
    'emoji': '💰',
    'color': 0xFF0070BA,
    'hint': 'ePay account number',
    'country': 'BD',
    'processingTime': 'Fast (hours)',
    'fee': '2%',
    'description': 'Exchange to bKash/Nagad locally',
  },
  // Bank Transfer - 3-7 days, higher charges
  {
    'id': 'bank',
    'name': 'Bank Transfer',
    'emoji': '🏦',
    'color': 0xFF2E7D32,
    'hint': 'Bank account number',
    'country': 'INT',
    'processingTime': '3-7 days',
    'fee': '3% (Higher charges)',
    'description': 'Higher charges may apply',
  },
  // PayPal - Region dependent
  {
    'id': 'paypal',
    'name': 'PayPal',
    'emoji': '🅿️',
    'color': 0xFF003087,
    'hint': 'PayPal email address',
    'country': 'INT',
    'processingTime': 'Region dependent',
    'fee': '4%',
    'description': 'Region dependent availability',
  },
  // Payoneer - Region dependent
  {
    'id': 'payoneer',
    'name': 'Payoneer',
    'emoji': '💳',
    'color': 0xFFFF4800,
    'hint': 'Payoneer account email',
    'country': 'INT',
    'processingTime': 'Region dependent',
    'fee': '3%',
    'description': 'Region dependent availability',
  },
  // Binance (BEP20) - Region dependent
  {
    'id': 'binance_bep20',
    'name': 'Binance (BEP20)',
    'emoji': '🟡',
    'color': 0xFFF3BA2C,
    'hint': 'Binance wallet address (0x... or bnb...)',
    'country': 'INT',
    'processingTime': 'Region dependent',
    'fee': '1%',
    'description': 'BEP20 network - Region dependent',
  },
];

class WithdrawalScreen extends StatefulWidget {
  const WithdrawalScreen({super.key});
  @override
  State<WithdrawalScreen> createState() => _WithdrawalScreenState();
}

class _WithdrawalScreenState extends State<WithdrawalScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedMethod = 'bkash';
  final _amountCtrl = TextEditingController();
  final _accountCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _faceVerified = false;
  bool _submitting = false;

  // Conversion: 10,000 diamonds = $1
  double get _usdAmount => (double.tryParse(_amountCtrl.text) ?? 0);
  int get _diamondsNeeded => (_usdAmount * 10000).round();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _amountCtrl.dispose();
    _accountCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<WalletController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Withdraw Earnings'),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          tabs: const [Tab(text: 'Withdraw'), Tab(text: 'History')],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildWithdrawTab(ctrl),
          _buildHistoryTab(ctrl),
        ],
      ),
    );
  }

  Widget _buildWithdrawTab(WalletController ctrl) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Balance card
          _BalanceCard(ctrl: ctrl),
          const SizedBox(height: 20),

          // Face auth warning
          if (!_faceVerified)
            _FaceAuthBanner(
                onVerify: () => setState(() => _faceVerified = true),),

          // Payment method selector
          const _SectionTitle('Payment Method'),
          const SizedBox(height: 10),
          _MethodGrid(
            selected: _selectedMethod,
            onSelect: (id) {
              setState(() {
                _selectedMethod = id;
                _accountCtrl.clear();
              });
            },
          ),
          const SizedBox(height: 20),

          // Account details
          const _SectionTitle('Account Details'),
          const SizedBox(height: 10),
          _buildAccountFields(),
          const SizedBox(height: 20),

          // Amount
          const _SectionTitle('Amount (USD)'),
          const SizedBox(height: 10),
          _buildAmountField(ctrl),
          const SizedBox(height: 8),
          _buildQuickAmounts(),
          const SizedBox(height: 20),

          // Summary
          _buildSummary(ctrl),
          const SizedBox(height: 20),

          // Rules
          _WithdrawalRules(),
          const SizedBox(height: 20),

          // Submit
          Obx(() {
            final diamonds = ctrl.diamonds.value;
            final canWithdraw = diamonds >= 100000 && _faceVerified;
            return GradientButton(
              text: _submitting ? 'Processing...' : 'Request Withdrawal',
              onPressed:
                  canWithdraw && !_submitting ? () => _submit(ctrl) : null,
              gradient: canWithdraw
                  ? AppColors.primaryGradient
                  : const LinearGradient(
                      colors: [AppColors.grey, AppColors.grey],),
            );
          }),
          const SizedBox(height: 8),
          const Center(
            child: Text('Processing time: 17 business days',
                style: TextStyle(color: AppColors.grey, fontSize: 11),),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountFields() {
    final method = _payMethods.firstWhere((m) => m['id'] == _selectedMethod);
    return Column(
      children: [
        // Account holder name
        TextField(
          controller: _nameCtrl,
          style: const TextStyle(color: AppColors.white),
          decoration: _inputDeco('Account Holder Name', Icons.person_rounded),
        ),
        const SizedBox(height: 10),
        // Account number / address
        TextField(
          controller: _accountCtrl,
          style: const TextStyle(color: AppColors.white),
          decoration: _inputDeco(
              method['hint'] as String, Icons.account_balance_wallet_rounded,),
        ),
        // Extra fields for bank
        if (_selectedMethod == 'bank') ...[
          const SizedBox(height: 10),
          TextField(
            style: const TextStyle(color: AppColors.white),
            decoration: _inputDeco('Bank Name', Icons.account_balance_rounded),
          ),
          const SizedBox(height: 10),
          TextField(
            style: const TextStyle(color: AppColors.white),
            decoration: _inputDeco('Routing / SWIFT Code', Icons.code_rounded),
          ),
        ],
        // Crypto network selector
        if (_selectedMethod == 'crypto') ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: 'USDT',
                dropdownColor: AppColors.surface,
                style: const TextStyle(color: AppColors.white, fontSize: 14),
                items: const [
                  DropdownMenuItem(value: 'USDT', child: Text('USDT (TRC20)')),
                  DropdownMenuItem(value: 'BTC', child: Text('Bitcoin (BTC)')),
                  DropdownMenuItem(value: 'ETH', child: Text('Ethereum (ETH)')),
                ],
                onChanged: (_) {},
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAmountField(WalletController ctrl) {
    return TextField(
      controller: _amountCtrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(
          color: AppColors.white, fontSize: 20, fontWeight: FontWeight.w700,),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
      ],
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: '10.00',
        hintStyle: const TextStyle(color: AppColors.hintText, fontSize: 20),
        filled: true,
        fillColor: AppColors.inputFill,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,),
        prefixText: '\$ ',
        prefixStyle: const TextStyle(
            color: AppColors.white, fontSize: 20, fontWeight: FontWeight.w700,),
        suffixText: 'USD',
        suffixStyle: const TextStyle(color: AppColors.grey, fontSize: 13),
      ),
    );
  }

  Widget _buildQuickAmounts() {
    return Row(
      children: [10, 25, 50, 100]
          .map((amt) => Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _amountCtrl.text = '$amt');
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text('\$$amt',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,),),
                  ),
                ),
              ),)
          .toList(),
    );
  }

  Widget _buildSummary(WalletController ctrl) {
    final usd = _usdAmount;
    final diamonds = _diamondsNeeded;
    final method = _payMethods.firstWhere((m) => m['id'] == _selectedMethod);
    final feePercent = _getFeePercent(_selectedMethod);
    final fee = usd * feePercent;
    final net = usd - fee;
    final processingTime = (method['processingTime'] ?? 'Varies') as String;
    final feeLabel = (method['fee'] ?? '${feePercent * 100}%') as String;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _SummaryRow('Withdrawal Amount', '\$${usd.toStringAsFixed(2)}',
              AppColors.white,),
          _SummaryRow(
              'Diamonds Required', '$diamonds 💎', AppColors.diamondBlue,),
          _SummaryRow('Processing Fee ($feeLabel)',
              '-\$${fee.toStringAsFixed(2)}', AppColors.warning,),
          _SummaryRow('Processing Time', processingTime, AppColors.info),
          const Divider(color: AppColors.border, height: 16),
          _SummaryRow(
              'You Receive', '\$${net.toStringAsFixed(2)}', AppColors.success,
              bold: true,),
        ],
      ),
    );
  }

  double _getFeePercent(String methodId) {
    switch (methodId) {
      case 'usdt_trc20':
        return 0.0; // No fee for USDT TRC20
      case 'epay':
        return 0.02; // 2% for EPay
      case 'bank':
        return 0.03; // 3% for bank transfer
      case 'paypal':
        return 0.04; // 4% for PayPal
      case 'payoneer':
        return 0.03; // 3% for Payoneer
      case 'binance_bep20':
        return 0.01; // 1% for Binance BEP20
      default:
        return 0.05; // Default 5%
    }
  }

  Widget _buildHistoryTab(WalletController ctrl) {
    final history = [
      {
        'amount': 25.0,
        'method': 'bKash',
        'status': 'completed',
        'date': '2 days ago',
        'ref': 'WD-001234',
      },
      {
        'amount': 10.0,
        'method': 'PayPal',
        'status': 'pending',
        'date': '5 days ago',
        'ref': 'WD-001198',
      },
      {
        'amount': 50.0,
        'method': 'Bank',
        'status': 'completed',
        'date': '2 weeks ago',
        'ref': 'WD-000987',
      },
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.pkGradient,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const _HistoryStat('Total Withdrawn', '\$85.00'),
              Container(width: 1, height: 36, color: Colors.white24),
              const _HistoryStat('Pending', '\$10.00'),
              Container(width: 1, height: 36, color: Colors.white24),
              const _HistoryStat('Requests', '3'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...history.map((h) => _HistoryCard(item: h)),
      ],
    );
  }

  final _gatewayService = WithdrawalGatewayService();

  Future<void> _submit(WalletController ctrl) async {
    if (_amountCtrl.text.isEmpty ||
        _accountCtrl.text.isEmpty ||
        _nameCtrl.text.isEmpty) {
      Get.snackbar('Missing Info', 'Please fill all required fields',
          backgroundColor: AppColors.error, colorText: AppColors.white,);
      return;
    }
    final usd = double.tryParse(_amountCtrl.text) ?? 0;
    if (usd < 10) {
      Get.snackbar('Minimum \$10', 'Minimum withdrawal is \$10',
          backgroundColor: AppColors.error, colorText: AppColors.white,);
      return;
    }
    setState(() => _submitting = true);

    try {
      // Map selected method to WithdrawalGateway enum
      WithdrawalGateway gateway;
      switch (_selectedMethod) {
        case 'usdt_trc20':
          gateway = WithdrawalGateway.usdtTrc20;
          break;
        case 'epay':
          gateway = WithdrawalGateway.ePay;
          break;
        case 'bank':
          gateway = WithdrawalGateway.bankTransfer;
          break;
        case 'paypal':
          gateway = WithdrawalGateway.payPal;
          break;
        case 'payoneer':
          gateway = WithdrawalGateway.payoneer;
          break;
        case 'binance_bep20':
          gateway = WithdrawalGateway.binanceBep20;
          break;
        default:
          gateway = WithdrawalGateway.bankTransfer;
      }

      // Calculate fees
      final feeCalc = CommissionService()
          .calculateWithdrawalFee(gateway: gateway, amount: usd);
      final netAmount = feeCalc['netAmount'] as double;

      // Process withdrawal based on gateway
      Map<String, dynamic> result;
      switch (gateway) {
        case WithdrawalGateway.usdtTrc20:
          result = await _gatewayService.withdrawUsdtTrc20(
            tronWalletAddress: _accountCtrl.text.trim(),
            amountUsdt: usd,
            userId: Get.find<AuthController>().currentUser.value?.uid ?? '',
          );
          break;
        case WithdrawalGateway.ePay:
          result = await _gatewayService.withdrawEPay(
            ePayAccount: _accountCtrl.text.trim(),
            amountUsd: usd,
            userId: Get.find<AuthController>().currentUser.value?.uid ?? '',
          );
          break;
        case WithdrawalGateway.bankTransfer:
          result = await _gatewayService.withdrawBankTransfer(
            bankAccount: _accountCtrl.text.trim(),
            bankCode: '',
            amount: usd,
            currency: 'USD',
          );
          break;
        case WithdrawalGateway.payPal:
          result = await _gatewayService.withdrawPayPal(
            payPalEmail: _accountCtrl.text.trim(),
            amount: usd,
            currency: 'USD',
          );
          break;
        case WithdrawalGateway.payoneer:
          result = await _gatewayService.withdrawPayoneer(
            payoneerAccount: _accountCtrl.text.trim(),
            amount: usd,
            currency: 'USD',
          );
          break;
        case WithdrawalGateway.binanceBep20:
          result = await _gatewayService.withdrawBinanceBep20(
            binanceWalletAddress: _accountCtrl.text.trim(),
            amountUsdt: usd,
            network: 'BEP20',
          );
          break;
      }

      if (!mounted) return;

      if (result['success'] == true) {
        Get.snackbar(
          'Success',
          'Withdrawal of \$${netAmount.toStringAsFixed(2)} requested successfully!',
          backgroundColor: AppColors.success,
          colorText: AppColors.white,
        );
        ctrl.requestWithdrawal(usd, _selectedMethod, _accountCtrl.text.trim());
      } else {
        Get.snackbar('Error', result['error'] as String? ?? 'Withdrawal failed',
            backgroundColor: AppColors.error, colorText: AppColors.white,);
      }
    } catch (e) {
      if (!mounted) return;
      Get.snackbar('Error', 'Withdrawal failed: $e',
          backgroundColor: AppColors.error, colorText: AppColors.white,);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
    Get.back();
  }

  InputDecoration _inputDeco(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.hintText),
        filled: true,
        fillColor: AppColors.inputFill,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,),
        prefixIcon: Icon(icon, color: AppColors.grey, size: 20),
      );
}

// --- Sub-widgets --------------------------------------------------------------
class _BalanceCard extends StatelessWidget {
  final WalletController ctrl;
  const _BalanceCard({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF00BFFF), Color(0xFF0050AA)],),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.diamond_rounded, color: Colors.white, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Available Diamonds',
                    style: TextStyle(color: Colors.white70, fontSize: 12),),
                Obx(() => Text('${ctrl.diamonds.value}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,),),),
                Obx(() => Text(
                    ' \$${(ctrl.diamonds.value / 10000).toStringAsFixed(2)} USD',
                    style:
                        const TextStyle(color: Colors.white60, fontSize: 12),),),
              ],
            ),
          ),
          Obx(() {
            final canWithdraw = ctrl.diamonds.value >= 100000;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: canWithdraw ? AppColors.success : AppColors.error,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(canWithdraw ? 'Eligible' : '💎 Locked',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,),),
            );
          }),
        ],
      ),
    );
  }
}

class _FaceAuthBanner extends StatelessWidget {
  final VoidCallback onVerify;
  const _FaceAuthBanner({required this.onVerify});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onVerify,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            const Icon(Icons.face_rounded, color: AppColors.warning, size: 28),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Face Authentication Required',
                      style: TextStyle(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,),),
                  Text('Complete face verification to enable withdrawals',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 11,),),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.warning,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Verify',
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,),),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodGrid extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  const _MethodGrid({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _payMethods.length,
      itemBuilder: (_, i) {
        final m = _payMethods[i];
        final isSelected = selected == m['id'];
        final color = Color(m['color'] as int);
        final processingTime = (m['processingTime'] ?? '') as String;
        final fee = (m['fee'] ?? '') as String;
        return GestureDetector(
          onTap: () => onSelect(m['id'] as String),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withValues(alpha: 0.18)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: isSelected ? color : AppColors.border,
                  width: isSelected ? 2 : 1,),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(m['emoji'] as String,
                    style: const TextStyle(fontSize: 18),),
                const SizedBox(height: 2),
                Text(m['name'] as String,
                    style: TextStyle(
                        color: isSelected ? color : AppColors.textSecondary,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,),
                const SizedBox(height: 2),
                Text(processingTime,
                    style: TextStyle(
                        color: isSelected
                            ? color.withValues(alpha: 0.8)
                            : AppColors.grey,
                        fontSize: 8,
                        fontWeight: FontWeight.w500,),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,),
                Text(fee,
                    style: TextStyle(
                        color: isSelected ? AppColors.success : AppColors.grey,
                        fontSize: 8,
                        fontWeight: FontWeight.w600,),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WithdrawalRules extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.info_rounded, color: AppColors.info, size: 16),
            SizedBox(width: 6),
            Text('Withdrawal Rules & Gateways',
                style: TextStyle(
                    color: AppColors.info,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,),),
          ],),
          const SizedBox(height: 8),
          ...[
            'Minimum: \$10 per request',
            'Maximum: \$500 per transaction',
            'Daily limit: \$500 | Monthly cap: \$15,000',
            'Face authentication required',
            'USDT (TRC20): Fastest - ~15 minutes, 0% fee',
            'EPay: Bangladesh users, exchange to bKash/Nagad, 2% fee',
            'Bank Transfer: 3-7 days, higher charges (3% fee)',
            'PayPal/Payoneer/Binance: Region dependent',
          ].map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(children: [
                  const Icon(Icons.circle, color: AppColors.info, size: 5),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(r,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11,),),
                  ),
                ],),
              ),),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,),);
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  final Color color;
  final bool bold;
  const _SummaryRow(this.label, this.value, this.color, {this.bold = false});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12,),),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: bold ? 15 : 13,
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w600,),),
          ],
        ),
      );
}

class _HistoryStat extends StatelessWidget {
  final String label, value;
  const _HistoryStat(this.label, this.value);
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,),),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 10),),
      ],);
}

class _HistoryCard extends StatelessWidget {
  final Map<String, dynamic> item;
  const _HistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final status = item['status'] as String;
    final statusColor = status == 'completed'
        ? AppColors.success
        : status == 'pending'
            ? AppColors.warning
            : AppColors.error;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,),
            child: Icon(
              status == 'completed'
                  ? Icons.check_circle_rounded
                  : Icons.hourglass_top_rounded,
              color: statusColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${item['method']}  ${item['ref']}',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,),),
                Text(item['date'] as String,
                    style:
                        const TextStyle(color: AppColors.grey, fontSize: 11),),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('\$${(item['amount'] as double).toStringAsFixed(2)}',
                  style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,),),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(status,
                    style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,),),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

