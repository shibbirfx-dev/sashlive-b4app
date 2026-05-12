import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gift_animation_overlay.dart';
import 'package:sashlive/core/widgets/gift_panel.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/voice_chat_controller.dart';

class VoiceChatRoomScreen extends StatefulWidget {
  const VoiceChatRoomScreen({super.key});
  @override
  State<VoiceChatRoomScreen> createState() => _VoiceChatRoomScreenState();
}

class _VoiceChatRoomScreenState extends State<VoiceChatRoomScreen>
    with SingleTickerProviderStateMixin {
  final _voiceChatController = Get.find<VoiceChatController>();
  final _authController = Get.find<AuthController>();

  late AnimationController _pulseCtrl;
  final _chatCtrl = TextEditingController();
  final _chatFocus = FocusNode();
  bool _showChat = false;

  final List<Map<String, dynamic>> _messages = [];
  final List<Map<String, dynamic>> _giftAnimations = [];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // Add welcome message
    _messages.add({
      'user': 'System',
      'text': 'Welcome to the voice chat room! ???',
      'color': 0xFF2575FC,
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _chatCtrl.dispose();
    _chatFocus.dispose();
    super.dispose();
  }

  // Get theme gradient based on room theme
  LinearGradient _getThemeGradient() {
    final themeId =
        _voiceChatController.currentRoom.value?.partyThemeId ?? 'music';
    switch (themeId) {
      case 'music':
        return const LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF0D0D1A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'chat':
        return const LinearGradient(
          colors: [Color(0xFF0A1A2E), Color(0xFF0D1A1A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'gaming':
        return const LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF2E0A1A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'study':
        return const LinearGradient(
          colors: [Color(0xFF0A2E1A), Color(0xFF0D1A0D)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'social':
        return const LinearGradient(
          colors: [Color(0xFF2E1A0A), Color(0xFF1A0D0D)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'comedy':
        return const LinearGradient(
          colors: [Color(0xFF2E2E0A), Color(0xFF1A1A0D)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF0D0D1A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() {
        final room = _voiceChatController.currentRoom.value;
        if (room == null) {
          return const Center(
            child: Text(
              'Room not found',
              style: TextStyle(color: AppColors.white),
            ),
          );
        }

        return Stack(
          children: [
            // Background with theme gradient
            Container(
              decoration: BoxDecoration(gradient: _getThemeGradient()),
              child: SafeArea(
                child: Column(
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 12),
                    Expanded(child: _buildSeatsGrid()),
                    _buildChatFeed(),
                    _buildBottomBar(),
                  ],
                ),
              ),
            ),
            // Gift animation overlay
            GiftAnimationOverlay(animations: _giftAnimations),
          ],
        );
      }),
    );
  }

  Widget _buildHeader() {
    return Obx(() {
      final room = _voiceChatController.currentRoom.value;
      if (room == null) return const SizedBox();

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Material(
              color: Colors.white12,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () async {
                  await _voiceChatController.leaveRoom();
                  Get.back();
                },
                child: const SizedBox(
                  width: 36,
                  height: 36,
                  child:
                      Icon(Icons.close_rounded, color: Colors.white, size: 18),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room.title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.mic_rounded,
                                color: Colors.white, size: 9),
                            SizedBox(width: 3),
                            Text(
                              'LIVE',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.people_rounded,
                        color: AppColors.grey,
                        size: 13,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${_voiceChatController.audienceCount.value}',
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Top 3 viewers (placeholder)
            Row(
              children: List.generate(
                3,
                (i) => Container(
                  margin: const EdgeInsets.only(left: 4),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 1.5),
                    color: AppColors.surface,
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: Colors.white12,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  final ctrl = Get.find<VoiceChatController>();
                  Share.share(
                    'Join my voice room on SashLive! Room: ${ctrl.currentRoom.value?.title ?? "Voice Room"}\nhttps://sashlive.app/voice',
                  );
                },
                child: const SizedBox(
                  width: 36,
                  height: 36,
                  child:
                      Icon(Icons.share_rounded, color: Colors.white, size: 18),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSeatsGrid() {
    return Obx(() {
      final seats = _voiceChatController.seats;
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: seats.length,
        itemBuilder: (_, i) => _buildSeat(i, seats[i]),
      );
    });
  }

  Widget _buildSeat(int index, SeatData seat) {
    final isOccupied = seat.state == SeatState.occupied;
    final isLocked = seat.state == SeatState.locked;
    final isSpeaking = seat.isSpeaking;
    final isHost = index == 0 && isOccupied;
    final isMuted = seat.isMuted;
    final isMe = _voiceChatController.mySeatIndex.value == index;
    final isHostUser = _voiceChatController.isHost.value;

    return GestureDetector(
      onTap: () =>
          _handleSeatTap(index, seat, isOccupied, isLocked, isMe, isHostUser),
      onLongPress: isHostUser && isOccupied && !isMe
          ? () => _showHostSeatOptions(index, seat)
          : null,
      child: Column(
        children: [
          // Avatar with speaking indicator
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, child) {
              return Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSpeaking
                        ? Color.lerp(
                            AppColors.success,
                            AppColors.success.withValues(alpha: 0.3),
                            _pulseCtrl.value,
                          )!
                        : isMe
                            ? AppColors.primary
                            : isLocked
                                ? AppColors.error.withValues(alpha: 0.5)
                                : Colors.white24,
                    width: isSpeaking ? 3 : 2,
                  ),
                ),
                child: child,
              );
            },
            child: ClipOval(
              child: isOccupied
                  ? (seat.avatar != null
                      ? Image.network(
                          seat.avatar!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            child: Center(
                              child: Text(
                                seat.username?.substring(0, 1).toUpperCase() ??
                                    '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        )
                      : Container(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          child: Center(
                            child: Text(
                              seat.username?.substring(0, 1).toUpperCase() ??
                                  '?',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ))
                  : Container(
                      color: isLocked
                          ? AppColors.error.withValues(alpha: 0.1)
                          : Colors.white.withValues(alpha: 0.06),
                      child: Icon(
                        isLocked ? Icons.lock_rounded : Icons.add_rounded,
                        color: isLocked ? AppColors.error : Colors.white38,
                        size: 28,
                      ),
                    ),
            ),
          ),
          // Seat info
          if (isOccupied) ...[
            const SizedBox(height: 4),
            Text(
              seat.username ?? 'Unknown',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isHost) const Text('??', style: TextStyle(fontSize: 10)),
                if (isMuted)
                  const Icon(
                    Icons.mic_off_rounded,
                    color: AppColors.error,
                    size: 11,
                  ),
                if (!isMuted && isSpeaking)
                  const Icon(
                    Icons.graphic_eq_rounded,
                    color: AppColors.success,
                    size: 11,
                  ),
                Text(
                  ' Lv.${seat.level ?? 1}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 9),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 4),
            Text(
              isLocked ? 'Locked' : 'Seat ${index + 1}',
              style: TextStyle(
                color: isLocked ? AppColors.error : Colors.white38,
                fontSize: 10,
              ),
            ),
            Text(
              isLocked ? '🔒' : 'Empty',
              style: const TextStyle(color: Colors.white24, fontSize: 9),
            ),
          ],
        ],
      ),
    );
  }

  void _handleSeatTap(
    int index,
    SeatData seat,
    bool isOccupied,
    bool isLocked,
    bool isMe,
    bool isHostUser,
  ) {
    if (isMe) {
      // Show options for my seat
      _showMySeatOptions(index);
    } else if (!isOccupied && !isLocked) {
      // Request to join seat
      _voiceChatController.requestSeat();
    } else if (isLocked && isHostUser) {
      // Host can unlock
      _voiceChatController.toggleSeatLock(index);
    }
  }

  void _showMySeatOptions(int index) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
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
                color: AppColors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading:
                  const Icon(Icons.exit_to_app_rounded, color: AppColors.error),
              title: const Text(
                'Leave Seat',
                style: TextStyle(color: AppColors.white),
              ),
              onTap: () {
                Get.back();
                _voiceChatController.leaveSeat();
              },
            ),
            Obx(
              () => ListTile(
                leading: Icon(
                  _voiceChatController.isMuted.value
                      ? Icons.mic_rounded
                      : Icons.mic_off_rounded,
                  color: AppColors.primary,
                ),
                title: Text(
                  _voiceChatController.isMuted.value ? 'Unmute' : 'Mute',
                  style: const TextStyle(color: AppColors.white),
                ),
                onTap: () {
                  Get.back();
                  _voiceChatController.toggleMute();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHostSeatOptions(int index, SeatData seat) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Manage ${seat.username}',
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.volume_off_rounded,
                  color: AppColors.warning),
              title: Text(
                seat.isMuted ? 'Unmute' : 'Mute',
                style: const TextStyle(color: AppColors.white),
              ),
              onTap: () {
                Get.back();
                _voiceChatController.toggleSeatMute(index);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_remove_rounded,
                  color: AppColors.error),
              title: const Text(
                'Kick from Seat',
                style: TextStyle(color: AppColors.white),
              ),
              onTap: () {
                Get.back();
                _voiceChatController.kickFromSeat(index);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatFeed() {
    return Container(
      height: 120,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListView.builder(
        reverse: true,
        itemCount: _messages.length,
        itemBuilder: (_, i) {
          final msg = _messages[_messages.length - 1 - i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${msg['user']}: ',
                    style: TextStyle(
                      color: Color(msg['color'] as int),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  TextSpan(
                    text: msg['text'] as String,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomBar() {
    return Obx(() {
      final isMuted = _voiceChatController.isMuted.value;
      final mySeatIndex = _voiceChatController.mySeatIndex.value;
      final isSeated = mySeatIndex >= 0;

      return Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
        ),
        child: Row(
          children: [
            // Chat input
            Expanded(
              child: _showChat
                  ? TextField(
                      controller: _chatCtrl,
                      focusNode: _chatFocus,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Say something...',
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.1),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(
                            Icons.send_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                          onPressed: _sendMessage,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    )
                  : GestureDetector(
                      onTap: () => setState(() {
                        _showChat = true;
                        _chatFocus.requestFocus();
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Text(
                          'Say something...',
                          style: TextStyle(color: Colors.white38, fontSize: 13),
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            // Mute (only show if seated)
            if (isSeated)
              _CtrlBtn(
                icon: isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                color: isMuted ? AppColors.error : Colors.white,
                onTap: () => _voiceChatController.toggleMute(),
              ),
            if (isSeated) const SizedBox(width: 8),
            // Gift
            _CtrlBtn(
              icon: Icons.card_giftcard_rounded,
              color: AppColors.giftPink,
              onTap: () => _showGiftPanel(),
            ),
            const SizedBox(width: 8),
            // More
            _CtrlBtn(
              icon: Icons.more_horiz_rounded,
              color: Colors.white,
              onTap: _showMoreOptions,
            ),
          ],
        ),
      );
    });
  }

  void _sendMessage() {
    if (_chatCtrl.text.trim().isEmpty) return;
    final user = _authController.currentUser.value;
    setState(() {
      _messages.add({
        'user': user?.displayName ?? 'You',
        'text': _chatCtrl.text.trim(),
        'color': 0xFFFF4D8D,
      });
      _chatCtrl.clear();
      _showChat = false;
    });
  }

  void _showGiftPanel() {
    final user = _authController.currentUser.value;
    Get.bottomSheet(
      GiftPanel(
        userCoins: user?.coins,
        onGiftSelected: (gift) {
          // Add gift animation
          setState(() {
            _giftAnimations.add({
              'gift': gift,
              'userName': user?.displayName ?? 'Anonymous',
            });
          });

          // Remove animation after 3 seconds
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) {
              setState(() {
                _giftAnimations.removeAt(0);
              });
            }
          });

          Get.back();
        },
        onClose: () => Get.back(),
      ),
      isScrollControlled: true,
    );
  }

  void _showMoreOptions() {
    final isHost = _voiceChatController.isHost.value;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'More Options',
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            if (isHost) ...[
              _OptionTile(
                  Icons.people_outline_rounded, 'Mic Queue', AppColors.primary,
                  () {
                Get.back();
                _showMicQueue();
              }),
              _OptionTile(
                  Icons.settings_rounded, 'Room Settings', AppColors.grey, () {
                Get.back();
                Get.toNamed(AppRoutes.settings);
              }),
            ],
            _OptionTile(Icons.share_rounded, 'Share Room', AppColors.primary,
                () {
              Get.back();
              final ctrl = Get.find<VoiceChatController>();
              Share.share(
                'Join my voice room on SashLive! Room: ${ctrl.currentRoom.value?.title ?? "Voice Room"}\nhttps://sashlive.app/voice',
              );
            }),
            _OptionTile(Icons.report_rounded, 'Report Room', AppColors.error,
                () {
              Get.back();
              Get.toNamed(AppRoutes.reportUser);
            }),
            _OptionTile(Icons.info_outline_rounded, 'Room Info', AppColors.grey,
                () {
              Get.back();
              final ctrl = Get.find<VoiceChatController>();
              final room = ctrl.currentRoom.value;
              Get.dialog(
                AlertDialog(
                  backgroundColor: AppColors.surface,
                  title: const Text('Room Info',
                      style: TextStyle(color: AppColors.white)),
                  content: room != null
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Name: ${room.title}',
                                style: const TextStyle(
                                    color: AppColors.textSecondary)),
                            const SizedBox(height: 6),
                            Text('Host: ${room.hostName}',
                                style: const TextStyle(
                                    color: AppColors.textSecondary)),
                            const SizedBox(height: 6),
                            Text('Seats: ${room.seats.length}',
                                style: const TextStyle(
                                    color: AppColors.textSecondary)),
                          ],
                        )
                      : const Text('No room data available.',
                          style: TextStyle(color: AppColors.textSecondary)),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Close',
                          style: TextStyle(color: AppColors.primary)),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showMicQueue() {
    Get.bottomSheet(
      Obx(() {
        final queue = _voiceChatController.micQueue;
        return Container(
          padding: const EdgeInsets.all(20),
          height: 400,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const Text(
                'Mic Queue',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              if (queue.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text(
                      'No pending requests',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: queue.length,
                    itemBuilder: (_, i) {
                      final request = queue[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(request.avatar),
                        ),
                        title: Text(
                          request.username,
                          style: const TextStyle(color: AppColors.white),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.check_rounded,
                                color: AppColors.success,
                              ),
                              onPressed: () => _approveSeatRequest(request),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                color: AppColors.error,
                              ),
                              onPressed: () => _voiceChatController
                                  .rejectSeatRequest(request),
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
      }),
    );
  }

  void _approveSeatRequest(MicQueueRequest request) {
    // Find first empty seat
    final seats = _voiceChatController.seats;
    for (int i = 0; i < seats.length; i++) {
      if (seats[i].state == SeatState.empty) {
        _voiceChatController.approveSeatRequest(request, i);
        return;
      }
    }
    Get.snackbar(
      'No Empty Seats',
      'All seats are occupied or locked',
      backgroundColor: AppColors.error,
    );
  }
}

class _CtrlBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _CtrlBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white.withValues(alpha: 0.1),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, color: color, size: 20),
          ),
        ),
      );
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _OptionTile(this.icon, this.label, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: color),
        title: Text(label, style: const TextStyle(color: AppColors.white)),
        onTap: onTap,
      );
}
