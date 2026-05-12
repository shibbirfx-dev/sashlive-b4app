import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

// --- Lucky Bag Screen ---------------------------------------------------------
// Lucky Bag feature - send a bag with random rewards
class LuckyBagScreen extends StatefulWidget {
  const LuckyBagScreen({super.key});
  @override
  State<LuckyBagScreen> createState() => _LuckyBagScreenState();
}

class _LuckyBagScreenState extends State<LuckyBagScreen>
    with TickerProviderStateMixin {
  late AnimationController _shakeCtrl;
  late AnimationController _openCtrl;
  late Animation<double> _shakeAnim;
  late Animation<double> _scaleAnim;

  bool _isOpening = false;
  bool _isOpened = false;
  int _selectedAmount = 100;
  int _selectedSlots = 5;
  String? _wonPrize;

  static const _amounts = [50, 100, 200, 500, 1000, 2000];
  static const _slots = [3, 5, 10, 20];

  static const _prizes = [
    _Prize('🌹', 'Rose', 10, 0.30),
    _Prize('⭐', 'Star', 50, 0.25),
    _Prize('💎', 'Diamond', 100, 0.20),
    _Prize('👑', 'Crown', 200, 0.12),
    _Prize('🚀', 'Rocket', 500, 0.08),
    _Prize('🌌', 'Galaxy', 1000, 0.04),
    _Prize('🐉', 'Dragon', 5000, 0.01),
  ];

  // Mock received bags
  final _receivedBags = <_ReceivedBag>[
    _ReceivedBag(
      'Luna Star',
      'https://i.pravatar.cc/150?img=5',
      100,
      5,
      DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    _ReceivedBag(
      'Alex Gamer',
      'https://i.pravatar.cc/150?img=8',
      200,
      3,
      DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    _ReceivedBag(
      'Sofia',
      'https://i.pravatar.cc/150?img=9',
      500,
      10,
      DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _openCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _shakeAnim = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticIn),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _openCtrl, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    _openCtrl.dispose();
    super.dispose();
  }

  void _openBag(_ReceivedBag bag) async {
    if (_isOpening || _isOpened) return;
    setState(() => _isOpening = true);
    HapticFeedback.heavyImpact();

    // Shake animation
    _shakeCtrl.repeat(reverse: true);
    await Future.delayed(const Duration(milliseconds: 800));
    _shakeCtrl.stop();

    // Open animation
    _openCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 400));

    // Pick random prize
    final rand = math.Random().nextDouble();
    double cumulative = 0;
    String prize = _prizes.last.emoji;
    for (final p in _prizes) {
      cumulative += p.probability;
      if (rand <= cumulative) {
        prize = '${p.emoji} ${p.name} (${p.coins} coins)';
        break;
      }
    }

    setState(() {
      _isOpening = false;
      _isOpened = true;
      _wonPrize = prize;
    });
    HapticFeedback.mediumImpact();
  }

  void _sendBag() {
    // Import GamesController safely — it may not be registered if navigated
    // directly without GamesBinding (e.g. from profile screen).
    GamesController? ctrl;
    try {
      ctrl = Get.find<GamesController>();
    } catch (_) {}

    if (ctrl != null && ctrl.gameBalance.value < _selectedAmount) {
      Get.snackbar(
        'Insufficient Balance',
        'You need $_selectedAmount coins to send this bag.',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    HapticFeedback.mediumImpact();
    ctrl?.gameBalance.value -= _selectedAmount;

    Get.snackbar(
      '🎒 Lucky Bag Sent!',
      'Sent a $_selectedAmount coin bag with $_selectedSlots slots!',
      backgroundColor: AppColors.primary.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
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
          '🎒 Lucky Bag',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              tabs: [Tab(text: '🎁 Send Bag'), Tab(text: '📬 Received')],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _SendBagTab(
                    selectedAmount: _selectedAmount,
                    selectedSlots: _selectedSlots,
                    amounts: _amounts,
                    slots: _slots,
                    prizes: _prizes,
                    onAmountChange: (a) => setState(() => _selectedAmount = a),
                    onSlotsChange: (s) => setState(() => _selectedSlots = s),
                    onSend: _sendBag,
                  ),
                  _ReceivedBagsTab(
                    bags: _receivedBags,
                    isOpening: _isOpening,
                    isOpened: _isOpened,
                    wonPrize: _wonPrize,
                    shakeAnim: _shakeAnim,
                    scaleAnim: _scaleAnim,
                    onOpen: _openBag,
                    onReset: () => setState(() {
                      _isOpened = false;
                      _wonPrize = null;
                      _openCtrl.reset();
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SendBagTab extends StatelessWidget {
  final int selectedAmount, selectedSlots;
  final List<int> amounts, slots;
  final List<_Prize> prizes;
  final Function(int) onAmountChange, onSlotsChange;
  final VoidCallback onSend;

  const _SendBagTab({
    required this.selectedAmount,
    required this.selectedSlots,
    required this.amounts,
    required this.slots,
    required this.prizes,
    required this.onAmountChange,
    required this.onSlotsChange,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Bag preview
        Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 20,
                  spreadRadius: 4,
                ),
              ],
            ),
            child:
                const Center(child: Text('🎒', style: TextStyle(fontSize: 56))),
          ),
        ),
        const SizedBox(height: 20),
        // Amount selector
        const Text(
          'Total Coins',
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
          children: amounts.map((a) {
            final sel = selectedAmount == a;
            return GestureDetector(
              onTap: () => onAmountChange(a),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: sel ? AppColors.primaryGradient : null,
                  color: sel ? null : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: sel ? Colors.transparent : AppColors.border,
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
                      '$a',
                      style: TextStyle(
                        color: sel ? Colors.white : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        // Slots selector
        const Text(
          'Number of Slots',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: slots.map((s) {
            final sel = selectedSlots == s;
            return Expanded(
              child: GestureDetector(
                onTap: () => onSlotsChange(s),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: sel ? AppColors.primaryGradient : null,
                    color: sel ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: sel ? Colors.transparent : AppColors.border,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$s slots',
                      style: TextStyle(
                        color: sel ? Colors.white : AppColors.grey,
                        fontSize: 12,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        // Per slot
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.coinGold.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: AppColors.coinGold.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Average per slot:',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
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
                    '${(selectedAmount / selectedSlots).toStringAsFixed(0)} coins',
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
        const SizedBox(height: 14),
        // Prize table
        const Text(
          'Possible Prizes',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: prizes
                .map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Text(p.emoji, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            p.name,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Text(
                          '${p.coins} coins',
                          style: const TextStyle(
                            color: AppColors.coinGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(p.probability * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: onSend,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🎒', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Text(
                    'Send $selectedAmount Coin Bag',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceivedBagsTab extends StatelessWidget {
  final List<_ReceivedBag> bags;
  final bool isOpening, isOpened;
  final String? wonPrize;
  final Animation<double> shakeAnim, scaleAnim;
  final Function(_ReceivedBag) onOpen;
  final VoidCallback onReset;

  const _ReceivedBagsTab({
    required this.bags,
    required this.isOpening,
    required this.isOpened,
    required this.wonPrize,
    required this.shakeAnim,
    required this.scaleAnim,
    required this.onOpen,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    if (bags.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🎒', style: TextStyle(fontSize: 56)),
            SizedBox(height: 12),
            Text(
              'No lucky bags received yet',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: bags.length,
      itemBuilder: (_, i) {
        final bag = bags[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withValues(alpha: 0.1),
                AppColors.secondary.withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundImage: NetworkImage(bag.senderAvatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bag.senderName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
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
                          '${bag.totalCoins} coins � ${bag.slots} slots',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _timeAgo(bag.sentAt),
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 10),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => onOpen(bag),
                child: AnimatedBuilder(
                  animation: shakeAnim,
                  builder: (_, child) => Transform.rotate(
                    angle: isOpening ? shakeAnim.value : 0,
                    child: child,
                  ),
                  child: AnimatedBuilder(
                    animation: scaleAnim,
                    builder: (_, child) => Transform.scale(
                      scale: isOpened ? scaleAnim.value : 1.0,
                      child: child,
                    ),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          isOpened ? '🎉' : '🎒',
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _Prize {
  final String emoji, name;
  final int coins;
  final double probability;
  const _Prize(this.emoji, this.name, this.coins, this.probability);
}

class _ReceivedBag {
  final String senderName, senderAvatar;
  final int totalCoins, slots;
  final DateTime sentAt;
  const _ReceivedBag(
    this.senderName,
    this.senderAvatar,
    this.totalCoins,
    this.slots,
    this.sentAt,
  );
}
