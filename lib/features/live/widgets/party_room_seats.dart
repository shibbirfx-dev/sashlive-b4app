import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Party Room Seats Widget - Multi-seat management for party rooms
class PartyRoomSeats extends StatelessWidget {
  final int maxSeats;
  final List<Map<String, dynamic>> seats;
  final bool isHost;
  final Function(int seatIndex) onSeatTap;
  final Function(int seatIndex) onInviteToSeat;
  final Function(int seatIndex) onKickFromSeat;
  final Function(int seatIndex) onMuteSeat;

  const PartyRoomSeats({
    super.key,
    required this.maxSeats,
    required this.seats,
    required this.isHost,
    required this.onSeatTap,
    required this.onInviteToSeat,
    required this.onKickFromSeat,
    required this.onMuteSeat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: maxSeats <= 4
              ? 2
              : maxSeats <= 8
                  ? 4
                  : 4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.8,
        ),
        itemCount: maxSeats,
        itemBuilder: (context, index) {
          final seat = index < seats.length ? seats[index] : null;
          return _buildSeat(index, seat);
        },
      ),
    );
  }

  Widget _buildSeat(int index, Map<String, dynamic>? seat) {
    final isEmpty = seat == null || seat['userId'] == null;
    final isLocked = seat?['isLocked'] == true;
    final isMuted = seat?['isMuted'] == true;
    final isHost = seat?['isHost'] == true;

    return GestureDetector(
      onTap: () => onSeatTap(index),
      onLongPress: () => _showSeatOptions(index, seat),
      child: Container(
        decoration: BoxDecoration(
          gradient: isEmpty
              ? null
              : LinearGradient(
                  colors: isHost
                      ? [AppColors.vipGold, Colors.orange.shade700]
                      : [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          color: isEmpty ? AppColors.surface : null,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isEmpty
                ? AppColors.border
                : isHost
                    ? AppColors.vipGold
                    : AppColors.primary,
            width: 2,
          ),
          boxShadow: isEmpty
              ? null
              : [
                  BoxShadow(
                    color: (isHost ? AppColors.vipGold : AppColors.primary)
                        .withValues(alpha: 0.3),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
        ),
        child: Stack(
          children: [
            // Main content
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isEmpty)
                  _buildEmptySeat(index, isLocked)
                else
                  _buildOccupiedSeat(seat),
              ],
            ),
            // Badges
            if (!isEmpty) ...[
              if (isHost)
                Positioned(
                  top: 4,
                  left: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.vipGold,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'HOST',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              if (isMuted)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.mic_off,
                      color: Colors.white,
                      size: 12,
                    ),
                  ),
                ),
            ],
            // Seat number
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySeat(int index, bool isLocked) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isLocked ? Icons.lock : Icons.add_circle_outline,
          color: Colors.white54,
          size: 40,
        ),
        const SizedBox(height: 8),
        Text(
          isLocked ? 'Locked' : 'Empty',
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildOccupiedSeat(Map<String, dynamic>? seat) {
    if (seat == null) return const SizedBox.shrink();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: (seat['avatar'] as String?) ?? '',
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: AppColors.surface,
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppColors.surface,
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                ),
              ),
            ),
            // Speaking indicator
            if (seat['isSpeaking'] == true)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.green,
                      width: 3,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          (seat['userName'] as String?) ?? 'User',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        if (seat['level'] != null)
          Text(
            'Lv.${seat['level']}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
      ],
    );
  }

  void _showSeatOptions(int index, Map<String, dynamic>? seat) {
    if (!isHost) return;
    if (seat == null || seat['userId'] == null) {
      // Empty seat options
      Get.bottomSheet(
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Seat Options',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              _buildOption(
                icon: Icons.person_add,
                label: 'Invite to Seat',
                onTap: () {
                  Get.back();
                  onInviteToSeat(index);
                },
              ),
              _buildOption(
                icon: Icons.lock,
                label: 'Lock Seat',
                onTap: () {
                  Get.back();
                  // Lock seat logic
                },
              ),
            ],
          ),
        ),
      );
    } else {
      // Occupied seat options
      Get.bottomSheet(
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                (seat['userName'] as String?) ?? 'User',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              _buildOption(
                icon: Icons.mic_off,
                label: seat['isMuted'] == true ? 'Unmute' : 'Mute',
                onTap: () {
                  Get.back();
                  onMuteSeat(index);
                },
              ),
              _buildOption(
                icon: Icons.remove_circle,
                label: 'Remove from Seat',
                onTap: () {
                  Get.back();
                  onKickFromSeat(index);
                },
                isDestructive: true,
              ),
              _buildOption(
                icon: Icons.person,
                label: 'View Profile',
                onTap: () {
                  Get.back();
                  Get.toNamed(
                    AppRoutes.userProfile,
                    arguments: {
                      'userId': seat['userId'],
                    },
                  );
                },
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive ? Colors.red : Colors.white,
              size: 24,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                color: isDestructive ? Colors.red : Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Seat Request Widget - Shows pending seat requests
class SeatRequestWidget extends StatelessWidget {
  final List<Map<String, dynamic>> requests;
  final Function(String userId) onAccept;
  final Function(String userId) onReject;

  const SeatRequestWidget({
    super.key,
    required this.requests,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return const SizedBox.shrink();
    }

    return Positioned(
      right: 16,
      top: 120,
      child: Container(
        width: 60,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.5),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            const Icon(Icons.waving_hand, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${requests.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
