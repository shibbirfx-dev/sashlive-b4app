import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/models/vip_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/vip_controller.dart';

class VipScreen extends GetView<VipController> {
  const VipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.background,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.white),
              onPressed: () => Get.back(),
            ),
            actions: [
              TextButton(
                onPressed: controller.restorePurchases,
                child: const Text('Restore',
                    style: TextStyle(color: AppColors.primary, fontSize: 13)),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _VipHero(controller: controller),
            ),
          ),
        ],
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.vipGold));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              // Active VIP info
              if (controller.isVip.value) ...[
                _ActiveVipCard(controller: controller),
                const SizedBox(height: 16),
              ],
              // Tier cards
              ...controller.vipTiers.map(
                  (tier) => _VipTierCard(tier: tier, controller: controller)),
            ],
          );
        }),
      ),
    );
  }
}

// ─── Hero ────────────────────────────────────────────────────────────────────

class _VipHero extends StatelessWidget {
  final VipController controller;
  const _VipHero({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 56, 20, 16),
      child: Obx(() => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Text('👑', style: TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('VIP Membership',
                      style: TextStyle(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Poppins')),
                  Text(
                    controller.isVip.value
                        ? '${controller.currentTierName} · ${controller.daysRemaining} days left'
                        : 'Unlock exclusive privileges',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12),
                  ),
                ]),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                _HeroStat(
                    label: 'Current Tier',
                    value: controller.isVip.value
                        ? controller.currentTierName
                        : 'None',
                    color: AppColors.vipGold),
                const SizedBox(width: 16),
                _HeroStat(
                    label: 'Privileges',
                    value: '${controller.activePrivileges.length}',
                    color: AppColors.primary),
                const SizedBox(width: 16),
                _HeroStat(
                    label: 'Days Left',
                    value: controller.isVip.value
                        ? '${controller.daysRemaining}'
                        : '—',
                    color: AppColors.success),
              ]),
            ],
          )),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _HeroStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins')),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 11)),
        ],
      );
}

// ─── Active VIP Card ─────────────────────────────────────────────────────────

class _ActiveVipCard extends StatelessWidget {
  final VipController controller;
  const _ActiveVipCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.vipGold.withValues(alpha: 0.4),
              blurRadius: 16,
              spreadRadius: 2),
        ],
      ),
      child: Obx(() => Row(children: [
            const Icon(Icons.workspace_premium_rounded,
                color: Colors.white, size: 40),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(controller.currentTierName,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Poppins')),
                    Text(
                        '${controller.daysRemaining} days remaining · ${controller.activePrivileges.length} privileges',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
                  ]),
            ),
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.subscriptionManagement),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Manage',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
            ),
          ])),
    );
  }
}

// ─── VIP Tier Card ───────────────────────────────────────────────────────────

class _VipTierCard extends StatelessWidget {
  final VipModel tier;
  final VipController controller;
  const _VipTierCard({required this.tier, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isCurrentLevel = controller.currentVipLevel.value == tier.level;
      final isOwned = controller.currentVipLevel.value >= tier.level;

      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: isCurrentLevel
              ? AppColors.vipGold.withValues(alpha: 0.08)
              : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrentLevel
                ? AppColors.vipGold.withValues(alpha: 0.5)
                : AppColors.border,
            width: isCurrentLevel ? 2 : 1,
          ),
        ),
        child: Column(children: [
          // Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: isOwned
                  ? LinearGradient(
                      colors: [
                        AppColors.vipGold.withValues(alpha: 0.2),
                        AppColors.vipGold.withValues(alpha: 0.05),
                      ],
                    )
                  : null,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isOwned
                        ? [AppColors.vipGold, const Color(0xFFFFA500)]
                        : [AppColors.grey, AppColors.textSecondary],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text('${tier.level}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text(tier.name,
                            style: TextStyle(
                                color: isOwned
                                    ? AppColors.vipGold
                                    : AppColors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800)),
                        if (isCurrentLevel) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.vipGold,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('ACTIVE',
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900)),
                          ),
                        ],
                      ]),
                      Row(children: [
                        const Icon(Icons.monetization_on_rounded,
                            color: AppColors.coinGold, size: 13),
                        const SizedBox(width: 3),
                        Text('${tier.monthlyPrice} SashCoins / 30 days',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 12)),
                      ]),
                    ]),
              ),
              if (isOwned)
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 24),
            ]),
          ),
          // Privileges
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Privileges',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: tier.privileges
                    .take(4)
                    .map((p) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color:
                                    AppColors.primary.withValues(alpha: 0.3)),
                          ),
                          child: Text(p,
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600)),
                        ))
                    .toList(),
              ),
              if (tier.privileges.length > 4)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('+${tier.privileges.length - 4} more privileges',
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 11)),
                ),
              if (!isOwned) ...[
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    _showPurchaseDialog(context, tier);
                  },
                  child: Obx(() => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: controller.isPurchasing.value
                              ? null
                              : const LinearGradient(
                                  colors: [
                                    AppColors.vipGold,
                                    Color(0xFFFFA500)
                                  ],
                                ),
                          color: controller.isPurchasing.value
                              ? AppColors.border
                              : null,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: controller.isPurchasing.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : Text(
                                  'Upgrade to ${tier.name}',
                                  style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800),
                                ),
                        ),
                      )),
                ),
              ],
            ]),
          ),
        ]),
      );
    });
  }

  void _showPurchaseDialog(BuildContext context, VipModel tier) {
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(children: [
        const Text('👑', style: TextStyle(fontSize: 24)),
        const SizedBox(width: 8),
        Text('Upgrade to ${tier.name}',
            style: const TextStyle(
                color: AppColors.white, fontWeight: FontWeight.w800)),
      ]),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.coinGold.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: AppColors.coinGold.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Cost (30 days)',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              Row(children: [
                const Icon(Icons.monetization_on_rounded,
                    color: AppColors.coinGold, size: 16),
                const SizedBox(width: 4),
                Text('${tier.monthlyPrice} SashCoins',
                    style: const TextStyle(
                        color: AppColors.coinGold,
                        fontSize: 14,
                        fontWeight: FontWeight.w800)),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Your VIP will be active for 30 days. You can renew before it expires.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ]),
      actions: [
        TextButton(
            onPressed: () => Get.back(),
            child:
                const Text('Cancel', style: TextStyle(color: AppColors.grey))),
        ElevatedButton(
          onPressed: () async {
            Get.back();
            await controller.purchaseVipWithCoins(tier.level);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.vipGold,
            foregroundColor: Colors.black,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Purchase',
              style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    ));
  }
}
