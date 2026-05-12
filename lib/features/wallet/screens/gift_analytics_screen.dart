import 'package:flutter/material.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Gift Analytics Screen ? SashLive-style gift sending/receiving stats
class GiftAnalyticsScreen extends StatefulWidget {
  const GiftAnalyticsScreen({super.key});
  @override
  State<GiftAnalyticsScreen> createState() => _GiftAnalyticsScreenState();
}

class _GiftAnalyticsScreenState extends State<GiftAnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _period = 'week';

  static const _periods = ['Today', 'Week', 'Month', 'All Time'];
  static const _periodKeys = ['today', 'week', 'month', 'all'];

  // Mock gift data
  static final _giftsReceived = [
    {
      'gift': 'Universe 🌌',
      'from': 'Luna Star',
      'coins': 50000,
      'time': '2h ago',
      'avatar': 'https://i.pravatar.cc/150?img=5',
    },
    {
      'gift': 'Galaxy ?',
      'from': 'Alex Gamer',
      'coins': 10000,
      'time': '3h ago',
      'avatar': 'https://i.pravatar.cc/150?img=8',
    },
    {
      'gift': 'Castle 🏰',
      'from': 'Sofia',
      'coins': 5000,
      'time': '5h ago',
      'avatar': 'https://i.pravatar.cc/150?img=9',
    },
    {
      'gift': 'Yacht 🛥️',
      'from': 'Kai 🌟',
      'coins': 1000,
      'time': '1d ago',
      'avatar': 'https://i.pravatar.cc/150?img=12',
    },
    {
      'gift': 'Sports Car 🚗',
      'from': 'Luna Star',
      'coins': 500,
      'time': '1d ago',
      'avatar': 'https://i.pravatar.cc/150?img=5',
    },
    {
      'gift': 'Diamond Ring 💍',
      'from': 'Alex Gamer',
      'coins': 100,
      'time': '2d ago',
      'avatar': 'https://i.pravatar.cc/150?img=8',
    },
  ];

  static final _giftsSent = [
    {
      'gift': 'Rose 🌹',
      'to': 'Sofia',
      'coins': 1,
      'time': '1h ago',
      'avatar': 'https://i.pravatar.cc/150?img=9',
    },
    {
      'gift': 'Heart 💖',
      'to': 'Kai 🌟',
      'coins': 5,
      'time': '2h ago',
      'avatar': 'https://i.pravatar.cc/150?img=12',
    },
    {
      'gift': 'Teddy Bear 🧸',
      'to': 'Luna Star',
      'coins': 50,
      'time': '4h ago',
      'avatar': 'https://i.pravatar.cc/150?img=5',
    },
    {
      'gift': 'Diamond Ring 💍',
      'to': 'Alex Gamer',
      'coins': 100,
      'time': '1d ago',
      'avatar': 'https://i.pravatar.cc/150?img=8',
    },
  ];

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
        title: const Text('Gift Analytics'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Stats summary
          _buildStatsSummary(),
          // Period selector
          _buildPeriodSelector(),
          // Tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700),
              tabs: [
                Tab(text: '🎁 Received (${_giftsReceived.length})'),
                Tab(text: '💝 Sent (${_giftsSent.length})'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildGiftList(_giftsReceived, received: true),
                _buildGiftList(_giftsSent, received: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary() {
    final user = MockData.currentUser;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            'Received',
            _fmt(user.totalGiftsReceived),
            '🎁',
            AppColors.primary,
          ),
          Container(width: 1, height: 40, color: AppColors.border),
          _StatItem(
            'Sent',
            _fmt(user.totalGiftsSent),
            '💝',
            AppColors.giftPink,
          ),
          Container(width: 1, height: 40, color: AppColors.border),
          _StatItem(
            'Value',
            '${_fmt(user.totalGiftsReceived * 10)} 🪙',
            '🪙',
            AppColors.coinGold,
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _periods.length,
        itemBuilder: (_, i) {
          final sel = _period == _periodKeys[i];
          return GestureDetector(
            onTap: () => setState(() => _period = _periodKeys[i]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                gradient: sel ? AppColors.primaryGradient : null,
                color: sel ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: sel ? Colors.transparent : AppColors.border,
                ),
              ),
              child: Text(
                _periods[i],
                style: TextStyle(
                  color: sel ? Colors.white : AppColors.grey,
                  fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                  fontSize: 12,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGiftList(
    List<Map<String, dynamic>> gifts, {
    required bool received,
  }) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: gifts.length,
      itemBuilder: (_, i) {
        final g = gifts[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              // Avatar
              ClipOval(
                child: Image.network(
                  g['avatar'] as String,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 40,
                    height: 40,
                    color: AppColors.card,
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g['gift'] as String,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      received ? 'From: ${g['from']}' : 'To: ${g['to']}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              // Coins + time
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Icon(
                        received
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded,
                        color: received ? AppColors.success : AppColors.error,
                        size: 12,
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.monetization_on,
                        color: AppColors.coinGold,
                        size: 12,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        _fmt(g['coins'] as int),
                        style: const TextStyle(
                          color: AppColors.coinGold,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    g['time'] as String,
                    style: const TextStyle(color: AppColors.grey, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;
  final Color color;

  const _StatItem(this.label, this.value, this.emoji, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.grey, fontSize: 10),
        ),
      ],
    );
  }
}
