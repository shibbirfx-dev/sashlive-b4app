import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

// --- Family Chat Screen -------------------------------------------------------
class FamilyChatScreen extends StatefulWidget {
  const FamilyChatScreen({super.key});
  @override
  State<FamilyChatScreen> createState() => _FamilyChatScreenState();
}

class _FamilyChatScreenState extends State<FamilyChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _focusNode = FocusNode();
  bool _showEmoji = false;

  final _family = MockData.families.first;

  final RxList<_FamilyMsg> _messages = <_FamilyMsg>[
    _FamilyMsg(
      id: '1',
      senderId: 'mock_user_002',
      senderName: 'Luna Star',
      senderAvatar: 'https://i.pravatar.cc/150?img=5',
      content: 'Welcome to Star Warriors family chat! ✨',
      type: 'text',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    _FamilyMsg(
      id: '2',
      senderId: 'mock_user_003',
      senderName: 'Alex Gamer',
      senderAvatar: 'https://i.pravatar.cc/150?img=8',
      content: 'Let\'s climb the family rankings this week! 🏆',
      type: 'text',
      createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
    ),
    _FamilyMsg(
      id: '3',
      senderId: 'mock_user_004',
      senderName: 'Sofia',
      senderAvatar: 'https://i.pravatar.cc/150?img=9',
      content: 'I\'ll be streaming tonight at 8PM, come support! 🎙️',
      type: 'text',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    _FamilyMsg(
      id: '4',
      senderId: 'mock_user_005',
      senderName: 'Kai',
      senderAvatar: 'https://i.pravatar.cc/150?img=12',
      content: 'Family war starts tomorrow! Let\'s go! ⚔️',
      type: 'text',
      createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
    ),
    _FamilyMsg(
      id: '5',
      senderId: 'mock_user_002',
      senderName: 'Luna Star',
      senderAvatar: 'https://i.pravatar.cc/150?img=5',
      content: 'Remember: top gifter this week gets a special badge! 🏅',
      type: 'announcement',
      createdAt: DateTime.now().subtract(const Duration(minutes: 20)),
    ),
    _FamilyMsg(
      id: '6',
      senderId: 'mock_user_001',
      senderName: 'Demo User',
      senderAvatar: 'https://i.pravatar.cc/150?img=1',
      content: 'Ready to grind! Let\'s win this! 🔥',
      type: 'text',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
  ].obs;

  static const _emojis = [
    '😊', '😍', '🔥', '🏆', '✨', '💎', '⚔️', '🎤', '🎧', '🎮',
    '❤️', '🌟', '🎉', '🎁', '🚀', '💪', '🙏', '💯', '🌈', '👑'
  ];

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _messages.add(_FamilyMsg(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: MockData.currentUser.uid,
      senderName: MockData.currentUser.displayName,
      senderAvatar: MockData.currentUser.avatar,
      content: text,
      type: 'text',
      createdAt: DateTime.now(),
    ));
    _msgCtrl.clear();
    setState(() => _showEmoji = false);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navBar,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        titleSpacing: 0,
        title: GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.family),
          child: Row(
            children: [
              UserAvatar(url: _family.logoUrl ?? '', size: 36),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_family.name,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Poppins',
                      )),
                  Text('${_family.memberCount} members • Lv.${_family.level}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontFamily: 'Poppins',
                      )),
                ],
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events_rounded, color: AppColors.rankGold),
            onPressed: () => Get.toNamed(AppRoutes.familyLeaderboard),
          ),
          IconButton(
            icon: const Icon(Icons.people_rounded, color: AppColors.white),
            onPressed: () => _showMembersSheet(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Family stats banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
            ),
            child: Row(
              children: [
                _FamilyStat('Weekly', _fmt(_family.weeklyCoins), AppColors.primary),
                const SizedBox(width: 24),
                _FamilyStat('Rank', '#${_family.rank}', AppColors.rankGold),
                const SizedBox(width: 24),
                _FamilyStat('Members', '${_family.memberCount}', AppColors.success),
                const Spacer(),
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.familyLeaderboard),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 8)
                      ],
                    ),
                    child: const Text('Rankings',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Poppins',
                        )),
                  ),
                ),
              ],
            ),
          ),
          // Messages
          Expanded(
            child: Obx(() => ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  physics: const BouncingScrollPhysics(),
                  itemCount: _messages.length,
                  itemBuilder: (_, i) {
                    final msg = _messages[i];
                    final isMe = msg.senderId == MockData.currentUser.uid;
                    final isAnnouncement = msg.type == 'announcement';

                    if (isAnnouncement) {
                      return _AnnouncementBubble(msg: msg);
                    }

                    return _MessageBubble(msg: msg, isMe: isMe);
                  },
                )),
          ),
          // Emoji panel
          if (_showEmoji)
            Container(
              height: 180,
              color: AppColors.surface,
              padding: const EdgeInsets.all(12),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _emojis.length,
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () {
                    _msgCtrl.text += _emojis[i];
                    _msgCtrl.selection = TextSelection.fromPosition(
                        TextPosition(offset: _msgCtrl.text.length));
                  },
                  child: Center(
                    child: Text(_emojis[i], style: const TextStyle(fontSize: 26)),
                  ),
                ),
              ),
            ),
          // Input bar
          Container(
            padding: EdgeInsets.fromLTRB(12, 10, 12, MediaQuery.of(context).padding.bottom + 10),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    if (_showEmoji) {
                      _focusNode.requestFocus();
                    } else {
                      _focusNode.unfocus();
                    }
                    setState(() => _showEmoji = !_showEmoji);
                  },
                  icon: Icon(
                    _showEmoji ? Icons.keyboard_rounded : Icons.emoji_emotions_outlined,
                    color: AppColors.grey,
                    size: 26,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    focusNode: _focusNode,
                    style: const TextStyle(color: AppColors.white, fontSize: 14, fontFamily: 'Poppins'),
                    onTap: () => setState(() => _showEmoji = false),
                    decoration: InputDecoration(
                      hintText: 'Message family...',
                      hintStyle: const TextStyle(color: AppColors.hintText, fontSize: 14, fontFamily: 'Poppins'),
                      filled: true,
                      fillColor: AppColors.inputFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMembersSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  Text('Members (${_family.memberCount})',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Poppins',
                      )),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.grey),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.border, height: 1),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: MockData.users.length,
                itemBuilder: (_, i) {
                  final u = MockData.users[i];
                  final isOwner = i == 0;
                  final isAdmin = i == 1;
                  return ListTile(
                    leading: UserAvatar(url: u.avatar, size: 44, isOnline: u.isOnline),
                    title: Text(u.displayName,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          fontFamily: 'Poppins',
                        )),
                    subtitle: Text(
                      isOwner ? '👑 Owner' : isAdmin ? '🛡️ Admin' : 'Member',
                      style: TextStyle(
                        color: isOwner ? AppColors.rankGold : isAdmin ? AppColors.primary : AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    trailing: GestureDetector(
                      onTap: () {
                        Get.back();
                        _msgCtrl.text += '@${u.displayName} ';
                        _focusNode.requestFocus();
                        _msgCtrl.selection = TextSelection.fromPosition(TextPosition(offset: _msgCtrl.text.length));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Text('@Mention',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Poppins',
                            )),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _FamilyStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _FamilyStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w900,
                fontFamily: 'Poppins',
              )),
          Text(label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
              )),
        ],
      );
}

class _MessageBubble extends StatelessWidget {
  final _FamilyMsg msg;
  final bool isMe;
  const _MessageBubble({required this.msg, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            UserAvatar(url: msg.senderAvatar, size: 32),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isMe)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4, left: 4),
                    child: Text(msg.senderName,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Poppins',
                        )),
                  ),
                Container(
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: isMe ? AppColors.primaryGradient : null,
                    color: isMe ? null : AppColors.inputFill,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isMe ? 16 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 16),
                    ),
                  ),
                  child: Text(msg.content,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 14,
                        height: 1.4,
                        fontFamily: 'Poppins',
                      )),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
                  child: Text(_timeAgo(msg.createdAt),
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 10,
                        fontFamily: 'Poppins',
                      )),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.month}/${dt.day}';
  }
}

class _AnnouncementBubble extends StatelessWidget {
  final _FamilyMsg msg;
  const _AnnouncementBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.rankGold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.rankGold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.campaign_rounded, color: AppColors.rankGold, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('OFFICIAL ANNOUNCEMENT',
                    style: TextStyle(
                      color: AppColors.rankGold,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                      fontFamily: 'Poppins',
                    )),
                const SizedBox(height: 4),
                Text(msg.content,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FamilyMsg {
  final String id, senderId, senderName, senderAvatar, content, type;
  final DateTime createdAt;
  const _FamilyMsg({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderAvatar,
    required this.content,
    required this.type,
    required this.createdAt,
  });
}
