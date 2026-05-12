import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/features/auth/controllers/auth_controller.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/earnings_controller.dart';

class HostAnalyticsScreen extends StatefulWidget {
  const HostAnalyticsScreen({super.key});

  @override
  State<HostAnalyticsScreen> createState() => _HostAnalyticsScreenState();
}

class _HostAnalyticsScreenState extends State<HostAnalyticsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final EarningsController controller = Get.find<EarningsController>();
  final AuthController authController = Get.find<AuthController>();
  String _selectedPeriod = '7d';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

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
              background: Obx(() => _AnalyticsHeader(
                user: authController.currentUser.value,
                selectedPeriod: _selectedPeriod,
                onPeriodChange: (p) => setState(() => _selectedPeriod = p),
                totalEarnings: controller.totalEarningsUSD.value,
                totalGifts: controller.totalGiftsReceived.value,
                followers: controller.followerCount.value,
              )),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [Tab(text: 'Overview'), Tab(text: 'Viewers'), Tab(text: 'Gifts'), Tab(text: 'Growth')],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _OverviewTab(controller: controller),
            _ViewersTab(data: controller.viewerData),
            _GiftsTab(data: controller.chartData),
            _GrowthTab(data: controller.growthData),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsHeader extends StatelessWidget {
  final dynamic user;
  final String selectedPeriod;
  final Function(String) onPeriodChange;
  final double totalEarnings;
  final int totalGifts;
  final int followers;

  const _AnalyticsHeader({
    required this.user,
    required this.selectedPeriod,
    required this.onPeriodChange,
    required this.totalEarnings,
    required this.totalGifts,
    required this.followers,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 56, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Host Analytics', style: TextStyle(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
          const SizedBox(height: 16),
          Row(
            children: [
              _KpiCard(label: 'Earnings', value: '\$${totalEarnings.toStringAsFixed(2)}', change: '+12%', isUp: true),
              const SizedBox(width: 10),
              _KpiCard(label: 'Followers', value: '${(followers / 1000).toStringAsFixed(1)}K', change: '+8%', isUp: true),
              const SizedBox(width: 10),
              _KpiCard(label: 'Gifts', value: '$totalGifts', change: '+24%', isUp: true),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: ['7d', '30d', '90d', 'All'].map((p) => GestureDetector(
              onTap: () => onPeriodChange(p),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: selectedPeriod == p ? AppColors.primary : Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(p, style: TextStyle(color: selectedPeriod == p ? Colors.white : Colors.white60, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label, value, change;
  final bool isUp;
  const _KpiCard({required this.label, required this.value, required this.change, required this.isUp});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withValues(alpha: 0.05))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(color: AppColors.white, fontSize: 16, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, color: isUp ? AppColors.success : AppColors.error, size: 10),
                const SizedBox(width: 2),
                Text(change, style: TextStyle(color: isUp ? AppColors.success : AppColors.error, fontSize: 10, fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- Tabs ---------------------------------------------------------------------
class _OverviewTab extends StatelessWidget {
  final EarningsController controller;
  const _OverviewTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Stream Performance', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.1,
          children: [
            const _MetricCard(label: 'Total Streams', value: '47', icon: Icons.videocam_rounded, color: AppColors.primary),
            const _MetricCard(label: 'Avg Duration', value: '1h 23m', icon: Icons.timer_rounded, color: AppColors.secondary),
            const _MetricCard(label: 'Peak Viewers', value: '8,900', icon: Icons.people_rounded, color: AppColors.info),
            _MetricCard(label: 'Live Hours', value: '${controller.totalLiveHours.value}h', icon: Icons.access_time_rounded, color: AppColors.warning),
            const _MetricCard(label: 'PK Wins', value: '12/15', icon: Icons.sports_kabaddi_rounded, color: Color(0xFF9C27B0)),
            const _MetricCard(label: 'Avg Viewers', value: '2,340', icon: Icons.bar_chart_rounded, color: AppColors.success),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Engagement Insights', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
        const SizedBox(height: 12),
        const _InsightCard(title: '🔥 Peak Engagement: 9PM', desc: 'Your audience is most active between 8PM and 10PM. Streaming during this window can increase gifts by 25%.'),
        const _InsightCard(title: '⭐ Fan Loyalty: High', desc: 'Over 40% of your gifts come from recurring supporters. Consider starting a Fans Club for them.'),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _MetricCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withValues(alpha: 0.2))),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 9), textAlign: TextAlign.center, maxLines: 1),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final String title, desc;
  const _InsightCard({required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4)),
        ],
      ),
    );
  }
}

// --- Specific Tabs ------------------------------------------------------------
class _ViewersTab extends StatelessWidget {
  final List<FlSpot> data;
  const _ViewersTab({required this.data});
  @override
  Widget build(BuildContext context) => _ChartTab(title: 'Daily Viewers', data: data, color: AppColors.primary, label: 'Viewers');
}

class _GiftsTab extends StatelessWidget {
  final List<FlSpot> data;
  const _GiftsTab({required this.data});
  @override
  Widget build(BuildContext context) => _ChartTab(title: 'Gift Revenue', data: data, color: AppColors.coinGold, label: 'Coins');
}

class _GrowthTab extends StatelessWidget {
  final List<FlSpot> data;
  const _GrowthTab({required this.data});
  @override
  Widget build(BuildContext context) => _ChartTab(title: 'Follower Growth', data: data, color: AppColors.success, label: 'Followers');
}

class _ChartTab extends StatelessWidget {
  final String title, label;
  final List<FlSpot> data;
  final Color color;
  const _ChartTab({required this.title, required this.data, required this.color, required this.label});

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
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 24),
              SizedBox(
                height: 200,
                child: LineChart(LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: data,
                      isCurved: true,
                      color: color,
                      barWidth: 4,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: true, color: color.withValues(alpha: 0.1)),
                    ),
                  ],
                )),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text('Key Takeaway', style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withValues(alpha: 0.3))),
          child: Text('Your $label trend is currently up by 15% compared to the previous period. Consistent streaming during peak hours is the primary driver of this growth.', 
            style: TextStyle(color: color, fontSize: 13, height: 1.5, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}
