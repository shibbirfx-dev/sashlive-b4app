import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Profile Visitors Screen --------------------------------------------------
class ProfileVisitorsScreen extends StatefulWidget {
  const ProfileVisitorsScreen({super.key});
  @override
  State<ProfileVisitorsScreen> createState() => _ProfileVisitorsScreenState();
}

class _ProfileVisitorsScreenState extends State<ProfileVisitorsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  static final _recentVisitors = [
    _Visitor(
        user: MockData.users[1],
        visitedAt: DateTime.now().subtract(const Duration(minutes: 5)),
        isNew: true,),
    _Visitor(
        user: MockData.users[2],
        visitedAt: DateTime.now().subtract(const Duration(minutes: 23)),
        isNew: true,),
    _Visitor(
        user: MockData.users[3],
        visitedAt: DateTime.now().subtract(const Duration(hours: 1)),
        isNew: true,),
    _Visitor(
        user: MockData.users[4],
        visitedAt: DateTime.now().subtract(const Duration(hours: 3)),
        isNew: false,),
    _Visitor(
        user: MockData.users[0],
        visitedAt: DateTime.now().subtract(const Duration(hours: 5)),
        isNew: false,),
    _Visitor(
        user: MockData.users[1],
        visitedAt: DateTime.now().subtract(const Duration(hours: 8)),
        isNew: false,),
    _Visitor(
        user: MockData.users[2],
        visitedAt: DateTime.now().subtract(const Duration(days: 1)),
        isNew: false,),
    _Visitor(
        user: MockData.users[3],
        visitedAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        isNew: false,),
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
    final newCount = _recentVisitors.where((v) => v.isNew).length;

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
        title: Row(children: [
          const Text('?? Profile Visitors',
              style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',),),
          if (newCount > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(10),),
              child: Text('$newCount new',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,),),
            ),
          ],
        ],),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [Tab(text: 'Recent'), Tab(text: 'Stats')],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _VisitorsTab(visitors: _recentVisitors),
          const _StatsTab(totalVisitors: 1240, todayVisitors: 89, weekVisitors: 456),
        ],
      ),
    );
  }
}

class _VisitorsTab extends StatelessWidget {
  final List<_Visitor> visitors;
  const _VisitorsTab({required this.visitors});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: visitors.length,
      itemBuilder: (_, i) {
        final v = visitors[i];
        return GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.userProfile,
              arguments: {'userId': v.user.uid},),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: v.isNew
                  ? AppColors.primary.withValues(alpha: 0.05)
                  : AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: v.isNew
                      ? AppColors.primary.withValues(alpha: 0.25)
                      : AppColors.border,),
            ),
            child: Row(children: [
              Stack(children: [
                CircleAvatar(
                    radius: 24, backgroundImage: NetworkImage(v.user.avatar),),
                if (v.user.isOnline)
                  Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                            color: AppColors.online,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.background, width: 2,),),
                      ),),
              ],),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text(v.user.displayName,
                            style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,),),
                        if (v.isNew) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1,),
                            decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(6),),
                            child: const Text('NEW',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,),),
                          ),
                        ],
                      ],),
                      Row(children: [
                        Text('Lv.${v.user.level}',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11,),),
                        const Text(' · ',
                            style:
                                TextStyle(color: AppColors.grey, fontSize: 11),),
                        Text(_timeAgo(v.visitedAt),
                            style: const TextStyle(
                                color: AppColors.grey, fontSize: 11,),),
                      ],),
                    ],),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Get.snackbar('? Following!',
                      'You are now following ${v.user.displayName}',
                      backgroundColor: AppColors.success.withValues(alpha: 0.9),
                      colorText: Colors.white,
                      duration: const Duration(seconds: 2),);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),),
                  child: const Text('Follow',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,),),
                ),
              ),
            ],),
          ),
        );
      },
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _StatsTab extends StatelessWidget {
  final int totalVisitors, todayVisitors, weekVisitors;
  const _StatsTab(
      {required this.totalVisitors,
      required this.todayVisitors,
      required this.weekVisitors,});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Stats grid
        Row(children: [
          Expanded(
              child: _StatCard('Today', '$todayVisitors', Icons.today_rounded,
                  AppColors.primary,),),
          const SizedBox(width: 10),
          Expanded(
              child: _StatCard('This Week', '$weekVisitors',
                  Icons.date_range_rounded, AppColors.secondary,),),
          const SizedBox(width: 10),
          Expanded(
              child: _StatCard('Total', _fmt(totalVisitors),
                  Icons.people_rounded, AppColors.info,),),
        ],),
        const SizedBox(height: 16),
        // VIP unlock banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF1A0533), Color(0xFF2D0B5A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.workspace_premium_rounded,
                  color: AppColors.coinGold, size: 20,),
              SizedBox(width: 8),
              Text('VIP Feature',
                  style: TextStyle(
                      color: AppColors.coinGold,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,),),
            ],),
            const SizedBox(height: 8),
            const Text(
                'Upgrade to VIP to see exactly who visited your profile, including anonymous visitors!',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 12, height: 1.4,),),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.vip),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(10),),
                child: const Text('Upgrade to VIP',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,),),
              ),
            ),
          ],),
        ),
        const SizedBox(height: 16),
        // Visitor demographics
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),),
          child:
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Visitor Demographics',
                style: TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,),),
            SizedBox(height: 12),
            _DemoBar('From Live Streams', 0.45, AppColors.liveRed),
            _DemoBar('From Search', 0.28, AppColors.primary),
            _DemoBar('From Posts', 0.15, AppColors.secondary),
            _DemoBar('From Recommendations', 0.12, AppColors.info),
          ],),
        ),
      ],
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins',),),
          Text(label,
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 10),
              textAlign: TextAlign.center,),
        ],),
      );
}

class _DemoBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _DemoBar(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12,),),
            Text('${(value * 100).toInt()}%',
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.w700,),),
          ],),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
                value: value,
                minHeight: 6,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(color),),
          ),
        ],),
      );
}

class _Visitor {
  final UserModel user;
  final DateTime visitedAt;
  final bool isNew;
  const _Visitor(
      {required this.user, required this.visitedAt, required this.isNew,});
}

