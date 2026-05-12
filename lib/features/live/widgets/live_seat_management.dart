import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

/// Seat management UI for audio/video rooms
class LiveSeatManagement extends StatelessWidget {
  final List<Map<String, dynamic>> seats;
  final bool isHost;
  final Function(int seatIndex) onSeatTap;
  final Function(int seatIndex) onInviteToSeat;
  final Function(int seatIndex) onKickFromSeat;
  final Function(int seatIndex) onMuteSeat;

  const LiveSeatManagement({
    super.key,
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
      decoration: const BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Seat Management',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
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
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.75,
            ),
            itemCount: seats.length,
            itemBuilder: (context, index) {
              final seat = seats[index];
              final user = seat['user'] as UserModel?;
              final isPremium = (seat['isPremium'] as bool?) ?? false;
              final isMuted = (seat['isMuted'] as bool?) ?? false;
              final isLocked = (seat['isLocked'] as bool?) ?? false;

              return GestureDetector(
                onTap: () => onSeatTap(index),
                onLongPress: isHost && user != null
                    ? () => _showSeatOptions(context, index, user)
                    : null,
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: isPremium
                                ? LinearGradient(
                                    colors: [AppColors.vipGold, AppColors.vipGold.withValues(alpha: 0.5)],
                                  )
                                : null,
                            color: isPremium ? null : Colors.white12,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isPremium ? AppColors.vipGold : Colors.white24,
                              width: 2,
                            ),
                          ),
                          child: user != null
                              ? UserAvatar(url: user.avatar, size: 60)
                              : Icon(
                                  isLocked ? Icons.lock : Icons.add,
                                  color: Colors.white54,
                                  size: 28,
                                ),
                        ),
                        if (isMuted)
                          Positioned(
                            bottom: 0,
                            right: 0,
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
                        if (isPremium)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.vipGold,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.star,
                                color: Colors.black,
                                size: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.displayName ?? (isLocked ? 'Locked' : 'Empty'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showSeatOptions(BuildContext context, int seatIndex, UserModel user) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_remove, color: Colors.red),
              title: const Text('Kick from seat', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                onKickFromSeat(seatIndex);
              },
            ),
            ListTile(
              leading: const Icon(Icons.mic_off, color: Colors.orange),
              title: const Text('Mute/Unmute', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                onMuteSeat(seatIndex);
              },
            ),
          ],
        ),
      ),
    );
  }
}



