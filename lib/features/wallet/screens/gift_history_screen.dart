import 'package:flutter/material.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import 'package:timeago/timeago.dart' as timeago;

class GiftHistoryScreen extends StatefulWidget {
  const GiftHistoryScreen({super.key});

  @override
  State<GiftHistoryScreen> createState() => _GiftHistoryScreenState();
}

class _GiftHistoryScreenState extends State<GiftHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _received = [
    {
      'from': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'gift': 'Diamond Ring 💍',
      'coins': 100,
      'time': DateTime.now().subtract(const Duration(hours: 1)),
    },
    {
      'from': 'Alex Gamer',
      'avatar': 'https://i.pravatar.cc/150?img=8',
      'gift': 'Sports Car 🚗',
      'coins': 500,
      'time': DateTime.now().subtract(const Duration(hours: 3)),
    },
    {
      'from': 'Sofia',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'gift': 'Rose 🌹',
      'coins': 1,
      'time': DateTime.now().subtract(const Duration(days: 1)),
    },
    {
      'from': 'Kai 🌟',
      'avatar': 'https://i.pravatar.cc/150?img=12',
      'gift': 'Heart 💖',
      'coins': 5,
      'time': DateTime.now().subtract(const Duration(days: 2)),
    },
    {
      'from': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'gift': 'Yacht 🛥️',
      'coins': 1000,
      'time': DateTime.now().subtract(const Duration(days: 3)),
    },
  ];

  final List<Map<String, dynamic>> _sent = [
    {
      'to': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'gift': 'Heart 💖',
      'coins': 5,
      'time': DateTime.now().subtract(const Duration(hours: 2)),
    },
    {
      'to': 'Sofia',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'gift': 'Kiss 💋',
      'coins': 10,
      'time': DateTime.now().subtract(const Duration(days: 1)),
    },
    {
      'to': 'Kai 🌟',
      'avatar': 'https://i.pravatar.cc/150?img=12',
      'gift': 'Teddy Bear 🧸',
      'coins': 50,
      'time': DateTime.now().subtract(const Duration(days: 2)),
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Gift History'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          tabs: const [Tab(text: '🎁 Received'), Tab(text: '💝 Sent')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _GiftList(items: _received, isReceived: true),
          _GiftList(items: _sent, isReceived: false),
        ],
      ),
    );
  }
}

class _GiftList extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final bool isReceived;
  const _GiftList({required this.items, required this.isReceived});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎁', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              isReceived ? 'No gifts received yet' : 'No gifts sent yet',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final name = (isReceived ? item['from'] : item['to']) as String;
        final avatar = item['avatar'] as String;
        final gift = item['gift'] as String;
        final coins = item['coins'] as int;
        final time = item['time'] as DateTime;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              UserAvatar(url: avatar, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 14),
                        children: [
                          TextSpan(
                            text: name,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(
                            text: isReceived ? ' sent you ' : ' received ',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          TextSpan(
                            text: gift,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeago.format(time),
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isReceived
                      ? AppColors.success.withValues(alpha: 0.15)
                      : AppColors.error.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: AppColors.coinGold,
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${isReceived ? '+' : '-'}$coins',
                      style: TextStyle(
                        color: isReceived ? AppColors.success : AppColors.error,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
