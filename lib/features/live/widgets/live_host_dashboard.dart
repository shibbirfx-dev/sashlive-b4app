import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:sashlive/core/theme/app_colors.dart';

/// Live host dashboard with real-time stats
class LiveHostDashboard extends StatelessWidget {
  final int viewers;
  final int likes;
  final int gifts;
  final int duration;
  final List<Map<String, dynamic>> recentGifts;
  final List<Map<String, dynamic>> topGifters;

  const LiveHostDashboard({
    super.key,
    required this.viewers,
    required this.likes,
    required this.gifts,
    required this.duration,
    required this.recentGifts,
    required this.topGifters,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Live Stats',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Stats cards
          Row(
            children: [
              Expanded(child: _buildStatCard('Viewers', viewers.toString(), Icons.remove_red_eye)),
              const SizedBox(width: 12),
              Expanded(child: _buildStatCard('Likes', likes.toString(), Icons.favorite)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildStatCard('Gifts', gifts.toString(), Icons.card_giftcard)),
              const SizedBox(width: 12),
              Expanded(child: _buildStatCard('Duration', _formatDuration(duration), Icons.timer)),
            ],
          ),
          const SizedBox(height: 24),
          // Chart
          const Text(
            'Viewer Trend',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      10,
                      (i) => FlSpot(i.toDouble(), (viewers * (0.5 + i * 0.05)).toDouble()),
                    ),
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Top gifters
          const Text(
            'Top Gifters',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: topGifters.length > 5 ? 5 : topGifters.length,
              itemBuilder: (context, index) {
                final gifter = topGifters[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(gifter['avatar'] as String),
                  ),
                  title: Text(
                    gifter['name'] as String,
                    style: const TextStyle(color: Colors.white),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on, color: AppColors.coinGold, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        gifter['coins'].toString(),
                        style: const TextStyle(
                          color: AppColors.coinGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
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

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}


