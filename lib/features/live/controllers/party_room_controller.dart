import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/services/parse_repository.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';

class PartyRoomController extends GetxController {

  final RxString roomId = ''.obs;
  final RxString roomName = 'Party Room'.obs;
  final RxInt viewerCount = 0.obs;
  final RxInt maxSeats = 16.obs; // 16 for regular, 25 for Diamond VIP/SVIP
  final RxBool isRoomOwner = false.obs;
  final RxList<Map<String, dynamic>> seats = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> comments = <Map<String, dynamic>>[].obs;

  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    _initializeSeats();
  }

  void _initializeSeats() {
    final user = Get.find<AuthController>().currentUser.value;
    if (user != null && (user.vipLevel >= 4)) {
      maxSeats.value = 25;
    }

    seats.value = List.generate(
      maxSeats.value,
      (index) => {
        'user': null,
        'isCrownSeat': index < 2,
        'isMuted': false,
        'isSpeaking': false,
        'isLocked': false,
      },
    );
  }

  Future<void> createPartyRoom({
    required String name,
    String? password,
    bool isPrivate = false,
  }) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    if (_isMock) {
      roomId.value = 'mock_room_${DateTime.now().millisecondsSinceEpoch}';
      roomName.value = name;
      isRoomOwner.value = true;
      seats[0]['user'] = {
        'uid': user.uid,
        'name': user.displayName,
        'avatar': user.avatar,
        'level': user.level,
        'isVip': user.vipLevel > 0,
      };
      seats.refresh();
      return;
    }

    try {
      if (_isMock) return;
      final roomData = {
        'name': name,
        'ownerId': user.uid,
        'ownerName': user.displayName,
        'ownerAvatar': user.avatar,
        'maxSeats': maxSeats.value,
        'isPrivate': isPrivate,
        'password': password,
        'viewerCount': 0,
        'status': 'active',
        'createdAt': DateTime.now().toIso8601String(),
      };
      
      final newRoomId = await ParseRepository.to.addDoc('PartyRoom', roomData);
      if (newRoomId == null) return;

      roomId.value = newRoomId;
      roomName.value = name;
      isRoomOwner.value = true;

      seats[0]['user'] = {
        'uid': user.uid,
        'name': user.displayName,
        'avatar': user.avatar,
        'level': user.level,
        'isVip': user.vipLevel > 0,
      };
      seats.refresh();
    } catch (e) {
      Get.log('PartyRoomController createPartyRoom error: $e');
    }
  }

  Future<void> joinPartyRoom(String id) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    roomId.value = id;

    if (_isMock) {
      roomName.value = 'Mock Party Room';
      isRoomOwner.value = false;
      viewerCount.value = 42;
      return;
    }

    try {
      if (_isMock) return;

      final data = await ParseRepository.to.getDoc('PartyRoom', id);
      if (data != null) {
        roomName.value = data['name'] as String? ?? '';
        maxSeats.value = data['maxSeats'] as int? ?? 16;
        isRoomOwner.value = data['ownerId'] == user.uid;
      }

      final obj = ParseObject('PartyRoom')..objectId = id;
      obj.setIncrement('viewerCount', 1);
      await obj.save();

      _listenToRoomUpdates();
    } catch (e) {
      Get.log('PartyRoomController joinPartyRoom error: $e');
    }
  }

  void _listenToRoomUpdates() {
    if (_isMock) return;
    try {
      if (_isMock) return;

      ParseRepository.to.docStream('PartyRoom', roomId.value).listen((data) {
        if (data != null) {
          viewerCount.value = data['viewerCount'] as int? ?? 0;
        }
      });

      ParseRepository.to
          .collectionStream('Comment', where: [['roomId', '==', roomId.value]], orderBy: 'createdAt', descending: true, limit: 50)
          .listen((snapshot) {
        // Reverse so oldest comment is first
        comments.value = snapshot.reversed.toList();
      });
    } catch (e) {
      Get.log('PartyRoomController _listenToRoomUpdates error: $e');
    }
  }

  Future<void> sendComment(String text) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    if (_isMock) {
      comments.add({
        'userId': user.uid,
        'userName': user.displayName,
        'userAvatar': user.avatar,
        'text': text,
        'isVip': user.vipLevel > 0,
        'createdAt': DateTime.now(),
      });
      return;
    }

    try {
      if (_isMock) return;
      await ParseRepository.to.addDoc('Comment', {
        'roomId': roomId.value,
        'userId': user.uid,
        'userName': user.displayName,
        'userAvatar': user.avatar,
        'text': text,
        'isVip': user.vipLevel > 0,
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      Get.log('PartyRoomController sendComment error: $e');
    }
  }

  void onSeatTap(int seatIndex) {
    final seat = seats[seatIndex];
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    if (seat['isLocked'] as bool) {
      Get.snackbar('Locked', 'This seat is locked by the host');
      return;
    }

    if (seat['user'] == null) {
      _requestSeat(seatIndex);
    } else if ((seat['user'] as Map<String, dynamic>)['uid'] == user.uid) {
      _leaveSeat(seatIndex);
    } else {
      Get.toNamed(
        AppRoutes.userProfile,
        arguments: {'userId': (seat['user'] as Map<String, dynamic>)['uid']},
      );
    }
  }

  Future<void> _requestSeat(int seatIndex) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    if (isRoomOwner.value || _isMock) {
      seats[seatIndex]['user'] = {
        'uid': user.uid,
        'name': user.displayName,
        'avatar': user.avatar,
        'level': user.level,
        'isVip': user.vipLevel > 0,
      };
      seats.refresh();
    } else {
      try {
        if (_isMock) return;
        await ParseRepository.to.addDoc('SeatRequest', {
          'roomId': roomId.value,
          'userId': user.uid,
          'userName': user.displayName,
          'userAvatar': user.avatar,
          'seatIndex': seatIndex,
          'status': 'pending',
          'createdAt': DateTime.now().toIso8601String(),
        });
        Get.snackbar('Request Sent', 'Waiting for host approval');
      } catch (e) {
        Get.log('PartyRoomController _requestSeat error: $e');
      }
    }
  }

  void _leaveSeat(int seatIndex) {
    seats[seatIndex]['user'] = null;
    seats[seatIndex]['isMuted'] = false;
    seats[seatIndex]['isSpeaking'] = false;
    seats.refresh();
  }

  void showSeatOptions(int seatIndex) {
    if (!isRoomOwner.value) return;

    final seat = seats[seatIndex];
    final hasUser = seat['user'] != null;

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
            if (hasUser) ...[
              ListTile(
                leading: const Icon(Icons.mic_off, color: Colors.orange),
                title: Text(
                  (seat['isMuted'] as bool) ? 'Unmute' : 'Mute',
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () {
                  seat['isMuted'] = !(seat['isMuted'] as bool);
                  seats.refresh();
                  Get.back();
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_remove, color: Colors.red),
                title: const Text(
                  'Kick from seat',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  _leaveSeat(seatIndex);
                  Get.back();
                },
              ),
            ],
            ListTile(
              leading: Icon(
                (seat['isLocked'] as bool) ? Icons.lock_open : Icons.lock,
                color: Colors.blue,
              ),
              title: Text(
                (seat['isLocked'] as bool) ? 'Unlock Seat' : 'Lock Seat',
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () {
                seat['isLocked'] = !(seat['isLocked'] as bool);
                if ((seat['isLocked'] as bool) && hasUser) {
                  _leaveSeat(seatIndex);
                }
                seats.refresh();
                Get.back();
              },
            ),
          ],
        ),
      ),
    );
  }

  void showGiftPanel() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Color(0xEE1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 260,
              child: _GiftPanelInline(
                onGiftSelected: (gift) {
                  Get.back();
                  // gift is Map<String, dynamic> � use ['name'], not .name
                  Get.snackbar(
                    '?? Gift Sent!',
                    'You sent ${gift['name']}!',
                    backgroundColor:
                        const Color(0xFFFF4D8D).withValues(alpha: 0.9),
                    colorText: Colors.white,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void showMoreOptions() {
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
              leading: const Icon(Icons.people, color: Colors.blue),
              title: const Text(
                'Viewer List',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Get.back();
                Get.toNamed(AppRoutes.viewerList);
              },
            ),
            ListTile(
              leading: const Icon(Icons.emoji_events, color: Colors.amber),
              title: const Text(
                'Contribution Board',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Get.back();
                Get.bottomSheet(
                  const _ContributionBoardSheet(),
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                );
              },
            ),
            if (isRoomOwner.value)
              ListTile(
                leading: const Icon(Icons.settings, color: Colors.grey),
                title: const Text(
                  'Room Settings',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Get.back();
                  _showRoomSettings();
                },
              ),
            ListTile(
              leading: const Icon(Icons.report, color: Colors.red),
              title:
                  const Text('Report', style: TextStyle(color: Colors.white)),
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Report Submitted',
                  'Thank you for your report.',
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void shareRoom() {
    Get.snackbar(
      '?? Link Copied!',
      'Room link copied to clipboard',
      backgroundColor: const Color(0xFF00C853),
      colorText: Colors.white,
    );
  }

  void _showRoomSettings() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Room Settings',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.lock_outline, color: Colors.white),
              title: const Text(
                'Room Privacy',
                style: TextStyle(color: Colors.white),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white54,
                size: 14,
              ),
              onTap: () {
                Get.back();
                Get.dialog(
                  AlertDialog(
                    backgroundColor: const Color(0xFF1A1A1A),
                    title: const Text('Room Privacy',
                        style: TextStyle(color: Colors.white)),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text('Public',
                              style: TextStyle(color: Colors.white)),
                          subtitle: const Text('Anyone can join',
                              style: TextStyle(color: Colors.white54)),
                          leading: const Icon(Icons.public_rounded,
                              color: Color(0xFFFF4D8D)),
                          onTap: () => Get.back(),
                        ),
                        ListTile(
                          title: const Text('Private',
                              style: TextStyle(color: Colors.white)),
                          subtitle: const Text('Invite only',
                              style: TextStyle(color: Colors.white54)),
                          leading: const Icon(Icons.lock_rounded,
                              color: Color(0xFFFF4D8D)),
                          onTap: () => Get.back(),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.people_outline, color: Colors.white),
              title: const Text(
                'Max Seats',
                style: TextStyle(color: Colors.white),
              ),
              trailing: Obx(
                () => Text(
                  '${maxSeats.value}',
                  style: const TextStyle(color: Color(0xFFFF4D8D)),
                ),
              ),
              onTap: () {
                Get.back();
                Get.dialog(
                  AlertDialog(
                    backgroundColor: const Color(0xFF1A1A1A),
                    title: const Text('Max Seats',
                        style: TextStyle(color: Colors.white)),
                    content: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [8, 12, 16, 20, 25].map((n) {
                        return GestureDetector(
                          onTap: () {
                            maxSeats.value = n;
                            Get.back();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: maxSeats.value == n
                                  ? const Color(0xFFFF4D8D)
                                  : const Color(0xFF2A2A2A),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text('$n',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.music_note_outlined, color: Colors.white),
              title: const Text(
                'Background Music',
                style: TextStyle(color: Colors.white),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white54,
                size: 14,
              ),
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Background Music',
                  'Music selection coming in next update',
                  backgroundColor: const Color(0xFF1A1A1A),
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> leaveRoom() async {
    if (_isMock) return;
    if (roomId.value.isNotEmpty) {
      try {
        if (_isMock) return;
        final obj = ParseObject('PartyRoom')..objectId = roomId.value;
        obj.setIncrement('viewerCount', -1);
        await obj.save();
      } catch (e) {
        Get.log('PartyRoomController leaveRoom error: $e');
      }
    }
  }

  @override
  void onClose() {
    leaveRoom();
    super.onClose();
  }
}

// --- Gift Panel Inline --------------------------------------------------------
class _GiftPanelInline extends StatefulWidget {
  final Function(Map<String, dynamic>) onGiftSelected;
  const _GiftPanelInline({required this.onGiftSelected});
  @override
  State<_GiftPanelInline> createState() => _GiftPanelInlineState();
}

class _GiftPanelInlineState extends State<_GiftPanelInline> {
  final _gifts = <Map<String, dynamic>>[
    {'name': 'Rose', 'coins': 1, 'icon': Icons.local_florist_rounded},
    {'name': 'Heart', 'coins': 5, 'icon': Icons.favorite_rounded},
    {'name': 'Kiss', 'coins': 10, 'icon': Icons.face_rounded},
    {'name': 'Teddy', 'coins': 50, 'icon': Icons.toys_rounded},
    {'name': 'Ring', 'coins': 100, 'icon': Icons.diamond_rounded},
    {'name': 'Car', 'coins': 500, 'icon': Icons.directions_car_rounded},
    {'name': 'Yacht', 'coins': 1000, 'icon': Icons.sailing_rounded},
    {'name': 'Castle', 'coins': 5000, 'icon': Icons.castle_rounded},
    {'name': 'Galaxy', 'coins': 10000, 'icon': Icons.auto_awesome_rounded},
    {'name': 'Universe', 'coins': 50000, 'icon': Icons.public_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        childAspectRatio: 0.85,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _gifts.length,
      itemBuilder: (_, i) {
        final g = _gifts[i];
        return GestureDetector(
          onTap: () => widget.onGiftSelected(g),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(
                      g['icon'] as IconData,
                      color: const Color(0xFFFF4D8D),
                      size: 26,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                g['name'] as String,
                style: const TextStyle(color: Colors.white, fontSize: 9),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFFFFD700),
                    size: 10,
                  ),
                  Text(
                    '${g['coins']}',
                    style: const TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 9,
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
}

// --- Contribution Board Sheet -------------------------------------------------
class _ContributionBoardSheet extends StatelessWidget {
  const _ContributionBoardSheet();

  static const _contributors = [
    {
      'rank': 1,
      'name': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'coins': 45000,
    },
    {
      'rank': 2,
      'name': 'Alex Gamer',
      'avatar': 'https://i.pravatar.cc/150?img=8',
      'coins': 28000,
    },
    {
      'rank': 3,
      'name': 'Sofia',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'coins': 15000,
    },
    {
      'rank': 4,
      'name': 'Kai',
      'avatar': 'https://i.pravatar.cc/150?img=12',
      'coins': 8000,
    },
    {
      'rank': 5,
      'name': 'User123',
      'avatar': 'https://i.pravatar.cc/150?img=15',
      'coins': 3500,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '?? Contribution Board',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _contributors.length,
              itemBuilder: (_, i) {
                final c = _contributors[i];
                const medals = ['??', '??', '??'];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(
                        i < 3 ? medals[i] : '${c['rank']}',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 10),
                      CircleAvatar(
                        radius: 18,
                        backgroundImage: NetworkImage(c['avatar'] as String),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          c['name'] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: Color(0xFFFFD700),
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${c['coins']}',
                            style: const TextStyle(
                              color: Color(0xFFFFD700),
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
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
}
