import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Paid Live Screen ---------------------------------------------------------
// Hosts can set a ticket price for their live stream
class PaidLiveScreen extends StatefulWidget {
  const PaidLiveScreen({super.key});
  @override
  State<PaidLiveScreen> createState() => _PaidLiveScreenState();
}

class _PaidLiveScreenState extends State<PaidLiveScreen> {
  int _ticketPrice = 50;
  bool _hasEarlyBird = false;
  int _earlyBirdPrice = 30;
  int _earlyBirdSlots = 20;
  bool _hasVipAccess = false;
  String _selectedCategory = 'Music';
  final _titleCtrl = TextEditingController(text: 'Exclusive Live Show ??');
  final _descCtrl = TextEditingController(
    text: 'Join my exclusive paid live stream for premium content!',
  );

  static const _categories = [
    'Music',
    'Dance',
    'Gaming',
    'Comedy',
    'Education',
    'Fitness',
    'Art',
  ];

  static const _priceOptions = [10, 20, 50, 100, 200, 500, 1000];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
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
          tooltip: 'Back',
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          '??? Paid Live Stream',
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
          // Info banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_rounded, color: AppColors.primary, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Set a ticket price for your live stream. Viewers must purchase a ticket to watch. You earn 70% of all ticket sales.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Title
          const _SectionLabel('Stream Title'),
          const SizedBox(height: 8),
          _StyledTextField(
            controller: _titleCtrl,
            hint: 'Enter stream title...',
          ),
          const SizedBox(height: 14),

          // Description
          const _SectionLabel('Description'),
          const SizedBox(height: 8),
          _StyledTextField(
            controller: _descCtrl,
            hint: 'Describe what viewers will get...',
            maxLines: 3,
          ),
          const SizedBox(height: 14),

          // Category
          const _SectionLabel('Category'),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories
                  .map(
                    (c) => GestureDetector(
                      onTap: () => setState(() => _selectedCategory = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          gradient: _selectedCategory == c
                              ? AppColors.primaryGradient
                              : null,
                          color:
                              _selectedCategory == c ? null : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _selectedCategory == c
                                ? Colors.transparent
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          c,
                          style: TextStyle(
                            color: _selectedCategory == c
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Ticket price
          const _SectionLabel('Ticket Price'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _priceOptions
                      .map(
                        (p) => GestureDetector(
                          onTap: () => setState(() {
                            _ticketPrice = p;
                            // Clamp early bird price so it stays below ticket price
                            if (_earlyBirdPrice >= p) {
                              _earlyBirdPrice = (p - 5).clamp(5, p - 5);
                            }
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: _ticketPrice == p
                                  ? AppColors.primaryGradient
                                  : null,
                              color:
                                  _ticketPrice == p ? null : AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _ticketPrice == p
                                    ? Colors.transparent
                                    : AppColors.border,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.monetization_on_rounded,
                                  color: AppColors.coinGold,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$p',
                                  style: TextStyle(
                                    color: _ticketPrice == p
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.coinGold.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.coinGold.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Your earnings per ticket:',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: AppColors.coinGold,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${(_ticketPrice * 0.7).toInt()} Coins (70%)',
                            style: const TextStyle(
                              color: AppColors.coinGold,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Early bird
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      color: AppColors.warning,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Early Bird Discount',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Offer a discount for early buyers',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _hasEarlyBird,
                      onChanged: (v) => setState(() => _hasEarlyBird = v),
                      activeThumbColor: AppColors.primary,
                    ),
                  ],
                ),
                if (_hasEarlyBird) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Early Bird Price',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.monetization_on_rounded,
                                  color: AppColors.coinGold,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$_earlyBirdPrice coins',
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Slider(
                              value: _earlyBirdPrice.toDouble().clamp(
                                    5.0,
                                    (_ticketPrice - 5)
                                        .toDouble()
                                        .clamp(6.0, double.infinity),
                                  ),
                              min: 5,
                              max: (_ticketPrice - 5)
                                  .toDouble()
                                  .clamp(6.0, double.infinity),
                              divisions: 10,
                              activeColor: AppColors.warning,
                              onChanged: (v) =>
                                  setState(() => _earlyBirdPrice = v.toInt()),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Available Slots',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$_earlyBirdSlots slots',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Slider(
                              value: _earlyBirdSlots.toDouble(),
                              min: 5,
                              max: 100,
                              divisions: 19,
                              activeColor: AppColors.warning,
                              onChanged: (v) =>
                                  setState(() => _earlyBirdSlots = v.toInt()),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // VIP access
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.coinGold,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Free for VIP Members',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'VIP subscribers can watch for free',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _hasVipAccess,
                  onChanged: (v) => setState(() => _hasVipAccess = v),
                  activeThumbColor: AppColors.coinGold,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Revenue estimate
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '?? Revenue Estimate',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _RevRow(
                      '100 viewers',
                      '${(_ticketPrice * 0.7 * 100).toInt()} coins',
                    ),
                    _RevRow(
                      '500 viewers',
                      '${(_ticketPrice * 0.7 * 500).toInt()} coins',
                    ),
                    _RevRow(
                      '1K viewers',
                      '${(_ticketPrice * 0.7 * 1000).toInt()} coins',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Go Live button
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              Get.back();
              Get.toNamed(AppRoutes.goLive);
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: AppColors.liveGradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  '??? Start Paid Live Stream',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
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
}

class _RevRow extends StatelessWidget {
  final String label;
  final String value;
  const _RevRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.white,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  const _StyledTextField({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.white),
      decoration: InputDecoration(
        hintText: hint,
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
      ),
    );
  }
}
