import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import '../controllers/nobility_controller.dart';

/// Nobility System - Special status system like SashLive
class NobilityScreen extends GetView<NobilityController> {
  const NobilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App bar with nobility background
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.background,
            actions: [
              IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Get.toNamed(AppRoutes.nobilityLeaderboard);
                },
                icon: const Icon(Icons.leaderboard_rounded, color: Colors.white),
                tooltip: 'Leaderboard',
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF8B4513),
                      Color(0xFFD4AF37),
                      Color(0xFFFFD700),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.1,
                        child: Icon(
                          Icons.workspace_premium,
                          size: 200,
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                    const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.workspace_premium,
                            size: 72,
                            color: Colors.white,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Nobility System',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Exclusive privileges for elite members',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Current nobility status
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Obx(() => _buildCurrentStatus()),
            ),
          ),

          // Nobility tiers
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nobility Tiers',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildNobilityTier(
                    'Emperor',
                    7,
                    50000,
                    const Color(0xFFFF0000),
                    [
                      'Exclusive Emperor badge',
                      'Custom entry animation',
                      'Emperor chat bubble',
                      'Priority in all rooms',
                      'Exclusive Emperor frame',
                      'Special effects in live',
                      'Emperor-only events',
                      'Dedicated support',
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildNobilityTier(
                    'King',
                    6,
                    30000,
                    const Color(0xFFFFD700),
                    [
                      'King badge & frame',
                      'Royal entry animation',
                      'King chat bubble',
                      'Priority seating',
                      'Exclusive King events',
                      'Special live effects',
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildNobilityTier(
                    'Duke',
                    5,
                    15000,
                    const Color(0xFF9370DB),
                    [
                      'Duke badge & frame',
                      'Noble entry animation',
                      'Duke chat bubble',
                      'Priority support',
                      'Exclusive Duke events',
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildNobilityTier(
                    'Marquis',
                    4,
                    8000,
                    const Color(0xFF4169E1),
                    [
                      'Marquis badge & frame',
                      'Special entry animation',
                      'Marquis chat bubble',
                      'Priority in rooms',
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildNobilityTier(
                    'Earl',
                    3,
                    4000,
                    const Color(0xFF00CED1),
                    [
                      'Earl badge & frame',
                      'Entry animation',
                      'Earl chat bubble',
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildNobilityTier(
                    'Viscount',
                    2,
                    2000,
                    const Color(0xFF32CD32),
                    [
                      'Viscount badge',
                      'Entry animation',
                      'Special chat bubble',
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildNobilityTier(
                    'Baron',
                    1,
                    1000,
                    const Color(0xFFC0C0C0),
                    [
                      'Baron badge',
                      'Entry animation',
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStatus() {
    if (controller.currentNobility.value == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          children: [
            Icon(Icons.info_outline, color: Colors.white54, size: 48),
            SizedBox(height: 12),
            Text(
              'You don\'t have nobility status yet',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Purchase nobility to unlock exclusive privileges',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final nobility = controller.currentNobility.value!;
    final Color nobilityColor = nobility['color'] as Color;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            nobilityColor.withValues(alpha: 0.3),
            nobilityColor.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: nobilityColor, width: 2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: nobilityColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.workspace_premium,
                    color: Colors.white, size: 32,),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nobility['name'] as String,
                      style: TextStyle(
                        color: nobilityColor,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Level ${nobility['level']}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard('Days Left', '${nobility['daysLeft']}'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('Expires', nobility['expiresAt'] as String),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GradientButton(
            text: 'Renew Nobility',
            onPressed: () => controller.renewNobility(),
            gradient: LinearGradient(colors: [
              nobilityColor,
              nobilityColor.withValues(alpha: 0.6),
            ],),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNobilityTier(
    String name,
    int level,
    int price,
    Color color,
    List<String> benefits,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.3),
                  color.withValues(alpha: 0.1),
                ],
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.workspace_premium,
                      color: Colors.white, size: 24,),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          color: color,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Level $level',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$$price',
                      style: TextStyle(
                        color: color,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      '/month',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Benefits
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Benefits:',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ...benefits.map((benefit) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: color, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              benefit,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),),
                const SizedBox(height: 12),
                GradientButton(
                  text: 'Purchase $name',
                  onPressed: () => controller.purchaseNobility(level, price),
                  gradient: LinearGradient(
                      colors: [color, color.withValues(alpha: 0.6)],),
                  height: 44,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

