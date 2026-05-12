import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gift_panel.dart';

// --- Multi-Guest Live Screen --------------------------------------------------
// Supports up to 9 guests in a grid layout (multi-host mode)
class MultiGuestScreen extends StatefulWidget {
  const MultiGuestScreen({super.key});
  @override
  State<MultiGuestScreen> createState() => _MultiGuestScreenState();
}

class _MultiGuestScreenState extends State<MultiGuestScreen>
    with TickerProviderStateMixin {
  final _commentCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _isMuted = false;
  bool _isCameraOff = false;
  bool _showGiftPanel = false;
  bool _showChat = false;
  String _layout = 'grid'; // grid, spotlight, side_by_side
  int _spotlightIndex = 0;

  // Mock guests
  final List<_Guest> _guests = [
    _Guest(
        id: 'g0',
        name: 'You (Host)',
        avatar: MockData.currentUser.avatar,
        isHost: true,
        isMuted: false,
        isSpeaking: true,
        level: 15,),
    const _Guest(
        id: 'g1',
        name: 'Luna Star',
        avatar: 'https://i.pravatar.cc/150?img=5',
        isHost: false,
        isMuted: false,
        isSpeaking: true,
        level: 28,),
    const _Guest(
        id: 'g2',
        name: 'Alex Gamer',
        avatar: 'https://i.pravatar.cc/150?img=8',
        isHost: false,
        isMuted: true,
        isSpeaking: false,
        level: 22,),
    const _Guest(
        id: 'g3',
        name: 'Sofia',
        avatar: 'https://i.pravatar.cc/150?img=9',
        isHost: false,
        isMuted: false,
        isSpeaking: false,
        level: 35,),
  ];

  final List<Map<String, dynamic>> _comments = [
    {'user': 'Viewer1', 'text': 'Amazing collab! ??', 'color': 0xFFFF4D8D},
    {
      'user': 'Fan2',
      'text': 'Love this multi-host stream!',
      'color': 0xFF2575FC,
    },
    {'user': 'Supporter', 'text': 'Sending gifts! ??', 'color': 0xFFFFD700},
  ];

  int _viewerCount = 4820;
  int _likeCount = 23400;
  Timer? _statsTimer;

  late AnimationController _heartCtrl;

  @override
  void initState() {
    super.initState();
    _heartCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _statsTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) {
        setState(() {
          _viewerCount += math.Random().nextInt(20) - 5;
          _likeCount += math.Random().nextInt(50);
        });
      }
    });
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _scrollCtrl.dispose();
    _statsTimer?.cancel();
    _heartCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // -- Video grid --------------------------------------------------
            Positioned.fill(child: _buildVideoGrid()),

            // -- Top bar -----------------------------------------------------
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildTopBar(),
            ),

            // -- Right actions ------------------------------------------------
            Positioned(
              right: 8,
              top: 80,
              child: _buildRightActions(),
            ),

            // -- Comment feed -------------------------------------------------
            Positioned(
              bottom: 80,
              left: 0,
              right: 80,
              child: _buildCommentFeed(),
            ),

            // -- Bottom bar ---------------------------------------------------
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomBar(),
            ),

            // -- Gift panel ---------------------------------------------------
            if (_showGiftPanel)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: GiftPanel(
                  onGiftSelected: (_) => setState(() => _showGiftPanel = false),
                  onClose: () => setState(() => _showGiftPanel = false),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoGrid() {
    if (_layout == 'spotlight') {
      return _buildSpotlightLayout();
    }
    if (_layout == 'side_by_side' && _guests.length >= 2) {
      return _buildSideBySideLayout();
    }
    return _buildGridLayout();
  }

  Widget _buildGridLayout() {
    final count = _guests.length;
    final cols = count <= 2
        ? 1
        : count <= 4
            ? 2
            : 3;
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: count,
      itemBuilder: (_, i) => _GuestCell(
        guest: _guests[i],
        isSpotlight: false,
        onTap: () => setState(() {
          _layout = 'spotlight';
          _spotlightIndex = i;
        }),
      ),
    );
  }

  Widget _buildSpotlightLayout() {
    final spotlight = _guests[_spotlightIndex];
    final others = _guests.where((g) => g.id != spotlight.id).toList();
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: _GuestCell(guest: spotlight, isSpotlight: true, onTap: () {}),
        ),
        SizedBox(
          height: 100,
          child: Row(
            children: others
                .map((g) => Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _spotlightIndex = _guests.indexOf(g);
                        }),
                        child: _GuestCell(
                            guest: g, isSpotlight: false, onTap: () {},),
                      ),
                    ),)
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSideBySideLayout() {
    return Row(
      children: [
        Expanded(
            child: _GuestCell(
                guest: _guests[0], isSpotlight: false, onTap: () {},),),
        const SizedBox(width: 2),
        Expanded(
            child: _GuestCell(
                guest: _guests[1], isSpotlight: false, onTap: () {},),),
      ],
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(children: [
        // Close
        GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
                color: Colors.black45, shape: BoxShape.circle,),
            child:
                const Icon(Icons.close_rounded, color: Colors.white, size: 18),
          ),
        ),
        const SizedBox(width: 8),
        // Live badge + stats
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.liveRed,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text('LIVE',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,),),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.people_rounded, color: Colors.white70, size: 14),
        const SizedBox(width: 3),
        Text(_fmt(_viewerCount),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,),),
        const Spacer(),
        // Layout switcher
        _LayoutBtn(
          icon: Icons.grid_view_rounded,
          isActive: _layout == 'grid',
          onTap: () => setState(() => _layout = 'grid'),
        ),
        const SizedBox(width: 6),
        _LayoutBtn(
          icon: Icons.view_sidebar_rounded,
          isActive: _layout == 'spotlight',
          onTap: () => setState(() => _layout = 'spotlight'),
        ),
        const SizedBox(width: 6),
        _LayoutBtn(
          icon: Icons.view_column_rounded,
          isActive: _layout == 'side_by_side',
          onTap: () => setState(() => _layout = 'side_by_side'),
        ),
        const SizedBox(width: 8),
        // Invite guest
        GestureDetector(
          onTap: () => _showInviteSheet(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.person_add_rounded, color: Colors.white, size: 14),
              SizedBox(width: 4),
              Text('Invite',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,),),
            ],),
          ),
        ),
      ],),
    );
  }

  Widget _buildRightActions() {
    return Column(children: [
      _ActionBtn(
          icon: Icons.favorite_rounded,
          color: AppColors.error,
          label: _fmt(_likeCount),
          onTap: () => setState(() => _likeCount++),),
      const SizedBox(height: 14),
      _ActionBtn(
          icon: Icons.card_giftcard_rounded,
          color: AppColors.giftPink,
          label: 'Gift',
          onTap: () => setState(() => _showGiftPanel = true),),
      const SizedBox(height: 14),
      _ActionBtn(
          icon: Icons.share_rounded,
          color: Colors.white,
          label: 'Share',
          onTap: () {},),
    ],);
  }

  Widget _buildCommentFeed() {
    return Container(
      height: 160,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView.builder(
        controller: _scrollCtrl,
        itemCount: _comments.length,
        itemBuilder: (_, i) {
          final c = _comments[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: RichText(
                text: TextSpan(children: [
                  TextSpan(
                    text: '${c['user']}: ',
                    style: TextStyle(
                        color: Color(c['color'] as int),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,),
                  ),
                  TextSpan(
                    text: c['text'] as String,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(children: [
        // Chat input
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _showChat = !_showChat),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Text('Say something...',
                  style: TextStyle(color: Colors.white54, fontSize: 13),),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Mute
        _BottomBtn(
          icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
          color: _isMuted ? AppColors.error : Colors.white,
          onTap: () => setState(() => _isMuted = !_isMuted),
        ),
        const SizedBox(width: 8),
        // Camera
        _BottomBtn(
          icon: _isCameraOff
              ? Icons.videocam_off_rounded
              : Icons.videocam_rounded,
          color: _isCameraOff ? AppColors.error : Colors.white,
          onTap: () => setState(() => _isCameraOff = !_isCameraOff),
        ),
        const SizedBox(width: 8),
        // Flip
        _BottomBtn(
            icon: Icons.flip_camera_ios_rounded,
            color: Colors.white,
            onTap: () {},),
        const SizedBox(width: 8),
        // End
        GestureDetector(
          onTap: () => _showEndSheet(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('End',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,),),
          ),
        ),
      ],),
    );
  }

  void _showInviteSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(children: [
              const Text('Invite Guest',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,),),
              const Spacer(),
              GestureDetector(
                  onTap: () => Get.back(),
                  child:
                      const Icon(Icons.close_rounded, color: AppColors.grey),),
            ],),
          ),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: MockData.users.length,
              itemBuilder: (_, i) {
                final u = MockData.users[i];
                final isAlready = _guests.any((g) => g.id == u.uid);
                return ListTile(
                  leading:
                      CircleAvatar(backgroundImage: NetworkImage(u.avatar)),
                  title: Text(u.displayName,
                      style: const TextStyle(
                          color: AppColors.white, fontWeight: FontWeight.w600,),),
                  subtitle: Text(u.isOnline ? 'Online' : 'Offline',
                      style: TextStyle(
                          color: u.isOnline ? AppColors.online : AppColors.grey,
                          fontSize: 11,),),
                  trailing: isAlready
                      ? const Text('In Room',
                          style: TextStyle(color: AppColors.grey, fontSize: 11),)
                      : GestureDetector(
                          onTap: () {
                            Get.back();
                            setState(() {
                              _guests.add(_Guest(
                                id: u.uid,
                                name: u.displayName,
                                avatar: u.avatar,
                                isHost: false,
                                isMuted: false,
                                isSpeaking: false,
                                level: u.level,
                              ),);
                            });
                            Get.snackbar('? Invited!',
                                '${u.displayName} has been invited',
                                backgroundColor:
                                    AppColors.success.withValues(alpha: 0.9),
                                colorText: Colors.white,);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6,),
                            decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(14),),
                            child: const Text('Invite',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,),),
                          ),
                        ),
                );
              },
            ),
          ),
        ],),
      ),
    );
  }

  void _showEndSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),),),
          const SizedBox(height: 16),
          const Text('End Stream?',
              style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,),),
          const SizedBox(height: 8),
          const Text('This will end the stream for all guests and viewers.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () {
              Get.back();
              Get.back();
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(12),),
              child: const Center(
                  child: Text('End Stream',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,),),),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => Get.back(),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),),
          ),
        ],),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Guest Cell ---------------------------------------------------------------
class _GuestCell extends StatelessWidget {
  final _Guest guest;
  final bool isSpotlight;
  final VoidCallback onTap;
  const _GuestCell(
      {required this.guest, required this.isSpotlight, required this.onTap,});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(fit: StackFit.expand, children: [
        // Video placeholder
        Container(
          color: const Color(0xFF1A1A1A),
          child: Center(
            child: CircleAvatar(
              radius: isSpotlight ? 48 : 28,
              backgroundImage: NetworkImage(guest.avatar),
            ),
          ),
        ),
        // Speaking indicator
        if (guest.isSpeaking)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.success, width: 2),
              ),
            ),
          ),
        // Name + badges
        Positioned(
          bottom: 6,
          left: 6,
          right: 6,
          child: Row(children: [
            if (guest.isHost)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                    color: AppColors.coinGold,
                    borderRadius: BorderRadius.circular(4),),
                child: const Text('HOST',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,),),
              ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                guest.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    shadows: [Shadow(color: Colors.black, blurRadius: 4)],),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (guest.isMuted)
              const Icon(Icons.mic_off_rounded,
                  color: AppColors.error, size: 12,),
          ],),
        ),
        // Level badge
        Positioned(
          top: 6,
          right: 6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
                color: Colors.black54, borderRadius: BorderRadius.circular(6),),
            child: Text('Lv.${guest.level}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,),),
          ),
        ),
      ],),
    );
  }
}

class _LayoutBtn extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  const _LayoutBtn(
      {required this.icon, required this.isActive, required this.onTap,});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.black45,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
      );
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  const _ActionBtn(
      {required this.icon,
      required this.color,
      required this.label,
      required this.onTap,});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Column(children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
                color: Colors.black45, shape: BoxShape.circle,),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 10),),
        ],),
      );
}

class _BottomBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _BottomBtn(
      {required this.icon, required this.color, required this.onTap,});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,),
          child: Icon(icon, color: color, size: 20),
        ),
      );
}

class _Guest {
  final String id;
  final String name;
  final String avatar;
  final bool isHost;
  final bool isMuted;
  final bool isSpeaking;
  final int level;
  const _Guest(
      {required this.id,
      required this.name,
      required this.avatar,
      required this.isHost,
      required this.isMuted,
      required this.isSpeaking,
      required this.level,});
}

