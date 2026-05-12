import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Live Recap / Post-Stream Analytics Screen --------------------------------
class LiveRecapScreen extends StatefulWidget {
  const LiveRecapScreen({super.key});
  @override
  State<LiveRecapScreen> createState() => _LiveRecapScreenState();
}

class _LiveRecapScreenState extends State<LiveRecapScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Mock recap data
  static const _duration = Duration(hours: 1, minutes: 34, seconds: 22);
  static const _peakViewers = 3420;
  static const _totalViewers = 8900;
  static const _newFollowers = 234;
  static const _giftsReceived = 45000;
  static const _diamondsEarned = 31500;
  static const _likesCount = 18900;
  static const _commentsCount = 4560;
  static const _sharesCount = 890;

  static final _viewerData = [
    const FlSpot(0, 120),
    const FlSpot(5, 450),
    const FlSpot(10, 890),
    const FlSpot(15, 1200),
    const FlSpot(20, 2100),
    const FlSpot(25, 3420),
    const FlSpot(30, 2800),
    const FlSpot(35, 2100),
    const FlSpot(40, 1800),
    const FlSpot(45, 1600),
    const FlSpot(50, 1400),
    const FlSpot(55, 1200),
    const FlSpot(60, 1000),
    const FlSpot(65, 900),
    const FlSpot(70, 850),
    const FlSpot(75, 800),
    const FlSpot(80, 750),
    const FlSpot(85, 700),
    const FlSpot(90, 650),
    const FlSpot(94, 600),
  ];

  static final _giftData = [
    const FlSpot(0, 0),
    const FlSpot(10, 2000),
    const FlSpot(20, 8000),
    const FlSpot(30, 15000),
    const FlSpot(40, 22000),
    const FlSpot(50, 28000),
    const FlSpot(60, 33000),
    const FlSpot(70, 38000),
    const FlSpot(80, 42000),
    const FlSpot(90, 44000),
    const FlSpot(94, 45000),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  String _fmtDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    if (h > 0) return '${h}h ${m}m ${s}s';
    return '${m}m ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.background,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(
                Icons.arrow_back_ios_rounded,
                color: AppColors.white,
              ),
              onPressed: () => Get.back(),
            ),
            actions: [
              IconButton(
                tooltip: 'Share',
                icon: const Icon(Icons.share_rounded, color: AppColors.white),
                onPressed: () => Get.snackbar(
                  '?? Sharing...',
                  'Sharing your stream recap',
                  backgroundColor: AppColors.info,
                  colorText: Colors.white,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _RecapHeader(
                duration: _fmtDuration(_duration),
                peakViewers: _peakViewers,
                giftsReceived: _giftsReceived,
                newFollowers: _newFollowers,
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Viewers'),
                Tab(text: 'Gifts'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _OverviewTab(
              duration: _fmtDuration(_duration),
              totalViewers: _totalViewers,
              peakViewers: _peakViewers,
              newFollowers: _newFollowers,
              giftsReceived: _giftsReceived,
              diamondsEarned: _diamondsEarned,
              likesCount: _likesCount,
              commentsCount: _commentsCount,
              sharesCount: _sharesCount,
            ),
            _ViewersTab(
              data: _viewerData,
              peak: _peakViewers,
              total: _totalViewers,
            ),
            _GiftsTab(
              data: _giftData,
              total: _giftsReceived,
              diamonds: _diamondsEarned,
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        decoration: const BoxDecoration(
          color: AppColors.navBar,
          border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.goLive),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: AppColors.liveGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text(
                      '?? Go Live Again',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.liveReplay),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.replay_rounded,
                        color: AppColors.white, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Replay',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecapHeader extends StatelessWidget {
  final String duration;
  final int peakViewers;
  final int giftsReceived;
  final int newFollowers;
  const _RecapHeader({
    required this.duration,
    required this.peakViewers,
    required this.giftsReceived,
    required this.newFollowers,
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
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 56,
        20,
        16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('🎬', style: TextStyle(fontSize: 28)),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Stream Recap',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  Text(
                    'Great stream! Here\'s how you did',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _RecapStat('Duration', duration, AppColors.primary),
              const SizedBox(width: 12),
              _RecapStat('Peak Viewers', _fmt(peakViewers), AppColors.info),
              const SizedBox(width: 12),
              _RecapStat('New Followers', '+$newFollowers', AppColors.success),
            ],
          ),
        ],
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _RecapStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _RecapStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Poppins',
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 9,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}

class _OverviewTab extends StatelessWidget {
  final String duration;
  final int totalViewers,
      peakViewers,
      newFollowers,
      giftsReceived,
      diamondsEarned,
      likesCount,
      commentsCount,
      sharesCount;
  const _OverviewTab({
    required this.duration,
    required this.totalViewers,
    required this.peakViewers,
    required this.newFollowers,
    required this.giftsReceived,
    required this.diamondsEarned,
    required this.likesCount,
    required this.commentsCount,
    required this.sharesCount,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Earnings card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '?? Earnings',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child:
                        _EarnStat('Gifts Received', _fmt(giftsReceived), '??'),
                  ),
                  Expanded(
                    child: _EarnStat(
                        'Diamonds Earned', _fmt(diamondsEarned), '??'),
                  ),
                  Expanded(
                    child: _EarnStat(
                      'USD Equivalent',
                      '\$${(diamondsEarned / 10000).toStringAsFixed(2)}',
                      '??',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Engagement
        const _SectionTitle('Engagement'),
        const SizedBox(height: 8),
        _MetricGrid(
          metrics: [
            _Metric(
              'Total Viewers',
              _fmt(totalViewers),
              Icons.people_rounded,
              AppColors.primary,
            ),
            _Metric(
              'Peak Viewers',
              _fmt(peakViewers),
              Icons.trending_up_rounded,
              AppColors.info,
            ),
            _Metric(
              'New Followers',
              '+$newFollowers',
              Icons.person_add_rounded,
              AppColors.success,
            ),
            _Metric(
              'Likes',
              _fmt(likesCount),
              Icons.favorite_rounded,
              AppColors.error,
            ),
            _Metric(
              'Comments',
              _fmt(commentsCount),
              Icons.chat_bubble_rounded,
              AppColors.secondary,
            ),
            _Metric(
              'Shares',
              _fmt(sharesCount),
              Icons.share_rounded,
              AppColors.warning,
            ),
          ],
        ),
        const SizedBox(height: 14),
        // Top gifters
        const _SectionTitle('Top Gifters'),
        const SizedBox(height: 8),
        ...MockData.users.take(3).toList().asMap().entries.map((e) {
          final rank = e.key + 1;
          final user = e.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: rank == 1
                  ? AppColors.coinGold.withValues(alpha: 0.08)
                  : AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: rank == 1
                    ? AppColors.coinGold.withValues(alpha: 0.3)
                    : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Text(
                  rank == 1
                      ? '??'
                      : rank == 2
                          ? '??'
                          : '??',
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  radius: 16,
                  backgroundImage: NetworkImage(user.avatar),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    user.displayName,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: AppColors.coinGold,
                      size: 13,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      _fmt(user.totalGiftsSent),
                      style: const TextStyle(
                        color: AppColors.coinGold,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _EarnStat extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;
  const _EarnStat(this.label, this.value, this.emoji);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins',
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 9,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
}

class _ViewersTab extends StatelessWidget {
  final List<FlSpot> data;
  final int peak;
  final int total;
  const _ViewersTab({
    required this.data,
    required this.peak,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        _ChartCard(
          title: 'Viewer Count Over Time',
          data: data,
          color: AppColors.primary,
          yLabel: 'Viewers',
        ),
        const SizedBox(height: 14),
        const _SectionTitle('Viewer Insights'),
        const SizedBox(height: 8),
        _MetricGrid(
          metrics: [
            _Metric(
              'Total Unique',
              _fmt(total),
              Icons.people_rounded,
              AppColors.primary,
            ),
            _Metric(
              'Peak Concurrent',
              _fmt(peak),
              Icons.trending_up_rounded,
              AppColors.info,
            ),
            const _Metric(
              'Avg Watch Time',
              '12m 34s',
              Icons.timer_rounded,
              AppColors.success,
            ),
            const _Metric(
              'Return Viewers',
              '34%',
              Icons.replay_rounded,
              AppColors.secondary,
            ),
          ],
        ),
      ],
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _GiftsTab extends StatelessWidget {
  final List<FlSpot> data;
  final int total;
  final int diamonds;
  const _GiftsTab({
    required this.data,
    required this.total,
    required this.diamonds,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        _ChartCard(
          title: 'Cumulative Gifts Over Time',
          data: data,
          color: AppColors.coinGold,
          yLabel: 'Coins',
        ),
        const SizedBox(height: 14),
        const _SectionTitle('Gift Breakdown'),
        const SizedBox(height: 8),
        _MetricGrid(
          metrics: [
            _Metric(
              'Total Coins',
              _fmt(total),
              Icons.monetization_on_rounded,
              AppColors.coinGold,
            ),
            _Metric(
              'Diamonds Earned',
              _fmt(diamonds),
              Icons.diamond_rounded,
              AppColors.diamondBlue,
            ),
            _Metric(
              'USD Value',
              '\$${(diamonds / 10000).toStringAsFixed(2)}',
              Icons.attach_money_rounded,
              AppColors.success,
            ),
            const _Metric(
              'Gift Events',
              '234',
              Icons.card_giftcard_rounded,
              AppColors.giftPink,
            ),
          ],
        ),
      ],
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Shared Widgets -----------------------------------------------------------
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      );
}

class _Metric {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _Metric(this.label, this.value, this.icon, this.color);
}

class _MetricGrid extends StatelessWidget {
  final List<_Metric> metrics;
  const _MetricGrid({required this.metrics});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 1.2,
      children: metrics
          .map(
            (m) => Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: m.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: m.color.withValues(alpha: 0.2)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(m.icon, color: m.color, size: 18),
                  const SizedBox(height: 4),
                  Text(
                    m.value,
                    style: TextStyle(
                      color: m.color,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  Text(
                    m.label,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 9,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final List<FlSpot> data;
  final Color color;
  final String yLabel;
  const _ChartCard({
    required this.title,
    required this.data,
    required this.color,
    required this.yLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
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
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) => Text(
                        '${v.toInt()}m',
                        style:
                            const TextStyle(color: AppColors.grey, fontSize: 9),
                      ),
                      interval: 20,
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: data,
                    isCurved: true,
                    color: color,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
