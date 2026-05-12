import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/models/agency_model.dart';
import '../controllers/agency_controller.dart';

class AgencyDashboardScreen extends StatefulWidget {
  const AgencyDashboardScreen({super.key});
  @override
  State<AgencyDashboardScreen> createState() => _AgencyDashboardScreenState();
}

class _AgencyDashboardScreenState extends State<AgencyDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _selectedPeriod = 0;
  final _periods = ['Today', 'This Week', 'This Month', 'All Time'];

  AgencyController get _ctrl => Get.find<AgencyController>();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _ctrl.loadAgency();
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
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Agency Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_rounded, color: Colors.white70),
            onPressed: () => _showInviteDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.people_rounded, color: Colors.white70),
            onPressed: () => Get.toNamed(AppRoutes.agencyHosts),
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.white38,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Hosts'),
            Tab(text: 'Tasks'),
          ],
        ),
      ),
      body: Obx(() {
        if (_ctrl.isLoading.value && _ctrl.agency.value == null) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        
        final agency = _ctrl.agency.value;
        if (agency == null) {
          return const Center(child: Text('Not an agent', style: TextStyle(color: Colors.white54)));
        }

        return TabBarView(
          controller: _tabCtrl,
          children: [
            _OverviewTab(
              ctrl: _ctrl,
              agency: agency,
              selectedPeriod: _selectedPeriod,
              periods: _periods,
              onPeriodChanged: (i) {
                HapticFeedback.selectionClick();
                setState(() => _selectedPeriod = i);
              },
            ),
            _HostsTab(ctrl: _ctrl),
            const _TasksTab(),
          ],
        );
      }),
    );
  }

  void _showInviteDialog() {
    final textCtrl = TextEditingController();
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Invite Host',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter username or user ID to invite them to join your agency.',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: textCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: '@username or ID',
                hintStyle: const TextStyle(color: Colors.white24),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.person_search_rounded, color: Colors.white38),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            onPressed: () {
              HapticFeedback.mediumImpact();
              Get.back();
              Get.snackbar(
                'Invitation Sent!',
                'Invite sent to ${textCtrl.text}',
                backgroundColor: AppColors.success,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Send Invite', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final AgencyController ctrl;
  final AgencyModel agency;
  final int selectedPeriod;
  final List<String> periods;
  final ValueChanged<int> onPeriodChanged;

  const _OverviewTab({
    required this.ctrl,
    required this.agency,
    required this.selectedPeriod,
    required this.periods,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => ctrl.loadAgency(),
      color: AppColors.primary,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Agency Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.pkGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.pkPurple.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.business_center_rounded, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          agency.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'Agency ID: ${agency.id}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _AgencyBadge('${ctrl.hosts.length} Hosts', AppColors.primary),
                            const SizedBox(width: 8),
                            if (agency.isVerified)
                              const _AgencyBadge('Verified ✓', AppColors.success)
                            else
                              const _AgencyBadge('Pending Review', Colors.amber),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Period Selector
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: periods.length,
                itemBuilder: (_, i) {
                  final sel = i == selectedPeriod;
                  return GestureDetector(
                    onTap: () => onPeriodChanged(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: sel ? AppColors.primaryGradient : null,
                        color: sel ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: sel ? Colors.transparent : Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                      child: Text(
                        periods[i],
                        style: TextStyle(
                          color: sel ? Colors.white : Colors.white60,
                          fontSize: 13,
                          fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Stats Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _StatCard(
                  title: 'Total Hosts',
                  value: '${ctrl.hosts.length}',
                  icon: Icons.people_rounded,
                  color: AppColors.primary,
                ),
                _StatCard(
                  title: 'Live Now',
                  value: '${ctrl.hosts.where((h) => h.isLive).length}',
                  icon: Icons.live_tv_rounded,
                  color: AppColors.liveRed,
                ),
                _StatCard(
                  title: 'Commission',
                  value: '\$${agency.totalEarnings.toStringAsFixed(0)}',
                  icon: Icons.monetization_on_rounded,
                  color: AppColors.coinGold,
                  onTap: () => Get.toNamed(AppRoutes.agencyCommission),
                ),
                _StatCard(
                  title: 'Today',
                  value: '+\$${agency.todayEarnings.toStringAsFixed(0)}',
                  icon: Icons.trending_up_rounded,
                  color: AppColors.success,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Join Requests
            if (ctrl.pendingRequests.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Join Requests',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${ctrl.pendingRequests.length} Pending',
                      style: const TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...ctrl.pendingRequests.map((r) => _RequestCard(
                request: r,
                onAccept: () {
                  HapticFeedback.mediumImpact();
                  ctrl.acceptHostRequest(r.id, r.hostId);
                },
                onDecline: () => ctrl.rejectHostRequest(r.id),
              )),
              const SizedBox(height: 24),
            ],

            // Top Performer Section
            const Text(
              'Top Performer This Week',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            if (ctrl.hosts.isNotEmpty)
              _TopPerformerCard(host: ctrl.hosts.first)
            else
              const Center(child: Text('No hosts active', style: TextStyle(color: Colors.white24))),
          ],
        ),
      ),
    );
  }
}

class _HostsTab extends StatelessWidget {
  final AgencyController ctrl;
  const _HostsTab({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hosts = ctrl.hosts;
      if (hosts.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people_outline_rounded, size: 64, color: Colors.white12),
              SizedBox(height: 16),
              Text(
                'No hosts yet.\nInvite talent to join your agency.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38),
              ),
            ],
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: hosts.length,
        itemBuilder: (_, i) => _HostCard(host: hosts[i]),
      );
    });
  }
}

class _TasksTab extends StatelessWidget {
  const _TasksTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.coinGold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.coinGold.withValues(alpha: 0.2)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.coinGold, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Complete agency milestones to increase your commission percentage and earn bonus rewards!',
                    style: TextStyle(color: AppColors.coinGold, fontSize: 13, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _TaskCard(
            title: 'Recruit 5 Active Hosts',
            progress: 0.6,
            progressText: '3/5',
            reward: '5,000 Diamonds',
          ),
          const _TaskCard(
            title: 'Weekly Earnings > \$1,000',
            progress: 0.45,
            progressText: '\$450/\$1,000',
            reward: '10,000 Diamonds',
          ),
          const _TaskCard(
            title: 'Top 100 Agency Rank',
            progress: 0.12,
            progressText: 'Rank #840',
            reward: 'Exclusive Frame',
          ),
        ],
      ),
    );
  }
}

// --- Supporting Widgets ---

class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
            ),
            Text(
              title,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgencyBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _AgencyBadge(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final AgencyHostRequestModel request;
  final VoidCallback onAccept, onDecline;

  const _RequestCard({
    required this.request,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          UserAvatar(url: request.hostAvatar, size: 48),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.hostName,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  'Lv.${request.level} · ${request.followers} Followers',
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDecline,
            icon: const Icon(Icons.close_rounded, color: AppColors.error),
          ),
          IconButton(
            onPressed: onAccept,
            icon: const Icon(Icons.check_rounded, color: AppColors.success),
          ),
        ],
      ),
    );
  }
}

class _HostCard extends StatelessWidget {
  final UserModel host;
  const _HostCard({required this.host});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              UserAvatar(url: host.avatar, size: 52),
              if (host.isLive)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: AppColors.liveRed, shape: BoxShape.circle),
                    child: const Icon(Icons.live_tv_rounded, color: Colors.white, size: 10),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  host.displayName,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  'Followers: ${host.followers} · Gifts: ${host.totalGiftsReceived}',
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 14),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final String title, progressText, reward;
  final double progress;

  const _TaskCard({
    required this.title,
    required this.progress,
    required this.progressText,
    required this.reward,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text(progressText, style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              color: AppColors.primary,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.stars_rounded, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              Text(reward, style: const TextStyle(color: Colors.white54, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopPerformerCard extends StatelessWidget {
  final UserModel host;
  const _TopPerformerCard({required this.host});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          UserAvatar(url: host.avatar, size: 56),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  host.displayName,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  '${host.totalGiftsReceived} Diamonds this week',
                  style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Icon(Icons.emoji_events_rounded, color: Colors.amber, size: 32),
        ],
      ),
    );
  }
}
