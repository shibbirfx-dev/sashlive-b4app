import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Live Room Co-Host / Seat Request Screen ? SashLive-style multi-host management
class LiveCoHostScreen extends StatefulWidget {
  const LiveCoHostScreen({super.key});
  @override
  State<LiveCoHostScreen> createState() => _LiveCoHostScreenState();
}

class _LiveCoHostScreenState extends State<LiveCoHostScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Mock seat requests
  final List<Map<String, dynamic>> _requests = [
    {'user': MockData.users[1], 'time': '2 min ago', 'accepted': false},
    {'user': MockData.users[2], 'time': '5 min ago', 'accepted': false},
    {'user': MockData.users[3], 'time': '8 min ago', 'accepted': false},
  ];

  // Mock co-hosts
  final List<Map<String, dynamic>> _coHosts = [
    {
      'user': MockData.users[4],
      'seat': 1,
      'isMuted': false,
      'isSpeaking': true,
    },
  ];

  // Seats config
  int _maxSeats = 4;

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
        title: const Text('Co-Host Management'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Seat count selector
          PopupMenuButton<int>(
            color: AppColors.surface,
            icon: Row(
              children: [
                const Icon(Icons.chair_rounded, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  '$_maxSeats seats',
                  style: const TextStyle(color: AppColors.white, fontSize: 12),
                ),
              ],
            ),
            onSelected: (v) => setState(() => _maxSeats = v),
            itemBuilder: (_) => [2, 4, 6, 8]
                .map(
                  (n) => PopupMenuItem(
                    value: n,
                    child: Text(
                      '$n seats',
                      style: const TextStyle(color: AppColors.white),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          tabs: [
            Tab(
              text:
                  '?? Requests (${_requests.where((r) => !(r['accepted'] as bool)).length})',
            ),
            Tab(text: '??? Co-Hosts (${_coHosts.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildRequestsTab(),
          _buildCoHostsTab(),
        ],
      ),
    );
  }

  Widget _buildRequestsTab() {
    final pending = _requests.where((r) => !(r['accepted'] as bool)).toList();
    if (pending.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🙌', style: TextStyle(fontSize: 48)),
            SizedBox(height: 12),
            Text(
              'No pending requests',
              style: TextStyle(color: AppColors.grey, fontSize: 15),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pending.length,
      itemBuilder: (_, i) {
        final req = pending[i];
        final user = req['user'] as UserModel;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              ClipOval(
                child: Image.network(
                  user.avatar,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 48,
                    height: 48,
                    color: AppColors.card,
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          'Lv.${user.level}',
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          req['time'] as String,
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        req['accepted'] = true;
                        _coHosts.add({
                          'user': user,
                          'seat': _coHosts.length + 1,
                          'isMuted': false,
                          'isSpeaking': false,
                        });
                      });
                      Get.snackbar(
                        '? Accepted',
                        '${user.displayName} joined as co-host',
                        backgroundColor: AppColors.success,
                        colorText: Colors.white,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Accept',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() => _requests.remove(req)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Text(
                        'Decline',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCoHostsTab() {
    return Column(
      children: [
        // Seats grid
        Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.85,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _maxSeats,
            itemBuilder: (_, i) {
              final coHost = i < _coHosts.length ? _coHosts[i] : null;
              return _SeatCard(
                index: i,
                coHost: coHost,
                onKick: coHost != null
                    ? () => setState(() => _coHosts.removeAt(i))
                    : null,
                onMute: coHost != null
                    ? () => setState(
                          () => _coHosts[i]['isMuted'] =
                              !(_coHosts[i]['isMuted'] as bool),
                        )
                    : null,
              );
            },
          ),
        ),
        const Divider(color: AppColors.border),
        // Invite button
        Padding(
          padding: const EdgeInsets.all(16),
          child: GestureDetector(
            onTap: () => Get.snackbar(
              '??? Invite Sent',
              'Invitation sent to viewers',
              backgroundColor: AppColors.primary,
              colorText: Colors.white,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_add_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Invite Co-Host',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SeatCard extends StatelessWidget {
  final int index;
  final Map<String, dynamic>? coHost;
  final VoidCallback? onKick;
  final VoidCallback? onMute;

  const _SeatCard({required this.index, this.coHost, this.onKick, this.onMute});

  @override
  Widget build(BuildContext context) {
    final user = coHost?['user'] as UserModel?;
    final isMuted = coHost?['isMuted'] == true;
    final isSpeaking = coHost?['isSpeaking'] == true;

    return GestureDetector(
      onLongPress: coHost != null ? () => _showOptions(context) : null,
      child: Container(
        decoration: BoxDecoration(
          color: coHost != null
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSpeaking
                ? Colors.green
                : coHost != null
                    ? AppColors.primary.withValues(alpha: 0.4)
                    : AppColors.border,
            width: isSpeaking ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (coHost != null) ...[
              Stack(
                children: [
                  ClipOval(
                    child: Image.network(
                      user!.avatar,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 44,
                        height: 44,
                        color: AppColors.card,
                        child: const Icon(
                          Icons.person_rounded,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ),
                  if (isMuted)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.background,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.mic_off_rounded,
                          color: Colors.white,
                          size: 9,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                user.displayName.split(' ').first,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ] else ...[
              const Icon(Icons.add_rounded, color: AppColors.grey, size: 24),
              const SizedBox(height: 4),
              Text(
                'Seat ${index + 1}',
                style: const TextStyle(color: AppColors.grey, fontSize: 9),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                coHost?['isMuted'] == true
                    ? Icons.mic_rounded
                    : Icons.mic_off_rounded,
                color: AppColors.white,
              ),
              title: Text(
                coHost?['isMuted'] == true ? 'Unmute' : 'Mute',
                style: const TextStyle(color: AppColors.white),
              ),
              onTap: () {
                Get.back();
                onMute?.call();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.remove_circle_rounded,
                color: AppColors.error,
              ),
              title: const Text(
                'Remove from Seat',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () {
                Get.back();
                onKick?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}
