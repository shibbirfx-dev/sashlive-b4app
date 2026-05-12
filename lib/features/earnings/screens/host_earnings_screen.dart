import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/earnings_controller.dart';

/// Host Earnings Screen - Track income, points, and withdrawals
class HostEarningsScreen extends GetView<EarningsController> {
  const HostEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Earnings', 
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w800)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded, color: AppColors.primary),
            onPressed: () => Get.toNamed(AppRoutes.hostAnalytics),
          ),
          IconButton(
            icon: const Icon(Icons.history_rounded, color: AppColors.white),
            onPressed: () => Get.toNamed(AppRoutes.earningHistory),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.loadEarnings(),
        color: AppColors.primary,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Total earnings card
              _buildTotalEarningsCard(),
              const SizedBox(height: 24),

              // Points breakdown
              _buildPointsBreakdown(),
              const SizedBox(height: 24),

              // Quick stats grid
              _buildQuickStats(),
              const SizedBox(height: 24),

              // Earnings chart
              _buildEarningsChart(),
              const SizedBox(height: 24),

              // Bonus missions
              _buildBonusMissions(),
              const SizedBox(height: 24),

              // Withdrawal section
              _buildWithdrawalSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTotalEarningsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2575FC).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'TOTAL EARNINGS',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('\$', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
              ),
              Text(
                controller.totalEarningsUSD.value.toStringAsFixed(2),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          )),
          Obx(() => Text(
            '${controller.totalPoints.value.toStringAsFixed(0)} Points',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          )),
          const SizedBox(height: 28),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildEarningsStat('Today', '\$${controller.todayEarnings.value.toStringAsFixed(2)}', Icons.today_rounded),
              _buildEarningsStat('This Week', '\$${controller.weekEarnings.value.toStringAsFixed(2)}', Icons.calendar_view_week_rounded),
              _buildEarningsStat('This Month', '\$${controller.monthEarnings.value.toStringAsFixed(2)}', Icons.calendar_month_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildPointsBreakdown() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Points Summary',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            '10,000 Points = \$1 USD',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 24),
          Obx(() => Column(
            children: [
              _buildPointRow('Available for Withdrawal', controller.availablePoints.value, AppColors.primary, Icons.account_balance_wallet_rounded),
              const SizedBox(height: 16),
              _buildPointRow('Pending Settlement', controller.pendingPoints.value, Colors.orange, Icons.pending_actions_rounded),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildPointRow(String label, double points, Color color, IconData icon) {
    final usd = points / 10000;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              Text('${points.toStringAsFixed(0)} Points', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ),
        Text(
          '\$${usd.toStringAsFixed(2)}',
          style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Poppins'),
        ),
      ],
    );
  }

  Widget _buildQuickStats() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _buildStatCard('Gifts Received', '${controller.totalGiftsReceived.value}', Icons.card_giftcard_rounded, AppColors.giftPink),
        _buildStatCard('Live Hours', '${controller.totalLiveHours.value}h', Icons.timer_rounded, Colors.blue),
        _buildStatCard('Avg / Stream', '\$${controller.avgPerStream.value.toStringAsFixed(2)}', Icons.trending_up_rounded, Colors.green),
        _buildStatCard('Top Giver', controller.topSupporter.value, Icons.star_rounded, AppColors.coinGold),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsChart() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Earnings Trend', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
              Obx(() => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
                child: DropdownButton<String>(
                  value: controller.chartPeriod.value,
                  dropdownColor: AppColors.card,
                  underline: const SizedBox(),
                  style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w700),
                  items: const [
                    DropdownMenuItem(value: 'week', child: Text('Week')),
                    DropdownMenuItem(value: 'month', child: Text('Month')),
                    DropdownMenuItem(value: 'year', child: Text('Year')),
                  ],
                  onChanged: (v) => v != null ? controller.chartPeriod.value = v : null,
                ),
              )),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: Obx(() => LineChart(_getChartData())),
          ),
        ],
      ),
    );
  }

  LineChartData _getChartData() {
    return LineChartData(
      gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 1, getDrawingHorizontalLine: (_) => const FlLine(color: Colors.white10, strokeWidth: 1)),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (v, m) => Text(controller.getChartLabel(v.toInt()), style: const TextStyle(color: Colors.white38, fontSize: 10)),
        )),
        leftTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 35,
          getTitlesWidget: (v, m) => Text('\$${v.toInt()}', style: const TextStyle(color: Colors.white38, fontSize: 10)),
        )),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: controller.chartData,
          isCurved: true,
          gradient: const LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
          barWidth: 4,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(colors: [AppColors.primary.withValues(alpha: 0.2), AppColors.primary.withValues(alpha: 0.0)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
          ),
        ),
      ],
    );
  }

  Widget _buildBonusMissions() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Active Missions', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
              TextButton(
                onPressed: () => Get.toNamed(AppRoutes.missions),
                child: const Text('View All', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Obx(() => Column(
            children: controller.activeMissions.map((m) => _buildMissionItem(m)).toList(),
          )),
        ],
      ),
    );
  }

  Widget _buildMissionItem(Map<String, dynamic> mission) {
    final progress = (mission['progress'] as num) / (mission['target'] as num);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(mission['title'], style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              Text('+${mission['reward']} Pts', style: const TextStyle(color: AppColors.coinGold, fontSize: 12, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 8,
              backgroundColor: AppColors.surface,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawalSection() {
    return Obx(() {
      final availableUSD = controller.availablePoints.value / 10000;
      final canWithdraw = availableUSD >= 10;

      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: canWithdraw ? Colors.green.withValues(alpha: 0.1) : AppColors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: canWithdraw ? Colors.green.withValues(alpha: 0.3) : AppColors.border),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(canWithdraw ? Icons.check_circle_rounded : Icons.lock_rounded, color: canWithdraw ? Colors.green : AppColors.grey, size: 28),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ready for Payout', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                      Text(canWithdraw ? 'You can withdraw \$${availableUSD.toStringAsFixed(2)}' : 'Min. \$10.00 required to withdraw', 
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            GradientButton(
              text: canWithdraw ? 'WITHDRAW NOW' : 'NOT ENOUGH POINTS',
              onPressed: canWithdraw ? () => _showWithdrawalDialog() : null,
              height: 56,
              gradient: canWithdraw ? const LinearGradient(colors: [Colors.green, Color(0xFF00C853)]) : null,
            ),
          ],
        ),
      );
    });
  }

  void _showWithdrawalDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Withdraw Earnings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Available: \$${(controller.availablePoints.value / 10000).toStringAsFixed(2)}', style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            const Text('Choose payout method:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            _buildPayoutOption('PayPal', Icons.payment_rounded),
            _buildPayoutOption('Bank Transfer', Icons.account_balance_rounded),
            _buildPayoutOption('Sash Coins', Icons.monetization_on_rounded),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('CANCEL', style: TextStyle(color: AppColors.grey))),
          TextButton(
            onPressed: () {
              Get.back();
              Get.snackbar('Success', 'Withdrawal request submitted!', backgroundColor: AppColors.success, colorText: Colors.white);
            },
            child: const Text('SUBMIT', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _buildPayoutOption(String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
          const Spacer(),
          const Icon(Icons.chevron_right_rounded, color: AppColors.grey, size: 20),
        ],
      ),
    );
  }
}
