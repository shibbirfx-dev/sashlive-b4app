import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Coin Exchange Rate Screen ------------------------------------------------
class CoinExchangeScreen extends StatefulWidget {
  const CoinExchangeScreen({super.key});
  @override
  State<CoinExchangeScreen> createState() => _CoinExchangeScreenState();
}

class _CoinExchangeScreenState extends State<CoinExchangeScreen> {
  final _coinsCtrl = TextEditingController();
  final _usdCtrl = TextEditingController();
  bool _isCoinsToUsd = true;
  String _selectedCurrency = 'USD';

  static const _currencies = [
    _Currency('USD', 'US Dollar', '\$', 10000),
    _Currency('EUR', 'Euro', '\u20AC', 9200),
    _Currency('GBP', 'British Pound', '\u00A3', 7900),
    _Currency('JPY', 'Japanese Yen', '\u00A5', 1480000),
    _Currency('BRL', 'Brazilian Real', 'R\$', 52000),
    _Currency('INR', 'Indian Rupee', '\u20B9', 83000),
    _Currency('KRW', 'Korean Won', '\u20A9', 13500000),
    _Currency('PHP', 'Philippine Peso', '\u20B1', 56000),
    _Currency('IDR', 'Indonesian Rupiah', 'Rp', 160000000),
    _Currency('MYR', 'Malaysian Ringgit', 'RM', 47000),
  ];

  _Currency get _currentCurrency =>
      _currencies.firstWhere((c) => c.code == _selectedCurrency);

  void _onCoinsChanged(String v) {
    final coins = int.tryParse(v.replaceAll(',', '')) ?? 0;
    final amount = coins / _currentCurrency.coinsPerUnit;
    _usdCtrl.text = amount.toStringAsFixed(2);
  }

  void _onUsdChanged(String v) {
    final amount = double.tryParse(v.replaceAll(',', '')) ?? 0;
    final coins = (amount * _currentCurrency.coinsPerUnit).toInt();
    _coinsCtrl.text = coins.toString();
  }

  @override
  void dispose() {
    _coinsCtrl.dispose();
    _usdCtrl.dispose();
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
          'SashCoin Exchange',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Rate card
          Container(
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
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Current Rate',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Live',
                        style: TextStyle(
                          color: AppColors.success,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: AppColors.coinGold,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_fmt(_currentCurrency.coinsPerUnit)} Coins',
                      style: const TextStyle(
                        color: AppColors.coinGold,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      '=',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_currentCurrency.symbol}1.00 ${_currentCurrency.code}',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Currency selector
          const Text(
            'Select Currency',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _currencies.length,
              itemBuilder: (_, i) {
                final c = _currencies[i];
                final sel = _selectedCurrency == c.code;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedCurrency = c.code);
                    if (_coinsCtrl.text.isNotEmpty) {
                      _onCoinsChanged(_coinsCtrl.text);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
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
                      c.code,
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
          const SizedBox(height: 16),

          // Converter
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Text(
                  'Converter',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                // Coins input
                _ConvertField(
                  label: 'Coins',
                  prefix: '\uD83E\uDE99',
                  controller: _coinsCtrl,
                  onChanged: _onCoinsChanged,
                  color: AppColors.coinGold,
                ),
                const SizedBox(height: 8),
                // Swap button
                Center(
                  child: GestureDetector(
                    onTap: () => setState(() => _isCoinsToUsd = !_isCoinsToUsd),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.swap_vert_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Currency input
                _ConvertField(
                  label: '${_currentCurrency.name} (${_currentCurrency.code})',
                  prefix: _currentCurrency.symbol,
                  controller: _usdCtrl,
                  onChanged: _onUsdChanged,
                  color: AppColors.success,
                  isSymbol: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // All rates table
          const Text(
            'All Exchange Rates',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: _currencies.asMap().entries.map((e) {
                final i = e.key;
                final c = e.value;
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    border: i < _currencies.length - 1
                        ? const Border(
                            bottom:
                                BorderSide(color: AppColors.border, width: 0.5),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      Text(
                        c.symbol,
                        style: const TextStyle(
                          color: AppColors.coinGold,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.code,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              c.name,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${_fmt(c.coinsPerUnit)} coins = ${c.symbol}1',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Buy coins CTA
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.buyCoins),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Text(
                  '\uD83E\uDE99 Buy Coins Now',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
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
}

class _ConvertField extends StatelessWidget {
  final String label;
  final String prefix;
  final TextEditingController controller;
  final Function(String) onChanged;
  final Color color;
  final bool isSymbol;
  const _ConvertField({
    required this.label,
    required this.prefix,
    required this.controller,
    required this.onChanged,
    required this.color,
    this.isSymbol = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: TextStyle(
              color: color, fontSize: 18, fontWeight: FontWeight.w700),
          onChanged: onChanged,
          decoration: InputDecoration(
            prefixText: isSymbol ? prefix : null,
            prefixIcon: isSymbol
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 12, right: 8),
                    child: Text(prefix, style: const TextStyle(fontSize: 20)),
                  ),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            prefixStyle: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
            hintText: '0',
            hintStyle:
                TextStyle(color: color.withValues(alpha: 0.3), fontSize: 18),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: color.withValues(alpha: 0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: color.withValues(alpha: 0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: color),
            ),
          ),
        ),
      ],
    );
  }
}

class _Currency {
  final String code;
  final String name;
  final String symbol;
  final int coinsPerUnit;
  const _Currency(this.code, this.name, this.symbol, this.coinsPerUnit);
}
