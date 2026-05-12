import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Agency Commission Screen -------------------------------------------------
class AgencyCommissionScreen extends StatefulWidget {
  const AgencyCommissionScreen({super.key});
  @override
  State<AgencyCommissionScreen> createState() => _AgencyCommissionScreenState();
}

class _AgencyCommissionScreenState extends State<AgencyCommissionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _period = 'month';

  static const _periods = [
    {'id': 'week', 'label': 'Week'},
    {'id': 'month', 'label': 'Month'},
    {'id': 'year', 'label': 'Year'},
  ];

  static final _commissionData = [
    const FlSpot(0, 12.50),
    const FlSpot(1, 18.30),
    const FlSpot(2, 24.80),
    const FlSpot(3, 31.20),
    const FlSpot(4, 22.10),
    const FlSpot(5, 38.90),
    const FlSpot(6, 45.60),
    const FlSpot(7, 29.40),
    const FlSpot(8, 52.70),
    const FlSpot(9, 41.30),
    const FlSpot(10, 58.80),
    const FlSpot(11, 67.50),
  ];

  // Mock host commissions
  static final _hostCommissions = MockData.users
      .map(
        (u) => _HostCommission(
          user: u,
          earnings: u.totalGiftsReceived.toDouble() / 100,
          commission: u.totalGiftsReceived.toDouble() / 100 * 0.15,
          streams: (u.level * 3),
          isActive: u.isOnline,
        ),
      )
      .toList()
    ..sort((a, b) => b.commission.compareTo(a.commission));

  double get _totalCommission =>
      _hostCommissions.fold(0.0, (s, h) => s + h.commission);
  double get _totalHostEarnings =>
      _hostCommissions.fold(0.0, (s, h) => s + h.earnings);

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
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
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Commission',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.withdrawal),
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Withdraw',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [Tab(text: 'Overview'), Tab(text: 'By Host')],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _OverviewTab(
            totalCommission: _totalCommission,
            totalHostEarnings: _totalHostEarnings,
            commissionData: _commissionData,
            period: _period,
            periods: _periods,
            onPeriodChange: (p) => setState(() => _period = p),
          ),
          _ByHostTab(hosts: _hostCommissions),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final double totalCommission, totalHostEarnings;
  final List<FlSpot> commissionData;
  final String period;
  final List<Map<String, String>> periods;
  final Function(String) onPeriodChange;

  const _OverviewTab({
    required this.totalCommission,
    required this.totalHostEarnings,
    required this.commissionData,
    required this.period,
    required this.periods,
    required this.onPeriodChange,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Summary card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.pkGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Text(
                'Total Commission Earned',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Text(
                '\$${totalCommission.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins',
                ),
              ),
              const Text(
                'USD',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CommStat(
                    'Host Earnings',
                    '\$${totalHostEarnings.toStringAsFixed(0)}',
                  ),
                  const _CommStat('Commission Rate', '15%'),
                  _CommStat(
                    'Active Hosts',
                    '${MockData.users.where((u) => u.isOnline).length}',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Period selector
        Row(
          children: periods.map((p) {
            final sel = period == p['id'];
            return GestureDetector(
              onTap: () => onPeriodChange(p['id']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: sel ? AppColors.pkBlue : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: sel ? Colors.transparent : AppColors.border,
                  ),
                ),
                child: Text(
                  p['label']!,
                  style: TextStyle(
                    color: sel ? Colors.white : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        // Chart
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Monthly Commission',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 140,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) =>
                          const FlLine(color: AppColors.border, strokeWidth: 1),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, _) {
                            const months = [
                              'J',
                              'F',
                              'M',
                              'A',
                              'M',
                              'J',
                              'J',
                              'A',
                              'S',
                              'O',
                              'N',
                              'D',
                            ];
                            final i = v.toInt();
                            if (i < 0 || i >= months.length) {
                              return const SizedBox();
                            }
                            return Text(
                              months[i],
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: 9,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: commissionData,
                        isCurved: true,
                        color: AppColors.pkBlue,
                        barWidth: 2.5,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.pkBlue.withValues(alpha: 0.1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CommStat extends StatelessWidget {
  final String label, value;
  const _CommStat(this.label, this.value);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins',
            ),
          ),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 9)),
        ],
      );
}

class _ByHostTab extends StatelessWidget {
  final List<_HostCommission> hosts;
  const _ByHostTab({required this.hosts});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: hosts.length,
      itemBuilder: (_, i) {
        final host = hosts[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: NetworkImage(host.user.avatar),
                    onBackgroundImageError: (_, __) {},
                  ),
                  if (host.isActive)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.online,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.background,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      host.user.displayName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${host.streams} streams · \$${host.earnings.toStringAsFixed(0)} earned',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${host.commission.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const Text(
                    'commission',
                    style: TextStyle(color: AppColors.grey, fontSize: 9),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HostCommission {
  final UserModel user;
  final double earnings, commission;
  final int streams;
  final bool isActive;
  const _HostCommission({
    required this.user,
    required this.earnings,
    required this.commission,
    required this.streams,
    required this.isActive,
  });
}
