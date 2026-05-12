import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Subscription Management Screen ------------------------------------------
class SubscriptionManagementScreen extends StatefulWidget {
  const SubscriptionManagementScreen({super.key});
  @override
  State<SubscriptionManagementScreen> createState() =>
      _SubscriptionManagementScreenState();
}

class _SubscriptionManagementScreenState
    extends State<SubscriptionManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Mock active subscriptions
  final _mySubscriptions = [
    _Sub(
      id: 's1',
      hostName: 'Luna Star',
      hostAvatar: 'https://i.pravatar.cc/150?img=5',
      tier: 'Super Fan',
      tierColor: const Color(0xFF2575FC),
      price: 299,
      renewsAt: DateTime.now().add(const Duration(days: 18)),
      isActive: true,
    ),
    _Sub(
      id: 's2',
      hostName: 'Sofia',
      hostAvatar: 'https://i.pravatar.cc/150?img=9',
      tier: 'Fan',
      tierColor: const Color(0xFF9E9E9E),
      price: 99,
      renewsAt: DateTime.now().add(const Duration(days: 7)),
      isActive: true,
    ),
  ];

  // Mock subscribers to my channel
  final _mySubscribers = MockData.users.take(4).toList();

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
        title: const Text('?? Subscriptions',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',),),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [
            Tab(text: 'My Subscriptions'),
            Tab(text: 'My Subscribers'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _MySubsTab(
            subscriptions: _mySubscriptions,
            onCancel: (id) {
              setState(() => _mySubscriptions.removeWhere((s) => s.id == id));
              Get.snackbar('Cancelled', 'Subscription cancelled successfully',
                  backgroundColor: AppColors.warning, colorText: Colors.white,);
            },
          ),
          _MySubscribersTab(subscribers: _mySubscribers),
        ],
      ),
    );
  }
}

class _MySubsTab extends StatelessWidget {
  final List<_Sub> subscriptions;
  final Function(String) onCancel;
  const _MySubsTab({required this.subscriptions, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    if (subscriptions.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('📋', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 12),
          const Text('No active subscriptions',
              style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,),),
          const SizedBox(height: 8),
          const Text('Subscribe to your favorite hosts for exclusive perks',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.liveList),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(24),),
              child: const Text('Discover Hosts',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700,),),
            ),
          ),
        ],),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        // Summary card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(children: [
            const Icon(Icons.subscriptions_rounded,
                color: AppColors.primary, size: 24,),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Active Subscriptions',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 11,),),
                    Text('${subscriptions.length} subscriptions',
                        style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,),),
                  ],),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('Monthly Total',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 10),),
              Row(children: [
                const Icon(Icons.monetization_on_rounded,
                    color: AppColors.coinGold, size: 14,),
                const SizedBox(width: 3),
                Text(
                  '${subscriptions.fold(0, (s, sub) => s + sub.price)}',
                  style: const TextStyle(
                      color: AppColors.coinGold,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins',),
                ),
              ],),
            ],),
          ],),
        ),
        const SizedBox(height: 14),
        ...subscriptions.map((sub) => _SubCard(sub: sub, onCancel: onCancel)),
      ],
    );
  }
}

class _SubCard extends StatelessWidget {
  final _Sub sub;
  final Function(String) onCancel;
  const _SubCard({required this.sub, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final daysLeft = sub.renewsAt.difference(DateTime.now()).inDays;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: [
        Row(children: [
          CircleAvatar(
              radius: 24, backgroundImage: NetworkImage(sub.hostAvatar),),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(sub.hostName,
                  style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,),),
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: sub.tierColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border:
                        Border.all(color: sub.tierColor.withValues(alpha: 0.4)),
                  ),
                  child: Text(sub.tier,
                      style: TextStyle(
                          color: sub.tierColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,),),
                ),
                const SizedBox(width: 6),
                Row(children: [
                  const Icon(Icons.monetization_on_rounded,
                      color: AppColors.coinGold, size: 11,),
                  const SizedBox(width: 2),
                  Text('${sub.price}/mo',
                      style: const TextStyle(
                          color: AppColors.coinGold, fontSize: 11,),),
                ],),
              ],),
            ],),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: sub.isActive
                  ? AppColors.success.withValues(alpha: 0.12)
                  : AppColors.error.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(sub.isActive ? 'Active' : 'Expired',
                style: TextStyle(
                    color: sub.isActive ? AppColors.success : AppColors.error,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,),),
          ),
        ],),
        const SizedBox(height: 10),
        const Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.autorenew_rounded, color: AppColors.grey, size: 14),
          const SizedBox(width: 4),
          Text(
            'Renews in $daysLeft days · ${sub.renewsAt.day}/${sub.renewsAt.month}/${sub.renewsAt.year}',
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _showCancelDialog(context),
            child: const Text('Cancel',
                style: TextStyle(
                    color: AppColors.error,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,),),
          ),
        ],),
      ],),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Cancel Subscription',
            style: TextStyle(color: AppColors.white),),
        content: Text(
            'Cancel your ${sub.tier} subscription to ${sub.hostName}? You\'ll lose access to exclusive perks.',
            style: const TextStyle(color: AppColors.textSecondary),),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Keep')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              onCancel(sub.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Cancel Sub'),
          ),
        ],
      ),
    );
  }
}

class _MySubscribersTab extends StatelessWidget {
  final List<UserModel> subscribers;
  const _MySubscribersTab({required this.subscribers});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(children: [
            const Text('👥', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${subscribers.length} Subscribers',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',),),
              const Text('People subscribed to your channel',
                  style: TextStyle(color: Colors.white70, fontSize: 12),),
            ],),
          ],),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.subscription),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(children: [
              Icon(Icons.settings_rounded, color: AppColors.primary, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Manage Subscription Tiers',
                          style: TextStyle(
                              color: AppColors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,),),
                      Text('Set prices and benefits for your subscribers',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 11,),),
                    ],),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.grey, size: 18,),
            ],),
          ),
        ),
        const SizedBox(height: 12),
        ...subscribers.map((u) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),),
              child: Row(children: [
                CircleAvatar(
                    radius: 20, backgroundImage: NetworkImage(u.avatar),),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(u.displayName,
                            style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,),),
                        Text(
                            'Lv.${u.level} · ${u.isOnline ? "Online" : "Offline"}',
                            style: TextStyle(
                                color: u.isOnline
                                    ? AppColors.online
                                    : AppColors.grey,
                                fontSize: 11,),),
                      ],),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Fan',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,),),
                ),
              ],),
            ),),
      ],
    );
  }
}

class _Sub {
  final String id, hostName, hostAvatar, tier;
  final Color tierColor;
  final int price;
  final DateTime renewsAt;
  final bool isActive;
  const _Sub({
    required this.id,
    required this.hostName,
    required this.hostAvatar,
    required this.tier,
    required this.tierColor,
    required this.price,
    required this.renewsAt,
    required this.isActive,
  });
}

