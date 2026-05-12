import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/events_controller.dart';

class EventsScreen extends GetView<EventsController> {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: RefreshIndicator(
          onRefresh: () => controller.refreshEvents(),
          color: AppColors.primary,
          child: NestedScrollView(
            headerSliverBuilder: (_, __) => [
              _buildAppBar(),
              SliverToBoxAdapter(child: Obx(() => _buildFeaturedBanner())),
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(),
              ),
            ],
            body: Obx(() {
              if (controller.isLoading.value && controller.activeEvents.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primary));
              }
              return TabBarView(
                children: [
                  _EventList(events: controller.activeEvents, type: 'active'),
                  _EventList(events: controller.upcomingEvents, type: 'upcoming'),
                  _EventList(events: controller.pastEvents, type: 'past'),
                ],
              );
            }),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Get.toNamed(AppRoutes.createEvent),
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text('Create Event', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 80,
      floating: false,
      pinned: true,
      centerTitle: false,
      backgroundColor: AppColors.background,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
        title: const Text('🎉 Events', style: TextStyle(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF1A0A2E), AppColors.background], begin: Alignment.topCenter, end: Alignment.bottomCenter),
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => Get.toNamed(AppRoutes.eventLeaderboard),
          icon: const Icon(Icons.leaderboard_rounded, color: AppColors.primary),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildFeaturedBanner() {
    if (controller.activeEvents.isEmpty) return const SizedBox.shrink();
    final featured = controller.activeEvents.first;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: GestureDetector(
        onTap: () => Get.toNamed(AppRoutes.eventDetail, arguments: featured['id']),
        child: Container(
          height: 180,
          decoration: BoxDecoration(
            gradient: _getGradient(featured['type'] ?? ''),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.2), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20, top: -20,
                child: Text(_getEmoji(featured['type'] ?? ''), style: const TextStyle(fontSize: 140, height: 1)),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(20)),
                      child: const Text('🔥 FEATURED', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
                    ),
                    const SizedBox(height: 12),
                    Text(featured['title'] ?? 'Elite Event', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
                    Text(featured['prize'] ?? 'Premium Prizes', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Row(
                      children: [
                        _CountdownChip(endTime: featured['endDate'] as DateTime?),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                          child: const Text('Join Now', style: TextStyle(color: Color(0xFF1A0A2E), fontSize: 13, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  LinearGradient _getGradient(String type) {
    if (type == 'pk_battle') return AppColors.pkGradient;
    if (type == 'gifting') return AppColors.goldGradient;
    return AppColors.primaryGradient;
  }

  String _getEmoji(String type) {
    if (type == 'pk_battle') return '⚔️';
    if (type == 'gifting') return '⭐';
    return '🎁';
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.background,
      child: const TabBar(
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.grey,
        labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        tabs: [Tab(text: 'Active'), Tab(text: 'Upcoming'), Tab(text: 'Past')],
      ),
    );
  }
  @override double get maxExtent => 48;
  @override double get minExtent => 48;
  @override bool shouldRebuild(covariant _TabBarDelegate oldDelegate) => false;
}

class _EventList extends StatelessWidget {
  final List<Map<String, dynamic>> events;
  final String type;
  const _EventList({required this.events, required this.type});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Empty', style: TextStyle(fontSize: 48)),
            SizedBox(height: 12),
            Text('No events in this category', style: TextStyle(color: AppColors.grey, fontSize: 14)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: events.length,
      itemBuilder: (_, i) => _EventCard(event: events[i], type: type),
    );
  }
}

class _EventCard extends StatelessWidget {
  final Map<String, dynamic> event;
  final String type;
  const _EventCard({required this.event, required this.type});

  @override
  Widget build(BuildContext context) {
    final gradient = _getGradient(event['type'] ?? '');
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.eventDetail, arguments: event['id']),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
        child: Column(
          children: [
            Container(
              height: 110,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: gradient, borderRadius: const BorderRadius.vertical(top: Radius.circular(19))),
              child: Stack(
                children: [
                  Positioned(right: 0, child: Text(_getEmoji(event['type'] ?? ''), style: const TextStyle(fontSize: 60))),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(event['title'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.people_rounded, color: Colors.white70, size: 14),
                          const SizedBox(width: 6),
                          Text('${event['participants'] ?? 0} joined', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event['description'] ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _StatItem(icon: '💎', value: event['prize'] ?? '', label: 'Rewards'),
                      const SizedBox(width: 8),
                      _StatItem(icon: '⏳', value: type == 'active' ? 'Ending soon' : (type == 'upcoming' ? 'Coming' : 'Ended'), label: 'Status'),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GradientButton(
                          text: type == 'active' ? (event['isJoined'] == true ? 'OPEN' : 'JOIN') : (type == 'upcoming' ? 'REMIND' : 'VIEW'),
                          onPressed: () => Get.toNamed(AppRoutes.eventDetail, arguments: event['id']),
                          height: 38,
                          gradient: type == 'active' && event['isJoined'] != true ? gradient : null,
                          color: type == 'active' && event['isJoined'] == true ? Colors.green : AppColors.surface,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  LinearGradient _getGradient(String type) {
    if (type == 'pk_battle') return AppColors.pkGradient;
    if (type == 'gifting') return AppColors.goldGradient;
    return AppColors.primaryGradient;
  }

  String _getEmoji(String type) {
    if (type == 'pk_battle') return '⚔️';
    if (type == 'gifting') return '⭐';
    return '🎁';
  }
}

class _StatItem extends StatelessWidget {
  final String icon, value, label;
  const _StatItem({required this.icon, required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [Text(icon, style: const TextStyle(fontSize: 10)), const SizedBox(width: 4), Text(value, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, fontFamily: 'Poppins'), maxLines: 1, overflow: TextOverflow.ellipsis)]),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 8)),
      ],
    ),
  );
}

class _CountdownChip extends StatefulWidget {
  final DateTime? endTime;
  const _CountdownChip({this.endTime});
  @override
  State<_CountdownChip> createState() => _CountdownChipState();
}

class _CountdownChipState extends State<_CountdownChip> {
  late Timer _timer;
  String _timeLeft = '';

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  void _updateTime() {
    if (widget.endTime == null) return;
    final diff = widget.endTime!.difference(DateTime.now());
    if (diff.isNegative) {
      if (mounted) setState(() => _timeLeft = 'Ended');
      return;
    }
    if (mounted) {
      setState(() => _timeLeft = '${diff.inDays}d ${diff.inHours % 24}h ${diff.inMinutes % 60}m');
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(_timeLeft, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
