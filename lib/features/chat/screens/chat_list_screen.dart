import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/chat_controller.dart';

// --- Mock data ----------------------------------------------------------------
final _systemMessages = [
  {
    'id': 'sys_001',
    'type': 'reward',
    'icon': Icons.card_giftcard_rounded,
    'iconColor': const Color(0xFFFF4D8D),
    'title': 'Gift Reward Received!',
    'body':
        'You received 500 coins from the Weekly Star Contest. Tap to claim.',
    'time': DateTime.now().subtract(const Duration(minutes: 5)),
    'unread': true,
    'claimable': true,
    'claimed': false,
    'reward': '500 Coins',
    'expiresIn': 7,
  },
  {
    'id': 'sys_002',
    'type': 'task',
    'icon': Icons.task_alt_rounded,
    'iconColor': const Color(0xFF00C853),
    'title': 'Task Completed!',
    'body': 'You completed "Stream for 60 minutes". Reward: 200 coins.',
    'time': DateTime.now().subtract(const Duration(hours: 1)),
    'unread': true,
    'claimable': true,
    'claimed': false,
    'reward': '200 Coins',
    'expiresIn': 14,
  },
  {
    'id': 'sys_003',
    'type': 'vip',
    'icon': Icons.diamond_rounded,
    'iconColor': const Color(0xFF00BFFF),
    'title': 'VIP Level Up!',
    'body':
        'Congratulations! You have been upgraded to Gold VIP. Enjoy exclusive benefits.',
    'time': DateTime.now().subtract(const Duration(hours: 3)),
    'unread': false,
    'claimable': false,
    'claimed': false,
    'reward': null,
    'expiresIn': null,
  },
  {
    'id': 'sys_004',
    'type': 'event',
    'icon': Icons.celebration_rounded,
    'iconColor': const Color(0xFFFF8C42),
    'title': 'New Event: Double Diamonds',
    'body':
        'This weekend only  earn double diamonds on all gifts sent. Don\'t miss out!',
    'time': DateTime.now().subtract(const Duration(hours: 6)),
    'unread': false,
    'claimable': false,
    'claimed': false,
    'reward': null,
    'expiresIn': null,
  },
  {
    'id': 'sys_005',
    'type': 'income',
    'icon': Icons.monetization_on_rounded,
    'iconColor': const Color(0xFFFFD700),
    'title': 'Income Statement',
    'body':
        'Your earnings for last week: 12,400 pts  \$1.24 USD. View full breakdown.',
    'time': DateTime.now().subtract(const Duration(days: 1)),
    'unread': false,
    'claimable': false,
    'claimed': false,
    'reward': null,
    'expiresIn': null,
  },
  {
    'id': 'sys_006',
    'type': 'follow',
    'icon': Icons.person_add_rounded,
    'iconColor': const Color(0xFF2575FC),
    'title': 'New Follower',
    'body': 'Luna Star ✨ and 23 others started following you today.',
    'time': DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    'unread': false,
    'claimable': false,
    'claimed': false,
    'reward': null,
    'expiresIn': null,
  },
];

final _agencyGroups = [
  {
    'id': 'agency_001',
    'name': 'Star Warriors Agency',
    'avatar': 'https://i.pravatar.cc/150?img=20',
    'lastMessage': 'New event starting tonight at 8PM!',
    'time': DateTime.now().subtract(const Duration(minutes: 30)),
    'unread': 3,
    'members': 24,
  },
];

// Mock call history
final _callHistory = [
  {
    'userId': 'mock_user_002',
    'userName': 'Luna Star',
    'userAvatar': 'https://i.pravatar.cc/150?img=5',
    'type': 'video',
    'direction': 'incoming',
    'missed': false,
    'duration': '12:34',
    'time': DateTime.now().subtract(const Duration(hours: 2)),
  },
  {
    'userId': 'mock_user_003',
    'userName': 'Alex Gamer',
    'userAvatar': 'https://i.pravatar.cc/150?img=8',
    'type': 'voice',
    'direction': 'outgoing',
    'missed': false,
    'duration': '5:20',
    'time': DateTime.now().subtract(const Duration(hours: 5)),
  },
  {
    'userId': 'mock_user_004',
    'userName': 'Sofia',
    'userAvatar': 'https://i.pravatar.cc/150?img=9',
    'type': 'video',
    'direction': 'incoming',
    'missed': true,
    'duration': null,
    'time': DateTime.now().subtract(const Duration(days: 1)),
  },
];

// Mock contact requests
final _contactRequests = [
  {
    'userId': 'req_001',
    'userName': 'Mia Rose',
    'userAvatar': 'https://i.pravatar.cc/150?img=15',
    'mutualFriends': 3,
    'level': 12,
  },
  {
    'userId': 'req_002',
    'userName': 'Jake Thunder',
    'userAvatar': 'https://i.pravatar.cc/150?img=18',
    'mutualFriends': 1,
    'level': 8,
  },
];

// --- Main Screen --------------------------------------------------------------
class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});
  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _searchCtrl = TextEditingController();
  final RxString _searchQuery = ''.obs;
  final RxList<Map<String, dynamic>> _sysMessages =
      RxList.from(_systemMessages);
  final RxList<Map<String, dynamic>> _conversations =
      RxList.from(MockData.chatConversations);
  final RxSet<String> _pinnedChats = <String>{}.obs;
  final RxSet<String> _mutedChats = <String>{}.obs;

  int get _totalUnread {
    final chatUnread = _conversations.fold<int>(
      0,
      (s, c) => s + (c['unreadCount'] as int? ?? 0),
    );
    final sysUnread = _sysMessages.where((m) => m['unread'] == true).length;
    return chatUnread + sysUnread;
  }

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _searchCtrl.addListener(() => _searchQuery.value = _searchCtrl.text);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            _buildSearchBar(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _AllTab(
                    searchQuery: _searchQuery,
                    sysMessages: _sysMessages,
                    conversations: _conversations,
                    pinnedChats: _pinnedChats,
                    mutedChats: _mutedChats,
                    onClaimSys: _claimSystemReward,
                    onMarkRead: _markSysRead,
                    onPin: _togglePin,
                    onMute: _toggleMute,
                    onDelete: _deleteChat,
                    onMarkChatRead: _markChatRead,
                  ),
                  _SystemTab(
                    messages: _sysMessages,
                    onClaim: _claimSystemReward,
                    onMarkRead: _markSysRead,
                  ),
                  _FriendsTab(searchQuery: _searchQuery),
                  _CallsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 4),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
            child: const Text(
              'Messages',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Spacer(),
          Obx(() {
            final count = _totalUnread;
            if (count == 0) return const SizedBox();
            return Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count unread',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            );
          }),
          _TopBtn(
            icon: Icons.group_add_rounded,
            onTap: _showNewGroupSheet,
            badge: 0,
          ),
          const SizedBox(width: 6),
          _TopBtn(
            icon: Icons.people_rounded,
            onTap: _showContactRequests,
            badge: _contactRequests.length,
          ),
          const SizedBox(width: 6),
          _TopBtn(
            icon: Icons.edit_rounded,
            onTap: () => Get.toNamed(AppRoutes.search),
            badge: 0,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: TextField(
          controller: _searchCtrl,
          style: const TextStyle(color: AppColors.white, fontSize: 13),
          decoration: const InputDecoration(
            hintText: 'Search by name or ID...',
            hintStyle: TextStyle(color: AppColors.hintText, fontSize: 13),
            prefixIcon:
                Icon(Icons.search_rounded, color: AppColors.grey, size: 18),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: TabBar(
        controller: _tabCtrl,
        indicatorColor: AppColors.primary,
        indicatorWeight: 2.5,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.grey,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle:
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        tabs: [
          Tab(
            child: Obx(() {
              final unread = _conversations.fold<int>(
                0,
                (s, c) => s + (c['unreadCount'] as int? ?? 0),
              );
              return _TabLabel(label: 'All', badge: unread);
            }),
          ),
          Tab(
            child: Obx(() {
              final unread =
                  _sysMessages.where((m) => m['unread'] == true).length;
              return _TabLabel(label: 'System', badge: unread);
            }),
          ),
          Tab(
            child: _TabLabel(
              label: 'Friends',
              badge: _contactRequests.length,
            ),
          ),
          Tab(
            child: _TabLabel(
              label: 'Calls',
              badge: _callHistory.where((c) => c['missed'] == true).length,
            ),
          ),
        ],
      ),
    );
  }

  void _claimSystemReward(String id) {
    final idx = _sysMessages.indexWhere((m) => (m['id'] as String) == id);
    if (idx < 0) return;
    final updated = Map<String, dynamic>.from(_sysMessages[idx]);
    updated['claimed'] = true;
    updated['unread'] = false;
    _sysMessages[idx] = updated;
    Get.snackbar(
      'Reward Claimed!',
      'Your ${updated['reward']} has been added to your wallet.',
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  void _markSysRead(String id) {
    final idx = _sysMessages.indexWhere((m) => (m['id'] as String?) == id);
    if (idx < 0) return;
    final updated = Map<String, dynamic>.from(_sysMessages[idx]);
    updated['unread'] = false;
    _sysMessages[idx] = updated;
  }

  void _togglePin(String chatId) {
    if (_pinnedChats.contains(chatId)) {
      _pinnedChats.remove(chatId);
    } else {
      _pinnedChats.add(chatId);
    }
  }

  void _toggleMute(String chatId) {
    if (_mutedChats.contains(chatId)) {
      _mutedChats.remove(chatId);
      Get.snackbar(
        'Unmuted',
        'Notifications enabled',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      _mutedChats.add(chatId);
      Get.snackbar(
        'Muted',
        'Notifications disabled',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _deleteChat(String chatId) {
    _conversations.removeWhere((c) => (c['chatId'] as String?) == chatId);
    Get.snackbar(
      'Deleted',
      'Conversation removed',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _markChatRead(String chatId) {
    final idx =
        _conversations.indexWhere((c) => (c['chatId'] as String?) == chatId);
    if (idx < 0) return;
    final updated = Map<String, dynamic>.from(_conversations[idx]);
    updated['unreadCount'] = 0;
    _conversations[idx] = updated;
  }

  void _showNewGroupSheet() {
    Get.bottomSheet(
      _NewGroupSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showContactRequests() {
    Get.bottomSheet(
      _ContactRequestsSheet(requests: _contactRequests),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

// --- Tab label ----------------------------------------------------------------
class _TabLabel extends StatelessWidget {
  final String label;
  final int badge;
  const _TabLabel({required this.label, required this.badge});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        if (badge > 0) ...[
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$badge',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _TopBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int badge;
  const _TopBtn({required this.icon, required this.onTap, required this.badge});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(icon, color: AppColors.white, size: 18),
            ),
            if (badge > 0)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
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
}

// --- All Tab ------------------------------------------------------------------
class _AllTab extends StatelessWidget {
  final RxString searchQuery;
  final RxList<Map<String, dynamic>> sysMessages;
  final RxList<Map<String, dynamic>> conversations;
  final RxSet<String> pinnedChats;
  final RxSet<String> mutedChats;
  final Function(String) onClaimSys;
  final Function(String) onMarkRead;
  final Function(String) onPin;
  final Function(String) onMute;
  final Function(String) onDelete;
  final Function(String) onMarkChatRead;

  const _AllTab({
    required this.searchQuery,
    required this.sysMessages,
    required this.conversations,
    required this.pinnedChats,
    required this.mutedChats,
    required this.onClaimSys,
    required this.onMarkRead,
    required this.onPin,
    required this.onMute,
    required this.onDelete,
    required this.onMarkChatRead,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final q = searchQuery.value.toLowerCase();
      final allChats = conversations.where((c) {
        if (q.isEmpty) return true;
        return (c['userName'] as String).toLowerCase().contains(q);
      }).toList();

      // Sort: pinned first
      allChats.sort((a, b) {
        final aPin = pinnedChats.contains(a['chatId'] as String) ? 0 : 1;
        final bPin = pinnedChats.contains(b['chatId'] as String) ? 0 : 1;
        return aPin.compareTo(bPin);
      });

      return ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          // Active Now stories strip
          _ActiveNowStrip(),
          // System messages card
          _SystemPinnedCard(
            messages: sysMessages,
            onClaim: onClaimSys,
            onMarkRead: onMarkRead,
          ),
          // Agency groups
          if (_agencyGroups.isNotEmpty) ...[
            const _SectionLabel('Agency Groups'),
            ..._agencyGroups.map((g) => _AgencyGroupTile(group: g)),
          ],
          // Customer service
          _CustomerServiceTile(),
          // Chats
          const _SectionLabel('Chats'),
          if (allChats.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No conversations yet',
                  style: TextStyle(color: AppColors.grey),
                ),
              ),
            )
          else
            ...allChats.map(
              (c) => _SwipeableChatTile(
                chat: c,
                isPinned: pinnedChats.contains(c['chatId'] as String),
                isMuted: mutedChats.contains(c['chatId'] as String),
                onPin: () => onPin(c['chatId'] as String),
                onMute: () => onMute(c['chatId'] as String),
                onDelete: () => onDelete(c['chatId'] as String),
                onMarkRead: () => onMarkChatRead(c['chatId'] as String),
              ),
            ),
        ],
      );
    });
  }
}

// --- Active Now Strip ---------------------------------------------------------
class _ActiveNowStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final onlineUsers = MockData.users.where((u) => u.isOnline).toList();
    if (onlineUsers.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            'Active Now',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        SizedBox(
          height: 86,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: onlineUsers.length,
            itemBuilder: (_, i) {
              final u = onlineUsers[i];
              return GestureDetector(
                onTap: () => Get.find<ChatController>()
                    .createOrOpenChat(u.uid, u.displayName, u.avatar),
                child: Container(
                  width: 64,
                  margin: const EdgeInsets.only(right: 8),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: u.isLive
                                    ? AppColors.liveRed
                                    : AppColors.primary,
                                width: 2,
                              ),
                            ),
                            child: ClipOval(
                              child: Image.network(
                                u.avatar,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: AppColors.surface,
                                  child: const Icon(
                                    Icons.person_rounded,
                                    color: AppColors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 1,
                            right: 1,
                            child: Container(
                              width: 13,
                              height: 13,
                              decoration: BoxDecoration(
                                color: u.isLive
                                    ? AppColors.liveRed
                                    : AppColors.online,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.background,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                          if (u.isLive)
                            Positioned(
                              bottom: 1,
                              left: 0,
                              right: 0,
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 1),
                                decoration: const BoxDecoration(
                                  color: AppColors.liveRed,
                                  borderRadius: BorderRadius.vertical(
                                    bottom: Radius.circular(27),
                                  ),
                                ),
                                child: const Text(
                                  'LIVE',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 7,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        u.displayName.split(' ').first,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(color: AppColors.divider, height: 1),
      ],
    );
  }
}

// --- Swipeable Chat Tile ------------------------------------------------------
class _SwipeableChatTile extends StatelessWidget {
  final Map<String, dynamic> chat;
  final bool isPinned;
  final bool isMuted;
  final VoidCallback onPin;
  final VoidCallback onMute;
  final VoidCallback onDelete;
  final VoidCallback onMarkRead;

  const _SwipeableChatTile({
    required this.chat,
    required this.isPinned,
    required this.isMuted,
    required this.onPin,
    required this.onMute,
    required this.onDelete,
    required this.onMarkRead,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(chat['chatId'] as String),
      background: _SwipeAction(
        color: AppColors.primary.withValues(alpha: 0.15),
        icon: isPinned ? Icons.push_pin_outlined : Icons.push_pin_rounded,
        label: isPinned ? 'Unpin' : 'Pin',
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: _SwipeAction(
        color: AppColors.error.withValues(alpha: 0.15),
        icon: Icons.delete_rounded,
        label: 'Delete',
        alignment: Alignment.centerRight,
      ),
      confirmDismiss: (dir) async {
        if (dir == DismissDirection.startToEnd) {
          onPin();
          return false;
        } else {
          onDelete();
          return false;
        }
      },
      child: _ChatTile(
        chat: chat,
        isPinned: isPinned,
        isMuted: isMuted,
        onLongPress: () => _showChatOptions(context),
      ),
    );
  }

  void _showChatOptions(BuildContext context) {
    HapticFeedback.lightImpact();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              leading: Icon(
                isPinned ? Icons.push_pin_outlined : Icons.push_pin_rounded,
                color: AppColors.primary,
              ),
              title: Text(
                isPinned ? 'Unpin Chat' : 'Pin Chat',
                style: const TextStyle(color: AppColors.white),
              ),
              onTap: () {
                Get.back();
                onPin();
              },
            ),
            ListTile(
              leading: Icon(
                isMuted
                    ? Icons.notifications_rounded
                    : Icons.notifications_off_rounded,
                color: AppColors.warning,
              ),
              title: Text(
                isMuted ? 'Unmute' : 'Mute Notifications',
                style: const TextStyle(color: AppColors.white),
              ),
              onTap: () {
                Get.back();
                onMute();
              },
            ),
            ListTile(
              leading: const Icon(Icons.mark_chat_read_rounded,
                  color: AppColors.info),
              title: const Text(
                'Mark as Read',
                style: TextStyle(color: AppColors.white),
              ),
              onTap: () {
                Get.back();
                onMarkRead();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_rounded, color: AppColors.error),
              title: const Text(
                'Delete Chat',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () {
                Get.back();
                onDelete();
              },
            ),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }
}

class _SwipeAction extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final Alignment alignment;
  const _SwipeAction({
    required this.color,
    required this.icon,
    required this.label,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.white, size: 22),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Chat Tile ----------------------------------------------------------------
class _ChatTile extends StatelessWidget {
  final Map<String, dynamic> chat;
  final bool isPinned;
  final bool isMuted;
  final VoidCallback onLongPress;

  const _ChatTile({
    required this.chat,
    required this.isPinned,
    required this.isMuted,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final unread = chat['unreadCount'] as int? ?? 0;
    final isOnline = chat['isOnline'] as bool? ?? false;

    return Material(
      color: isPinned
          ? AppColors.primary.withValues(alpha: 0.04)
          : AppColors.transparent,
      child: InkWell(
        onTap: () => Get.toNamed(
          AppRoutes.chat,
          arguments: {
            'chatId': chat['chatId'],
            'otherUserId': chat['userId'],
            'otherUserName': chat['userName'],
            'otherUserAvatar': chat['userAvatar'],
          },
        ),
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.divider, width: 0.5),
            ),
          ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar
            Stack(
              children: [
                ClipOval(
                  child: Image.network(
                    chat['userAvatar'] as String,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 50,
                      height: 50,
                      color: AppColors.surface,
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.grey,
                      ),
                    ),
                  ),
                ),
                if (isOnline)
                  Positioned(
                    bottom: 1,
                    right: 1,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.online,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.background, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (isPinned)
                        const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.push_pin_rounded,
                            color: AppColors.primary,
                            size: 12,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          chat['userName'] as String,
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight:
                                unread > 0 ? FontWeight.w700 : FontWeight.w600,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isMuted)
                        const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Icon(
                            Icons.notifications_off_rounded,
                            color: AppColors.grey,
                            size: 13,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    chat['lastMessage'] as String,
                    style: TextStyle(
                      color: unread > 0
                          ? AppColors.white
                          : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight:
                          unread > 0 ? FontWeight.w500 : FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _timeAgo(chat['lastMessageTime']),
                  style: const TextStyle(color: AppColors.grey, fontSize: 10),
                ),
                if (unread > 0) ...[
                  const SizedBox(height: 4),
                  Container(
                    constraints:
                        const BoxConstraints(minWidth: 18, minHeight: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Center(
                      child: Text(
                        unread > 99 ? '99+' : '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ));
  }
}

// --- System Pinned Card -------------------------------------------------------
class _SystemPinnedCard extends StatelessWidget {
  final RxList<Map<String, dynamic>> messages;
  final Function(String) onClaim;
  final Function(String) onMarkRead;

  const _SystemPinnedCard({
    required this.messages,
    required this.onClaim,
    required this.onMarkRead,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final unread =
          messages.where((m) => (m['unread'] as bool?) == true).length;
      final claimable = messages
          .where((m) =>
              (m['claimable'] as bool?) == true &&
              (m['claimed'] as bool?) == false)
          .length;

      return GestureDetector(
        onTap: () => Get.bottomSheet(
          _SystemMessagesSheet(
            messages: messages,
            onClaim: onClaim,
            onMarkRead: onMarkRead,
          ),
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
        ),
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 12, 14, 4),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: unread > 0
                  ? AppColors.primary.withValues(alpha: 0.4)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'System Messages',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        if (unread > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$unread',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      claimable > 0
                          ? '🎁 $claimable reward${claimable > 1 ? 's' : ''} waiting to be claimed!'
                          : messages.isNotEmpty
                              ? messages.first['body'] as String
                              : 'No new messages',
                      style: TextStyle(
                        color: claimable > 0
                            ? AppColors.coinGold
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight:
                            claimable > 0 ? FontWeight.w600 : FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _timeAgo(
                        messages.isNotEmpty ? messages.first['time'] : null),
                    style: const TextStyle(color: AppColors.grey, fontSize: 10),
                  ),
                  if (claimable > 0) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Claim',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}

// --- System Messages Sheet ----------------------------------------------------
class _SystemMessagesSheet extends StatelessWidget {
  final RxList<Map<String, dynamic>> messages;
  final Function(String) onClaim;
  final Function(String) onMarkRead;

  const _SystemMessagesSheet({
    required this.messages,
    required this.onClaim,
    required this.onMarkRead,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'System Messages',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.grey,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: Obx(
              () => ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: messages.length,
                itemBuilder: (_, i) {
                  final msg = messages[i];
                  return _SystemMessageCard(
                    message: msg,
                    onClaim: () => onClaim(msg['id'] as String),
                    onTap: () => onMarkRead(msg['id'] as String),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- System Message Card ------------------------------------------------------
class _SystemMessageCard extends StatelessWidget {
  final Map<String, dynamic> message;
  final VoidCallback onClaim;
  final VoidCallback onTap;

  const _SystemMessageCard({
    required this.message,
    required this.onClaim,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUnread = message['unread'] as bool? ?? false;
    final isClaimable = message['claimable'] as bool? ?? false;
    final isClaimed = message['claimed'] as bool? ?? false;
    final expiresIn = message['expiresIn'] as int?;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUnread
              ? AppColors.primary.withValues(alpha: 0.06)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isUnread
                ? AppColors.primary.withValues(alpha: 0.25)
                : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color:
                        (message['iconColor'] as Color).withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    message['icon'] as IconData,
                    color: message['iconColor'] as Color,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              message['title'] as String,
                              style: TextStyle(
                                color: AppColors.white,
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isUnread)
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      Text(
                        _timeAgo(message['time']),
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message['body'] as String,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
            if (isClaimable) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.coinGold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.coinGold.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          color: AppColors.coinGold,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          message['reward'] as String,
                          style: const TextStyle(
                            color: AppColors.coinGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (expiresIn != null) ...[
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          color: AppColors.warning,
                          size: 11,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'Expires in $expiresIn days',
                          style: const TextStyle(
                            color: AppColors.warning,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const Spacer(),
                  isClaimed
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Claimed',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : GestureDetector(
                          onTap: onClaim,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.goldGradient,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.coinGold.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Text(
                              'Claim Now',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// --- Agency Group Tile --------------------------------------------------------
class _AgencyGroupTile extends StatelessWidget {
  final Map<String, dynamic> group;
  const _AgencyGroupTile({required this.group});

  @override
  Widget build(BuildContext context) {
    final unread = group['unread'] as int? ?? 0;
    return GestureDetector(
      onTap: () => Get.toNamed(
        AppRoutes.chat,
        arguments: {
          'chatId': group['id'],
          'otherUserId': group['id'],
          'otherUserName': group['name'],
          'otherUserAvatar': group['avatar'],
          'isGroup': true,
        },
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: unread > 0
                ? AppColors.primary.withValues(alpha: 0.3)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                ClipOval(
                  child: Image.network(
                    group['avatar'] as String,
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 46,
                      height: 46,
                      color: AppColors.card,
                      child: const Icon(
                        Icons.groups_rounded,
                        color: AppColors.grey,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: AppColors.background, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.groups_rounded,
                      color: Colors.white,
                      size: 8,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          group['name'] as String,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${group['members']} members',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    group['lastMessage'] as String,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _timeAgo(group['time']),
                  style: const TextStyle(color: AppColors.grey, fontSize: 10),
                ),
                if (unread > 0) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$unread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- Customer Service Tile ----------------------------------------------------
class _CustomerServiceTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.snackbar(
        '🎧 Customer Service',
        'Connecting you to support...',
        backgroundColor: AppColors.info,
        colorText: Colors.white,
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                gradient: AppColors.pkGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer Service',
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Get help from the support team',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppColors.info.withValues(alpha: 0.4)),
              ),
              child: const Text(
                'Chat',
                style: TextStyle(
                  color: AppColors.info,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Section Label ------------------------------------------------------------
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      );
}

// --- System Tab ---------------------------------------------------------------
class _SystemTab extends StatelessWidget {
  final RxList<Map<String, dynamic>> messages;
  final Function(String) onClaim;
  final Function(String) onMarkRead;

  const _SystemTab({
    required this.messages,
    required this.onClaim,
    required this.onMarkRead,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: messages.length,
        itemBuilder: (_, i) {
          final msg = messages[i];
          return _SystemMessageCard(
            message: msg,
            onClaim: () => onClaim(msg['id'] as String),
            onTap: () => onMarkRead(msg['id'] as String),
          );
        },
      ),
    );
  }
}

// --- Friends Tab --------------------------------------------------------------
class _FriendsTab extends StatelessWidget {
  final RxString searchQuery;
  const _FriendsTab({required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final q = searchQuery.value.toLowerCase();
      final users = MockData.users.where((u) {
        if (q.isEmpty) return true;
        return u.displayName.toLowerCase().contains(q) ||
            u.username.toLowerCase().contains(q);
      }).toList();

      return ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Nearby users suggestion
          _NearbyUsersCard(),
          const _SectionLabel('All Friends'),
          ...users.map(
            (u) => ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: Stack(
                children: [
                  ClipOval(
                    child: Image.network(
                      u.avatar,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 48,
                        height: 48,
                        color: AppColors.surface,
                        child: const Icon(
                          Icons.person_rounded,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ),
                  if (u.isOnline)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: AppColors.online,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.background,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              title: Row(
                children: [
                  Flexible(
                    child: Text(
                      u.displayName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (u.isVerified) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.primary,
                      size: 13,
                    ),
                  ],
                  if (u.isLive) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'LIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              subtitle: Text(
                u.isOnline ? 'Online' : 'Offline',
                style: TextStyle(
                  color: u.isOnline ? AppColors.online : AppColors.grey,
                  fontSize: 11,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => Get.find<ChatController>()
                        .createOrOpenChat(u.uid, u.displayName, u.avatar),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Chat',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => Get.toNamed(
                      AppRoutes.userProfile,
                      arguments: {'userId': u.uid},
                    ),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.grey,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
}

// --- Nearby Users Card --------------------------------------------------------
class _NearbyUsersCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.nearby),
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 8, 14, 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0D2137), Color(0xFF1A3A5C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: const Color(0xFF2196F3).withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: Color(0xFF2196F3),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'People Nearby',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Discover users near your location',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.grey),
          ],
        ),
      ),
    );
  }
}

// --- Calls Tab ----------------------------------------------------------------
class _CallsTab extends StatelessWidget {
  void _showCallContactPicker(BuildContext context, {required bool isVideo}) {
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  Icon(
                    isVideo ? Icons.videocam_rounded : Icons.call_rounded,
                    color: isVideo ? AppColors.info : AppColors.success,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isVideo ? 'Video Call' : 'Voice Call',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: const Icon(Icons.close_rounded,
                        color: AppColors.grey, size: 20),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.border, height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: MockData.users.length,
                itemBuilder: (_, i) {
                  final u = MockData.users[i];
                  return ListTile(
                    leading: ClipOval(
                      child: Image.network(u.avatar,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                              width: 44,
                              height: 44,
                              color: AppColors.surface,
                              child: const Icon(Icons.person_rounded,
                                  color: AppColors.grey))),
                    ),
                    title: Text(u.displayName,
                        style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      u.isOnline ? 'Online' : 'Offline',
                      style: TextStyle(
                          color: u.isOnline ? AppColors.online : AppColors.grey,
                          fontSize: 11),
                    ),
                    trailing: GestureDetector(
                      onTap: () {
                        Get.back();
                        Get.snackbar(
                          isVideo ? 'Video Call' : 'Voice Call',
                          'Calling ${u.displayName}...',
                          backgroundColor:
                              isVideo ? AppColors.info : AppColors.success,
                          colorText: Colors.white,
                        );
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: (isVideo ? AppColors.info : AppColors.success)
                              .withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color:
                                  (isVideo ? AppColors.info : AppColors.success)
                                      .withValues(alpha: 0.4)),
                        ),
                        child: Icon(
                          isVideo ? Icons.videocam_rounded : Icons.call_rounded,
                          color: isVideo ? AppColors.info : AppColors.success,
                          size: 18,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        // Quick call buttons
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _showCallContactPicker(context, isVideo: true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.info.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.videocam_rounded,
                          color: AppColors.info,
                          size: 24,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Video Call',
                          style: TextStyle(
                            color: AppColors.info,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => _showCallContactPicker(context, isVideo: false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.call_rounded,
                          color: AppColors.success,
                          size: 24,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Voice Call',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const _SectionLabel('Recent Calls'),
        ..._callHistory.map((call) => _CallHistoryTile(call: call)),
        if (_callHistory.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                'No recent calls',
                style: TextStyle(color: AppColors.grey),
              ),
            ),
          ),
      ],
    );
  }
}

class _CallHistoryTile extends StatelessWidget {
  final Map<String, dynamic> call;
  const _CallHistoryTile({required this.call});

  @override
  Widget build(BuildContext context) {
    final missed = call['missed'] as bool;
    final isVideo = call['type'] == 'video';
    final isOutgoing = call['direction'] == 'outgoing';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Stack(
        children: [
          ClipOval(
            child: Image.network(
              call['userAvatar'] as String,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 48,
                height: 48,
                color: AppColors.surface,
                child: const Icon(Icons.person_rounded, color: AppColors.grey),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: isVideo ? AppColors.info : AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.background, width: 1.5),
              ),
              child: Icon(
                isVideo ? Icons.videocam_rounded : Icons.call_rounded,
                color: Colors.white,
                size: 10,
              ),
            ),
          ),
        ],
      ),
      title: Text(
        call['userName'] as String,
        style: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Row(
        children: [
          Icon(
            isOutgoing ? Icons.call_made_rounded : Icons.call_received_rounded,
            color: missed ? AppColors.error : AppColors.success,
            size: 13,
          ),
          const SizedBox(width: 4),
          Text(
            missed ? 'Missed' : (call['duration'] as String? ?? ''),
            style: TextStyle(
              color: missed ? AppColors.error : AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _timeAgo(call['time']),
            style: const TextStyle(color: AppColors.grey, fontSize: 11),
          ),
        ],
      ),
      trailing: GestureDetector(
        onTap: () => Get.snackbar(
          isVideo ? 'Video Call' : 'Voice Call',
          'Calling ${call['userName']}...',
          backgroundColor: isVideo ? AppColors.info : AppColors.success,
          colorText: Colors.white,
        ),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: (isVideo ? AppColors.info : AppColors.success)
                .withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(
              color: (isVideo ? AppColors.info : AppColors.success)
                  .withValues(alpha: 0.3),
            ),
          ),
          child: Icon(
            isVideo ? Icons.videocam_rounded : Icons.call_rounded,
            color: isVideo ? AppColors.info : AppColors.success,
            size: 18,
          ),
        ),
      ),
    );
  }
}

// --- New Group Sheet ----------------------------------------------------------
class _NewGroupSheet extends StatefulWidget {
  @override
  State<_NewGroupSheet> createState() => _NewGroupSheetState();
}

class _NewGroupSheetState extends State<_NewGroupSheet> {
  final _nameCtrl = TextEditingController();
  final Set<String> _selected = {};

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.group_add_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'New Group Chat',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.grey,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _nameCtrl,
              style: const TextStyle(color: AppColors.white),
              decoration: InputDecoration(
                hintText: 'Group name...',
                hintStyle: const TextStyle(color: AppColors.hintText),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon:
                    const Icon(Icons.group_rounded, color: AppColors.grey),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const _SectionLabel('Select Members'),
          Expanded(
            child: ListView.builder(
              itemCount: MockData.users.length,
              itemBuilder: (_, i) {
                final u = MockData.users[i];
                final sel = _selected.contains(u.uid);
                return ListTile(
                  leading: ClipOval(
                    child: Image.network(
                      u.avatar,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 44,
                        height: 44,
                        color: AppColors.surface,
                        child: const Icon(
                          Icons.person_rounded,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    u.displayName,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: sel ? AppColors.primary : AppColors.border,
                        width: 2,
                      ),
                    ),
                    child: sel
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 14,
                          )
                        : null,
                  ),
                  onTap: () => setState(() {
                    if (sel) {
                      _selected.remove(u.uid);
                    } else {
                      _selected.add(u.uid);
                    }
                  }),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              MediaQuery.of(context).padding.bottom + 16,
            ),
            child: GestureDetector(
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Group Created',
                  'Group chat created successfully!',
                  backgroundColor: AppColors.success,
                  colorText: Colors.white,
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Create Group (${_selected.length} selected)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Contact Requests Sheet ---------------------------------------------------
class _ContactRequestsSheet extends StatefulWidget {
  final List<Map<String, dynamic>> requests;
  const _ContactRequestsSheet({required this.requests});

  @override
  State<_ContactRequestsSheet> createState() => _ContactRequestsSheetState();
}

class _ContactRequestsSheetState extends State<_ContactRequestsSheet> {
  late List<Map<String, dynamic>> _requests;

  @override
  void initState() {
    super.initState();
    _requests = List.from(widget.requests);
  }

  void _accept(int i) {
    final name = _requests[i]['userName'] as String;
    setState(() => _requests.removeAt(i));
    Get.snackbar(
      '✅ Accepted',
      '$name is now your friend!',
      backgroundColor: AppColors.success,
      colorText: Colors.white,
    );
  }

  void _decline(int i) {
    setState(() => _requests.removeAt(i));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.person_add_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Friend Requests (${_requests.length})',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.grey,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: _requests.isEmpty
                ? const Center(
                    child: Text(
                      'No pending requests',
                      style: TextStyle(color: AppColors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _requests.length,
                    itemBuilder: (_, i) {
                      final req = _requests[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            ClipOval(
                              child: Image.network(
                                req['userAvatar'] as String,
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
                                    req['userName'] as String,
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${req['mutualFriends']} mutual friends · Lv.${req['level']}',
                                    style: const TextStyle(
                                      color: AppColors.grey,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              children: [
                                GestureDetector(
                                  onTap: () => _accept(i),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.primaryGradient,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Accept',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                GestureDetector(
                                  onTap: () => _decline(i),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.card,
                                      borderRadius: BorderRadius.circular(8),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    child: const Text(
                                      'Decline',
                                      style: TextStyle(
                                        color: AppColors.grey,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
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
                  ),
          ),
        ],
      ),
    );
  }
}

// --- Helpers ------------------------------------------------------------------
String _timeAgo(dynamic time) {
  if (time == null) return '';
  final dt = time is DateTime ? time : DateTime.now();
  final diff = DateTime.now().difference(dt);
  if (diff.inSeconds < 60) return 'now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  if (diff.inDays < 7) return '${diff.inDays}d';
  return '${dt.month}/${dt.day}';
}

// ignore: unused_element
String _fmtNum(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return '$n';
}
