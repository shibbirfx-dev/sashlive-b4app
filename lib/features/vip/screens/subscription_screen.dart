import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Subscription Tiers Screen ------------------------------------------------
// Viewer subscription to specific hosts (like Twitch subs)
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});
  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final _hostName = (Get.arguments as Map?)?['hostName'] as String? ?? 'Luna Star';
  final _hostAvatar =
      (Get.arguments as Map?)?['hostAvatar'] as String? ?? 'https://i.pravatar.cc/150?img=5';
  int _selectedTier = 1;

  static const _tiers = [
    _SubTier(
      level: 1,
      name: 'Fan',
      price: 99,
      priceLabel: '99 Coins/mo',
      color: Color(0xFF9E9E9E),
      icon: '?',
      benefits: [
        'Subscriber badge on profile',
        'Access to subscriber-only chat',
        'Monthly exclusive sticker',
        'Priority in gift queue',
      ],
    ),
    _SubTier(
      level: 2,
      name: 'Super Fan',
      price: 299,
      priceLabel: '299 Coins/mo',
      color: Color(0xFF2575FC),
      icon: '⭐',
      benefits: [
        'All Fan benefits',
        'Blue subscriber badge',
        'Exclusive emotes (3)',
        'Name highlighted in chat',
        'Monthly shoutout from host',
      ],
    ),
    _SubTier(
      level: 3,
      name: 'VIP Fan',
      price: 999,
      priceLabel: '999 Coins/mo',
      color: Color(0xFFFFD700),
      icon: '👑',
      benefits: [
        'All Super Fan benefits',
        'Gold VIP badge',
        'Exclusive emotes (10)',
        'Animated name in chat',
        'Weekly 1-on-1 chat with host',
        'Early access to streams',
        'Exclusive VIP room access',
      ],
    ),
  ];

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
          'Subscribe',
          style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',),
        ),
      ),
      body: Column(
        children: [
          // Host info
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
            ),
            child: Row(children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(_hostAvatar),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _hostName,
                      style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Subscribe to unlock exclusive perks',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 12,),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('HOST',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,),),
              ),
            ],),
          ),
          // Tier selector
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              children: [
                const Text('Choose Your Tier',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,),),
                const SizedBox(height: 12),
                ..._tiers.map((tier) => _TierCard(
                      tier: tier,
                      isSelected: _selectedTier == tier.level,
                      onSelect: () =>
                          setState(() => _selectedTier = tier.level),
                    ),),
              ],
            ),
          ),
          // Subscribe button
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            decoration: const BoxDecoration(
              color: AppColors.navBar,
              border:
                  Border(top: BorderSide(color: AppColors.border, width: 0.5)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Selected:',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 13,),),
                    Text(
                      '${_tiers[_selectedTier - 1].name} · ${_tiers[_selectedTier - 1].priceLabel}',
                      style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => _confirmSubscribe(context),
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
                            offset: const Offset(0, 4),),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'Subscribe · ${_tiers[_selectedTier - 1].priceLabel}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmSubscribe(BuildContext context) {
    final tier = _tiers[_selectedTier - 1];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ConfirmSheet(
        tier: tier,
        hostName: _hostName,
        onConfirm: () {
          Get.back();
          Get.back();
          HapticFeedback.heavyImpact();
          Get.snackbar(
            '?? Subscribed!',
            'You\'re now a ${tier.name} subscriber of $_hostName!',
            backgroundColor: AppColors.primary.withValues(alpha: 0.9),
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
        },
      ),
    );
  }
}

// --- Tier Card ----------------------------------------------------------------
class _TierCard extends StatelessWidget {
  final _SubTier tier;
  final bool isSelected;
  final VoidCallback onSelect;
  const _TierCard({
    required this.tier,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:
              isSelected ? tier.color.withValues(alpha: 0.1) : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? tier.color.withValues(alpha: 0.6)
                : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: tier.color.withValues(alpha: 0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text(tier.icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tier.name,
                      style: TextStyle(
                        color: isSelected ? tier.color : AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    Text(
                      tier.priceLabel,
                      style: TextStyle(
                        color:
                            isSelected ? tier.color : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? tier.color : AppColors.border,
                    width: 2,
                  ),
                  color: isSelected ? tier.color : Colors.transparent,
                ),
                child: isSelected
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 14,)
                    : null,
              ),
            ],),
            const SizedBox(height: 12),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 10),
            ...tier.benefits.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(children: [
                    Icon(Icons.check_circle_rounded,
                        color: isSelected ? tier.color : AppColors.grey,
                        size: 14,),
                    const SizedBox(width: 8),
                    Text(b,
                        style: TextStyle(
                            color: isSelected
                                ? AppColors.white
                                : AppColors.textSecondary,
                            fontSize: 12,),),
                  ],),
                ),),
          ],
        ),
      ),
    );
  }
}

// --- Confirm Sheet ------------------------------------------------------------
class _ConfirmSheet extends StatelessWidget {
  final _SubTier tier;
  final String hostName;
  final VoidCallback onConfirm;
  const _ConfirmSheet({
    required this.tier,
    required this.hostName,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),),),
          const SizedBox(height: 20),
          Text(tier.icon, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            'Subscribe as ${tier.name}',
            style: const TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins',),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'ll be charged ${tier.priceLabel} to subscribe to $hostName. Cancel anytime.',
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 13, height: 1.5,),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.coinGold.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: AppColors.coinGold.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.monetization_on_rounded,
                    color: AppColors.coinGold, size: 20,),
                const SizedBox(width: 8),
                Text(
                  '${tier.price} Coins / month',
                  style: const TextStyle(
                      color: AppColors.coinGold,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins',),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onConfirm,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Text('Confirm Subscription',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,),),
              ),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => Get.back(),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),),
          ),
        ],
      ),
    );
  }
}

class _SubTier {
  final int level;
  final String name;
  final int price;
  final String priceLabel;
  final Color color;
  final String icon;
  final List<String> benefits;
  const _SubTier({
    required this.level,
    required this.name,
    required this.price,
    required this.priceLabel,
    required this.color,
    required this.icon,
    required this.benefits,
  });
}

