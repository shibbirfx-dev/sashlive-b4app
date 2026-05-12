import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- VIP Comparison Screen ----------------------------------------------------
class VipComparisonScreen extends StatefulWidget {
  const VipComparisonScreen({super.key});
  @override
  State<VipComparisonScreen> createState() => _VipComparisonScreenState();
}

class _VipComparisonScreenState extends State<VipComparisonScreen> {
  int _selectedTier = 3; // Gold selected by default

  static const _tiers = [
    _VipTier(
        level: 1,
        name: 'Bronze',
        emoji: '🥉',
        color: Color(0xFFCD7F32),
        price: 99,
        priceLabel: '99 coins/mo',
        features: {
          'Profile Badge': true,
          'Entry Animation': false,
          'Custom Frame': false,
          'Priority in Rooms': false,
          'Exclusive Events': false,
          'VIP Chat Bubble': false,
          'Name Color': false,
          'Gift Multiplier': '1.0x',
          'Daily Bonus': '50 coins',
          'Support': 'Standard',
        },),
    _VipTier(
        level: 2,
        name: 'Silver',
        emoji: '🥈',
        color: Color(0xFFC0C0C0),
        price: 299,
        priceLabel: '299 coins/mo',
        features: {
          'Profile Badge': true,
          'Entry Animation': true,
          'Custom Frame': false,
          'Priority in Rooms': false,
          'Exclusive Events': false,
          'VIP Chat Bubble': false,
          'Name Color': true,
          'Gift Multiplier': '1.2x',
          'Daily Bonus': '100 coins',
          'Support': 'Standard',
        },),
    _VipTier(
        level: 3,
        name: 'Gold',
        emoji: '🥇',
        color: Color(0xFFFFD700),
        price: 799,
        priceLabel: '799 coins/mo',
        features: {
          'Profile Badge': true,
          'Entry Animation': true,
          'Custom Frame': true,
          'Priority in Rooms': true,
          'Exclusive Events': false,
          'VIP Chat Bubble': true,
          'Name Color': true,
          'Gift Multiplier': '1.5x',
          'Daily Bonus': '300 coins',
          'Support': 'Priority',
        },),
    _VipTier(
        level: 4,
        name: 'Platinum',
        emoji: '💠',
        color: Color(0xFFE5E4E2),
        price: 1999,
        priceLabel: '1,999 coins/mo',
        features: {
          'Profile Badge': true,
          'Entry Animation': true,
          'Custom Frame': true,
          'Priority in Rooms': true,
          'Exclusive Events': true,
          'VIP Chat Bubble': true,
          'Name Color': true,
          'Gift Multiplier': '2.0x',
          'Daily Bonus': '800 coins',
          'Support': 'Priority',
        },),
    _VipTier(
        level: 5,
        name: 'Diamond',
        emoji: '💎',
        color: Color(0xFF00BFFF),
        price: 4999,
        priceLabel: '4,999 coins/mo',
        features: {
          'Profile Badge': true,
          'Entry Animation': true,
          'Custom Frame': true,
          'Priority in Rooms': true,
          'Exclusive Events': true,
          'VIP Chat Bubble': true,
          'Name Color': true,
          'Gift Multiplier': '3.0x',
          'Daily Bonus': '2,000 coins',
          'Support': 'Dedicated',
        },),
    _VipTier(
        level: 6,
        name: 'SVIP',
        emoji: '👑',
        color: Color(0xFFFF4D8D),
        price: 9999,
        priceLabel: '9,999 coins/mo',
        features: {
          'Profile Badge': true,
          'Entry Animation': true,
          'Custom Frame': true,
          'Priority in Rooms': true,
          'Exclusive Events': true,
          'VIP Chat Bubble': true,
          'Name Color': true,
          'Gift Multiplier': '5.0x',
          'Daily Bonus': '5,000 coins',
          'Support': 'VIP Hotline',
        },),
  ];

  static const _featureKeys = [
    'Profile Badge',
    'Entry Animation',
    'Custom Frame',
    'Priority in Rooms',
    'Exclusive Events',
    'VIP Chat Bubble',
    'Name Color',
    'Gift Multiplier',
    'Daily Bonus',
    'Support',
  ];

  @override
  Widget build(BuildContext context) {
    final selected = _tiers[_selectedTier - 1];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.background,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.white,),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _VipHeader(selected: selected),
            ),
          ),
          // Tier selector
          SliverToBoxAdapter(
            child: SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                itemCount: _tiers.length,
                itemBuilder: (_, i) {
                  final t = _tiers[i];
                  final sel = _selectedTier == t.level;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedTier = t.level),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8,),
                      decoration: BoxDecoration(
                        color: sel
                            ? t.color.withValues(alpha: 0.15)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: sel
                                ? t.color.withValues(alpha: 0.6)
                                : AppColors.border,
                            width: sel ? 2 : 1,),
                      ),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(t.emoji, style: const TextStyle(fontSize: 20)),
                            const SizedBox(height: 2),
                            Text(t.name,
                                style: TextStyle(
                                    color: sel ? t.color : AppColors.grey,
                                    fontSize: 11,
                                    fontWeight: sel
                                        ? FontWeight.w700
                                        : FontWeight.w400,),),
                          ],),
                    ),
                  );
                },
              ),
            ),
          ),
          // Features comparison
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text('Features',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,),),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) {
                final key = _featureKeys[i];
                final value = selected.features[key];
                return Container(
                  margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(children: [
                    Expanded(
                        child: Text(key,
                            style: const TextStyle(
                                color: AppColors.white, fontSize: 13,),),),
                    _FeatureValue(value: value as Object, color: selected.color),
                  ],),
                );
              },
              childCount: _featureKeys.length,
            ),
          ),
          // Subscribe button
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  Get.toNamed(AppRoutes.subscription,
                      arguments: {'tier': selected.level},);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      selected.color,
                      selected.color.withValues(alpha: 0.6),
                    ], begin: Alignment.topLeft, end: Alignment.bottomRight,),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: selected.color.withValues(alpha: 0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 4),),
                    ],
                  ),
                  child: Center(
                    child: Text(
                        'Subscribe ${selected.name} · ${selected.priceLabel}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,),),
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

class _VipHeader extends StatelessWidget {
  final _VipTier selected;
  const _VipHeader({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [selected.color.withValues(alpha: 0.3), AppColors.background],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 56, 20, 16,),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(selected.emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 8),
          Text('${selected.name} VIP',
              style: TextStyle(
                  color: selected.color,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins',),),
          const SizedBox(height: 4),
          Text(selected.priceLabel,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14,),),
        ],
      ),
    );
  }
}

class _FeatureValue extends StatelessWidget {
  final Object value;
  final Color color;
  const _FeatureValue({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    if (value is bool) {
      final bValue = value as bool;
      return Icon(bValue ? Icons.check_circle_rounded : Icons.cancel_rounded,
          color: bValue ? color : AppColors.border, size: 20,);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),),
      child: Text(value.toString(),
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w700,),),
    );
  }
}

class _VipTier {
  final int level;
  final String name, emoji, priceLabel;
  final Color color;
  final int price;
  final Map<String, dynamic> features;
  const _VipTier(
      {required this.level,
      required this.name,
      required this.emoji,
      required this.color,
      required this.price,
      required this.priceLabel,
      required this.features,});
}

