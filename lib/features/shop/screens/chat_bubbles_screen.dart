import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Chat Bubbles Shop  SashLive-style custom chat bubble styles
class ChatBubblesScreen extends StatefulWidget {
  const ChatBubblesScreen({super.key});
  @override
  State<ChatBubblesScreen> createState() => _ChatBubblesScreenState();
}

class _ChatBubblesScreenState extends State<ChatBubblesScreen> {
  int _selectedIndex = 0;

  static const _bubbles = [
    {
      'name': 'Default',
      'preview': '💬',
      'price': 0,
      'duration': 'Free',
      'colors': [Color(0xFF1E1E1E), Color(0xFF2A2A2A)],
      'textColor': Color(0xFFFFFFFF),
      'owned': true,
    },
    {
      'name': 'Pink Glow',
      'preview': '🌸',
      'price': 200,
      'duration': '30 days',
      'colors': [Color(0xFFFF4D8D), Color(0xFFFF8C42)],
      'textColor': Color(0xFFFFFFFF),
      'owned': false,
    },
    {
      'name': 'Ocean Blue',
      'preview': '🌊',
      'price': 200,
      'duration': '30 days',
      'colors': [Color(0xFF0099F7), Color(0xFFF11712)],
      'textColor': Color(0xFFFFFFFF),
      'owned': false,
    },
    {
      'name': 'Galaxy',
      'preview': '🌌',
      'price': 500,
      'duration': '30 days',
      'colors': [Color(0xFF6A11CB), Color(0xFF2575FC)],
      'textColor': Color(0xFFFFFFFF),
      'owned': false,
    },
    {
      'name': 'Golden',
      'preview': '⭐',
      'price': 500,
      'duration': '30 days',
      'colors': [Color(0xFFFFD700), Color(0xFFFFA500)],
      'textColor': Color(0xFF000000),
      'owned': false,
    },
    {
      'name': 'Neon Green',
      'preview': '💚',
      'price': 300,
      'duration': '30 days',
      'colors': [Color(0xFF11998E), Color(0xFF38EF7D)],
      'textColor': Color(0xFF000000),
      'owned': false,
    },
    {
      'name': 'Sunset',
      'preview': '🌅',
      'price': 400,
      'duration': '30 days',
      'colors': [Color(0xFFF7971E), Color(0xFFFFD200)],
      'textColor': Color(0xFF000000),
      'owned': false,
    },
    {
      'name': 'VIP Diamond',
      'preview': '💎',
      'price': 1000,
      'duration': '30 days',
      'colors': [Color(0xFF00BFFF), Color(0xFF8A2BE2)],
      'textColor': Color(0xFFFFFFFF),
      'owned': false,
      'vipRequired': 3,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Chat Bubbles'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Preview
          _buildPreview(),
          const SizedBox(height: 8),
          // Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
              ),
              itemCount: _bubbles.length,
              itemBuilder: (_, i) => _BubbleCard(
                bubble: _bubbles[i],
                isSelected: _selectedIndex == i,
                onTap: () => setState(() => _selectedIndex = i),
                onBuy: () => _buyBubble(i),
              ),
            ),
          ),
          // Apply button
          _buildApplyBar(),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    final bubble = _bubbles[_selectedIndex];
    final colors = bubble['colors'] as List<Color>;
    final textColor = bubble['textColor'] as Color;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Preview',
              style: TextStyle(
                  color: AppColors.grey,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,),),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: AppColors.card,),
                child: const Icon(Icons.person_rounded,
                    color: AppColors.grey, size: 18,),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: colors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Text('Hello! This is a preview ??',
                    style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,),),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Text('Looking great! ??',
                  style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,),),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplyBar() {
    final bubble = _bubbles[_selectedIndex];
    final owned = bubble['owned'] as bool;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: GestureDetector(
        onTap: owned ? _applyBubble : () => _buyBubble(_selectedIndex),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            owned
                ? 'Apply Bubble'
                : 'Buy for ${bubble['price']} Coins (${bubble['duration']})',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15,),
          ),
        ),
      ),
    );
  }

  void _buyBubble(int index) {
    final bubble = _bubbles[index];
    final price = bubble['price'] as int;
    if (price == 0) return;

    final mock = MockService.enabled ? Get.find<MockService>() : null;
    if (mock != null && !mock.spendCoins(price)) {
      Get.snackbar('Not Enough Coins', 'You need $price coins',
          backgroundColor: AppColors.error, colorText: Colors.white,);
      return;
    }

    setState(() {
      (_bubbles[index] as Map)['owned'] = true;
      _selectedIndex = index;
    });
    Get.snackbar('? Purchased!', '${bubble['name']} bubble unlocked!',
        backgroundColor: AppColors.success, colorText: Colors.white,);
  }

  void _applyBubble() {
    Get.snackbar('? Applied!',
        '${_bubbles[_selectedIndex]['name']} bubble is now active',
        backgroundColor: AppColors.primary, colorText: Colors.white,);
  }
}

class _BubbleCard extends StatelessWidget {
  final Map<String, dynamic> bubble;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onBuy;

  const _BubbleCard({
    required this.bubble,
    required this.isSelected,
    required this.onTap,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final colors = bubble['colors'] as List<Color>;
    final owned = bubble['owned'] as bool;
    final vipRequired = bubble['vipRequired'] as int?;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Gradient preview strip
                  Container(
                    height: 28,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: colors,
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(bubble['preview'] as String,
                          style: const TextStyle(fontSize: 14),),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(bubble['name'] as String,
                      style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,),),
                  const SizedBox(height: 2),
                  Text(
                    owned
                        ? '? Owned'
                        : '${bubble['price']} ?? · ${bubble['duration']}',
                    style: TextStyle(
                        color: owned ? AppColors.success : AppColors.grey,
                        fontSize: 10,),
                  ),
                ],
              ),
            ),
            if (vipRequired != null)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.5),),
                  ),
                  child: Text('VIP$vipRequired+',
                      style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,),),
                ),
              ),
            if (isSelected)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                      color: AppColors.primary, shape: BoxShape.circle,),
                  child: const Icon(Icons.check_rounded,
                      color: Colors.white, size: 12,),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

