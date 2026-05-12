import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Room Themes Shop  SashLive-style live room background themes
class RoomThemesScreen extends StatefulWidget {
  const RoomThemesScreen({super.key});
  @override
  State<RoomThemesScreen> createState() => _RoomThemesScreenState();
}

class _RoomThemesScreenState extends State<RoomThemesScreen> {
  int _selectedIndex = 0;

  static const _themes = [
    {
      'name': 'Default Dark',
      'emoji': '🌑',
      'price': 0,
      'duration': 'Free',
      'owned': true,
      'gradient': [Color(0xFF0D0D0D), Color(0xFF1A1A1A)],
      'accent': Color(0xFFFF4D8D),
      'desc': 'Classic dark room',
    },
    {
      'name': 'Neon City',
      'emoji': '🌆',
      'price': 500,
      'duration': '30 days',
      'owned': false,
      'gradient': [Color(0xFF0F0C29), Color(0xFF302B63)],
      'accent': Color(0xFF00FFFF),
      'desc': 'Cyberpunk neon vibes',
    },
    {
      'name': 'Cherry Blossom',
      'emoji': '🌸',
      'price': 400,
      'duration': '30 days',
      'owned': false,
      'gradient': [Color(0xFFFFB7C5), Color(0xFFFF69B4)],
      'accent': Color(0xFFFF1493),
      'desc': 'Soft pink floral theme',
    },
    {
      'name': 'Ocean Deep',
      'emoji': '🌊',
      'price': 400,
      'duration': '30 days',
      'owned': false,
      'gradient': [Color(0xFF006994), Color(0xFF00CED1)],
      'accent': Color(0xFF7FFFD4),
      'desc': 'Deep ocean atmosphere',
    },
    {
      'name': 'Galaxy',
      'emoji': '🌌',
      'price': 800,
      'duration': '30 days',
      'owned': false,
      'gradient': [Color(0xFF0B0C10), Color(0xFF1F2833)],
      'accent': Color(0xFF66FCF1),
      'desc': 'Cosmic space theme',
    },
    {
      'name': 'Sunset',
      'emoji': '🌅',
      'price': 500,
      'duration': '30 days',
      'owned': false,
      'gradient': [Color(0xFFFF6B35), Color(0xFFF7C59F)],
      'accent': Color(0xFFFFD700),
      'desc': 'Warm golden hour',
    },
    {
      'name': 'Forest',
      'emoji': '🌲',
      'price': 400,
      'duration': '30 days',
      'owned': false,
      'gradient': [Color(0xFF134E5E), Color(0xFF71B280)],
      'accent': Color(0xFF90EE90),
      'desc': 'Peaceful forest retreat',
    },
    {
      'name': 'Royal Gold',
      'emoji': '👑',
      'price': 1000,
      'duration': '30 days',
      'owned': false,
      'gradient': [Color(0xFF1A0A00), Color(0xFF3D2B00)],
      'accent': Color(0xFFFFD700),
      'desc': 'Luxurious royal theme',
      'vipRequired': 2,
    },
    {
      'name': 'Diamond Palace',
      'emoji': '💎',
      'price': 2000,
      'duration': '30 days',
      'owned': false,
      'gradient': [Color(0xFF0A0A1A), Color(0xFF1A1A3E)],
      'accent': Color(0xFF00BFFF),
      'desc': 'Exclusive diamond theme',
      'vipRequired': 4,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Room Themes'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Preview
          _buildPreview(),
          // List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _themes.length,
              itemBuilder: (_, i) => _ThemeCard(
                theme: _themes[i],
                isSelected: _selectedIndex == i,
                onTap: () => setState(() => _selectedIndex = i),
                onBuy: () => _buyTheme(i),
              ),
            ),
          ),
          // Apply bar
          _buildApplyBar(),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    final theme = _themes[_selectedIndex];
    final gradient = theme['gradient'] as List<Color>;
    final accent = theme['accent'] as Color;

    return Container(
      margin: const EdgeInsets.all(16),
      height: 140,
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.5), width: 2),
      ),
      child: Stack(
        children: [
          // Decorative elements
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                        color: Colors.red, shape: BoxShape.circle,),
                  ),
                  const SizedBox(width: 4),
                  const Text('LIVE',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,),),
                ],
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(theme['emoji'] as String,
                    style: const TextStyle(fontSize: 36),),
                const SizedBox(height: 6),
                Text(theme['name'] as String,
                    style: TextStyle(
                        color: accent,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,),),
                Text(theme['desc'] as String,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 11),),
              ],
            ),
          ),
          // Mock chat bubbles
          Positioned(
            bottom: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('?? Looking amazing!',
                  style: TextStyle(color: accent, fontSize: 10),),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplyBar() {
    final theme = _themes[_selectedIndex];
    final owned = theme['owned'] as bool;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: GestureDetector(
        onTap: owned ? _applyTheme : () => _buyTheme(_selectedIndex),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            owned
                ? 'Apply Theme'
                : 'Buy for ${theme['price']} Coins (${theme['duration']})',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15,),
          ),
        ),
      ),
    );
  }

  void _buyTheme(int index) {
    final theme = _themes[index];
    final price = theme['price'] as int;
    final vipRequired = theme['vipRequired'] as int?;

    if (vipRequired != null) {
      Get.snackbar('VIP Required',
          'You need VIP Level $vipRequired to unlock this theme',
          backgroundColor: AppColors.surface, colorText: AppColors.white,);
      return;
    }

    final mock = MockService.enabled ? Get.find<MockService>() : null;
    if (mock != null && !mock.spendCoins(price)) {
      Get.snackbar('Not Enough Coins', 'You need $price coins',
          backgroundColor: AppColors.error, colorText: Colors.white,);
      return;
    }

    setState(() {
      (_themes[index] as Map)['owned'] = true;
      _selectedIndex = index;
    });
    Get.snackbar('? Purchased!', '${theme['name']} theme unlocked!',
        backgroundColor: AppColors.success, colorText: Colors.white,);
  }

  void _applyTheme() {
    Get.snackbar('? Applied!',
        '${_themes[_selectedIndex]['name']} theme is now active for your room',
        backgroundColor: AppColors.primary, colorText: Colors.white,);
  }
}

class _ThemeCard extends StatelessWidget {
  final Map<String, dynamic> theme;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onBuy;

  const _ThemeCard({
    required this.theme,
    required this.isSelected,
    required this.onTap,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = theme['gradient'] as List<Color>;
    final accent = theme['accent'] as Color;
    final owned = theme['owned'] as bool;
    final vipRequired = theme['vipRequired'] as int?;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Gradient preview
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: accent.withValues(alpha: 0.5), width: 1.5,),
              ),
              child: Center(
                child: Text(theme['emoji'] as String,
                    style: const TextStyle(fontSize: 24),),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(theme['name'] as String,
                          style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,),),
                      if (vipRequired != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1,),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('VIP$vipRequired+',
                              style: const TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,),),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(theme['desc'] as String,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 11,),),
                  const SizedBox(height: 4),
                  Text(
                    owned
                        ? '? Owned'
                        : '${theme['price']} ?? · ${theme['duration']}',
                    style: TextStyle(
                        color: owned ? AppColors.success : AppColors.grey,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                    color: AppColors.primary, shape: BoxShape.circle,),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 14,),
              ),
          ],
        ),
      ),
    );
  }
}

