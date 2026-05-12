import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/earnings_controller.dart';

class CreatorFundScreen extends GetView<EarningsController> {
  const CreatorFundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: AppColors.background,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Obx(() => _CreatorFundHeader(
                isEnrolled: controller.isCreatorFundEnrolled.value,
                totalEarned: controller.totalEarningsUSD.value,
                pendingPayout: controller.pendingPoints.value / 10000,
              )),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                color: AppColors.background,
                child: const TabBar(
                  tabs: [
                    Tab(text: 'Overview'),
                    Tab(text: 'Earnings'),
                    Tab(text: 'Requirements'),
                  ],
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 3,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.grey,
                  labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
        body: DefaultTabController(
          length: 3,
          child: Column(
            children: [
              const TabBar(
                tabs: [
                  Tab(text: 'Overview'),
                  Tab(text: 'Earnings'),
                  Tab(text: 'Requirements'),
                ],
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.grey,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _OverviewTab(),
                    _EarningsTab(),
                    const _RequirementsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Overriding build because NestedScrollView with DefaultTabController can be tricky
  // Re-writing as a StatelessWidget for simplicity since it's GetView
}

// Rewriting properly for TabBarView
class CreatorFundScreenContent extends GetView<EarningsController> {
  const CreatorFundScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: NestedScrollView(
          headerSliverBuilder: (_, __) => [
            SliverAppBar(
              expandedHeight: 240,
              pinned: true,
              backgroundColor: AppColors.background,
              systemOverlayStyle: SystemUiOverlayStyle.light,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
                onPressed: () => Get.back(),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Obx(() => _CreatorFundHeader(
                  isEnrolled: controller.isCreatorFundEnrolled.value,
                  totalEarned: controller.totalEarningsUSD.value,
                  pendingPayout: controller.pendingPoints.value / 10000,
                )),
              ),
              bottom: const TabBar(
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.grey,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                tabs: [
                  Tab(text: 'Overview'),
                  Tab(text: 'Earnings'),
                  Tab(text: 'Requirements'),
                ],
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _OverviewTab(),
              _EarningsTab(),
              const _RequirementsTab(),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Header -------------------------------------------------------------------
class _CreatorFundHeader extends StatelessWidget {
  final bool isEnrolled;
  final double totalEarned;
  final double pendingPayout;
  const _CreatorFundHeader({
    required this.isEnrolled,
    required this.totalEarned,
    required this.pendingPayout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 56, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💰', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Creator Fund',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
                  Text(
                    isEnrolled ? '✨ Enrolled & Earning' : 'Earn real money from your streams',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _FundStat(label: 'Total Earned', value: '\$${totalEarned.toStringAsFixed(2)}', icon: Icons.account_balance_wallet_rounded)),
              const SizedBox(width: 12),
              Expanded(child: _FundStat(label: 'Pending', value: '\$${pendingPayout.toStringAsFixed(2)}', icon: Icons.pending_rounded)),
            ],
          ),
        ],
      ),
    );
  }
}

class _FundStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _FundStat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
          Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 11)),
        ],
      ),
    );
  }
}

// --- Overview Tab -------------------------------------------------------------
class _OverviewTab extends GetView<EarningsController> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Obx(() => Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: controller.isCreatorFundEnrolled.value ? AppColors.success.withValues(alpha: 0.08) : AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: controller.isCreatorFundEnrolled.value ? AppColors.success.withValues(alpha: 0.3) : AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    controller.isCreatorFundEnrolled.value ? Icons.check_circle_rounded : Icons.info_rounded,
                    color: controller.isCreatorFundEnrolled.value ? AppColors.success : AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    controller.isCreatorFundEnrolled.value ? 'Status: Enrolled' : 'Status: Not Enrolled',
                    style: const TextStyle(color: AppColors.white, fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                controller.isCreatorFundEnrolled.value
                    ? 'Congratulations! You are officially part of the SashLive Creator Fund. Keep streaming and engaging with your audience to maximize your monthly payout.'
                    : 'The Creator Fund is designed to reward our top-performing hosts. Join today to start earning real money based on your content quality and viewer engagement.',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
              ),
              if (!controller.isCreatorFundEnrolled.value) ...[
                const SizedBox(height: 20),
                GradientButton(
                  text: 'APPLY FOR FUND',
                  onPressed: () => _showEnrollSheet(context),
                  gradient: const LinearGradient(colors: [Color(0xFF11998E), Color(0xFF38EF7D)]),
                ),
              ],
            ],
          ),
        )),
        const SizedBox(height: 24),
        const Text('How It Works', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
        const SizedBox(height: 16),
        const _HowItWorksItem(step: '1', title: 'Stream Regularly', desc: 'Go live at least 3 times per week for 30+ minutes each', icon: Icons.videocam_rounded, color: AppColors.primary),
        const _HowItWorksItem(step: '2', title: 'Grow Your Audience', desc: 'More viewers = more earnings. Engage with your community', icon: Icons.people_rounded, color: AppColors.secondary),
        const _HowItWorksItem(step: '3', title: 'Earn Diamonds', desc: 'Receive gifts from viewers that convert to diamonds', icon: Icons.diamond_rounded, color: Color(0xFF00BFFF)),
        const _HowItWorksItem(step: '4', title: 'Monthly Payout', desc: 'Convert diamonds to USD and withdraw to your bank', icon: Icons.account_balance_rounded, color: Color(0xFF11998E)),
      ],
    );
  }

  void _showEnrollSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        decoration: const BoxDecoration(color: Color(0xFF1A1A1A), borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 28),
            const Text('🎉', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            const Text('Join Creator Fund', style: TextStyle(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
            const SizedBox(height: 12),
            const Text(
              'By enrolling, you agree to our Creator Fund terms and conditions. Your earnings will be calculated based on stream performance and community engagement.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 32),
            GradientButton(
              text: 'AGREE & ENROLL',
              onPressed: () {
                controller.enrollInCreatorFund();
                Get.back();
                Get.snackbar('Success', 'Welcome to the Creator Fund!', backgroundColor: AppColors.success, colorText: Colors.white, icon: const Icon(Icons.celebration, color: Colors.white));
              },
              gradient: const LinearGradient(colors: [Color(0xFF11998E), Color(0xFF38EF7D)]),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowItWorksItem extends StatelessWidget {
  final String step, title, desc;
  final IconData icon;
  final Color color;
  const _HowItWorksItem({required this.step, required this.title, required this.desc, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(step, style: TextStyle(color: color.withValues(alpha: 0.3), fontSize: 24, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
        ],
      ),
    );
  }
}

// --- Earnings Tab -------------------------------------------------------------
class _EarningsTab extends GetView<EarningsController> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Monthly Performance', style: TextStyle(color: AppColors.white, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 24),
              SizedBox(
                height: 140,
                child: Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: controller.chartData.map((spot) => _BarItem(value: spot.y)).toList(),
                )),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text('Earning Sources', style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
        const SizedBox(height: 12),
        const _SourceItem(label: 'Gift Revenue (70%)', value: '\$214.50', icon: Icons.card_giftcard_rounded, color: AppColors.primary),
        const _SourceItem(label: 'Creator Bonus', value: '\$85.00', icon: Icons.stars_rounded, color: AppColors.coinGold),
        const _SourceItem(label: 'Referral Bonus', value: '\$15.30', icon: Icons.people_rounded, color: AppColors.secondary),
        const SizedBox(height: 32),
        GradientButton(
          text: 'WITHDRAW EARNINGS',
          onPressed: () => Get.toNamed(AppRoutes.withdrawal),
          gradient: const LinearGradient(colors: [Color(0xFF11998E), Color(0xFF38EF7D)]),
        ),
      ],
    );
  }
}

class _BarItem extends StatelessWidget {
  final double value;
  const _BarItem({required this.value});

  @override
  Widget build(BuildContext context) {
    final height = (value * 40).clamp(10.0, 100.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 24,
          height: height,
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF11998E), Color(0xFF38EF7D)], begin: Alignment.topCenter, end: Alignment.bottomCenter), borderRadius: BorderRadius.circular(6)),
        ),
        const SizedBox(height: 8),
        const Text('Mon', style: TextStyle(color: AppColors.grey, fontSize: 9)),
      ],
    );
  }
}

class _SourceItem extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _SourceItem({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 16),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 14))),
          Text(value, style: const TextStyle(color: AppColors.success, fontSize: 16, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
        ],
      ),
    );
  }
}

// --- Requirements Tab ---------------------------------------------------------
class _RequirementsTab extends GetView<EarningsController> {
  const _RequirementsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _RequirementCard(title: 'Followers', current: '${controller.followerCount.value}', target: '1,000', icon: Icons.people_rounded, progress: controller.followerCount.value / 1000),
        _RequirementCard(title: 'Stream Hours', current: '${controller.totalLiveHours.value}h', target: '20h', icon: Icons.timer_rounded, progress: controller.totalLiveHours.value / 20),
        const _RequirementCard(title: 'Account Age', current: '94 days', target: '30 days', icon: Icons.calendar_today_rounded, progress: 1.0),
        const _RequirementCard(title: 'Community Standing', current: 'Excellent', target: 'No Violations', icon: Icons.shield_rounded, progress: 1.0),
      ],
    );
  }
}

class _RequirementCard extends StatelessWidget {
  final String title, current, target;
  final IconData icon;
  final double progress;
  const _RequirementCard({required this.title, required this.current, required this.target, required this.icon, required this.progress});

  @override
  Widget build(BuildContext context) {
    final isMet = progress >= 1.0;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: isMet ? AppColors.success.withValues(alpha: 0.3) : AppColors.border)),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: isMet ? AppColors.success : AppColors.primary, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700))),
              if (isMet) const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Current: $current', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              Text('Target: $target', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: progress.clamp(0, 1), minHeight: 6, backgroundColor: AppColors.surface, valueColor: AlwaysStoppedAnimation<Color>(isMet ? AppColors.success : AppColors.primary)),
          ),
        ],
      ),
    );
  }
}
