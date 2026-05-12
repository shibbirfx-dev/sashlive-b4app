import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/earnings_controller.dart';

class EarningHistoryScreen extends GetView<EarningsController> {
  const EarningHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
            onPressed: () => Get.back(),
          ),
          title: const Text('Earning History', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
          actions: [
            IconButton(
              icon: const Icon(Icons.account_balance_rounded, color: AppColors.white),
              onPressed: () => Get.toNamed(AppRoutes.withdrawal),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            tabs: [Tab(text: 'Overview'), Tab(text: 'Records')],
          ),
        ),
        body: TabBarView(
          children: [
            _OverviewTab(),
            _RecordsTab(),
          ],
        ),
      ),
    );
  }
}

class _OverviewTab extends GetView<EarningsController> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Total card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF11998E), Color(0xFF38EF7D)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: const Color(0xFF11998E).withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))],
          ),
          child: Column(
            children: [
              Text('TOTAL LIFETIME EARNINGS', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
              const SizedBox(height: 12),
              Obx(() => Text('\$${controller.totalEarningsUSD.value.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900, fontFamily: 'Poppins'))),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SummaryStat(label: 'This Month', value: '\$${controller.monthEarnings.value.toStringAsFixed(2)}'),
                  Container(width: 1, height: 30, color: Colors.white24),
                  _SummaryStat(label: 'This Week', value: '\$${controller.weekEarnings.value.toStringAsFixed(2)}'),
                  Container(width: 1, height: 30, color: Colors.white24),
                  _SummaryStat(label: 'Today', value: '\$${controller.todayEarnings.value.toStringAsFixed(2)}'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        // Chart
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Earnings Trend', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 24),
              SizedBox(
                height: 160,
                child: Obx(() => LineChart(LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: controller.chartData,
                      isCurved: true,
                      color: const Color(0xFF11998E),
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: true, color: const Color(0xFF11998E).withValues(alpha: 0.1)),
                    ),
                  ],
                ))),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        const Text('Earning Categories', style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
        const SizedBox(height: 12),
        const _CategoryItem(label: 'Live Streaming', value: '72%', icon: Icons.videocam_rounded, color: AppColors.primary),
        const _CategoryItem(label: 'Creator Fund', value: '18%', icon: Icons.stars_rounded, color: Color(0xFF11998E)),
        const _CategoryItem(label: 'Referrals', value: '10%', icon: Icons.people_rounded, color: AppColors.secondary),
      ],
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label, value;
  const _SummaryStat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10)),
      ],
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _CategoryItem({required this.label, required this.value, required this.icon, required this.color});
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
          Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _RecordsTab extends GetView<EarningsController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.earningHistory.isEmpty) {
        return const Center(child: Text('No records found', style: TextStyle(color: AppColors.grey)));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.earningHistory.length,
        itemBuilder: (_, i) {
          final r = controller.earningHistory[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: _getColor(r.type).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                  child: Icon(_getIcon(r.type), color: _getColor(r.type), size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                      Text(r.subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('+\$${r.amount.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.success, fontSize: 16, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
                    Text('${r.createdAt.day}/${r.createdAt.month}/${r.createdAt.year}', style: const TextStyle(color: AppColors.grey, fontSize: 10)),
                  ],
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Color _getColor(String type) {
    if (type == 'stream') return AppColors.primary;
    if (type == 'fund') return const Color(0xFF11998E);
    return AppColors.secondary;
  }

  IconData _getIcon(String type) {
    if (type == 'stream') return Icons.videocam_rounded;
    if (type == 'fund') return Icons.stars_rounded;
    return Icons.people_rounded;
  }
}
