import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Live Viewer Interaction Screen ------------------------------------------
class LiveViewerInteractionScreen extends StatefulWidget {
  const LiveViewerInteractionScreen({super.key});
  @override
  State<LiveViewerInteractionScreen> createState() =>
      _LiveViewerInteractionScreenState();
}

class _LiveViewerInteractionScreenState
    extends State<LiveViewerInteractionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _commentCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _isLiking = false;
  int _likeCount = 4821;
  int _viewerCount = 1247;
  bool _isFollowing = false;
  bool _isMuted = false;
  String _selectedReaction = '';
  Timer? _likeTimer;

  final _comments = <_Comment>[
    _Comment(
      'Luna Star',
      'https://i.pravatar.cc/150?img=5',
      'Omg this is amazing! ??',
      DateTime.now().subtract(const Duration(seconds: 30)),
      1,
    ),
    _Comment(
      'Alex Gamer',
      'https://i.pravatar.cc/150?img=8',
      'Love your energy today!',
      DateTime.now().subtract(const Duration(seconds: 45)),
      2,
    ),
    _Comment(
      'Sofia',
      'https://i.pravatar.cc/150?img=9',
      'Can you play my request? ??',
      DateTime.now().subtract(const Duration(minutes: 1)),
      3,
    ),
    _Comment(
      'Kai ??',
      'https://i.pravatar.cc/150?img=12',
      'First time watching, already a fan!',
      DateTime.now().subtract(const Duration(minutes: 2)),
      4,
    ),
    _Comment(
      'Mia ??',
      'https://i.pravatar.cc/150?img=15',
      '??????',
      DateTime.now().subtract(const Duration(minutes: 3)),
      5,
    ),
    _Comment(
      'Jake ??',
      'https://i.pravatar.cc/150?img=20',
      'You\'re so talented!',
      DateTime.now().subtract(const Duration(minutes: 4)),
      6,
    ),
    _Comment(
      'Zara ?',
      'https://i.pravatar.cc/150?img=25',
      'Sending you all my love ??',
      DateTime.now().subtract(const Duration(minutes: 5)),
      7,
    ),
  ];

  static const _reactions = ['??', '??', '??', '??', '??', '??', '??', '??'];
  static const _quickReplies = [
    'Thank you! ??',
    'Love you all! ??',
    'Stay tuned! ??',
    'You\'re amazing! ?',
    'Coming up next! ??',
    'Let\'s go! ??',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _startAutoComments();
  }

  void _startAutoComments() {
    Timer.periodic(const Duration(seconds: 4), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final names = [
        'User${_comments.length + 100}',
        'Fan${_comments.length + 200}',
      ];
      final msgs = ['??????', 'So good!', 'Amazing!', '????', 'Love this!'];
      setState(() {
        _comments.add(
          _Comment(
            names[_comments.length % 2],
            'https://i.pravatar.cc/150?img=${30 + _comments.length % 20}',
            msgs[_comments.length % msgs.length],
            DateTime.now(),
            _comments.length + 1,
          ),
        );
        _viewerCount += (_comments.length % 3 == 0) ? 1 : 0;
      });
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendComment() {
    if (_commentCtrl.text.trim().isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() {
      _comments.add(
        _Comment(
          'You',
          'https://i.pravatar.cc/150?img=1',
          _commentCtrl.text.trim(),
          DateTime.now(),
          _comments.length + 1,
          isOwn: true,
        ),
      );
    });
    _commentCtrl.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _tapLike() {
    HapticFeedback.lightImpact();
    setState(() {
      _isLiking = true;
      _likeCount++;
    });
    _likeTimer?.cancel();
    _likeTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _isLiking = false);
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _commentCtrl.dispose();
    _scrollCtrl.dispose();
    _likeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          tooltip: 'Back',
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '?? Live Interaction',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',
              ),
            ),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.liveRed,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '$_viewerCount watching',
                  style: const TextStyle(color: AppColors.grey, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Mute',
            icon: Icon(
              _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              color: AppColors.white,
            ),
            onPressed: () => setState(() => _isMuted = !_isMuted),
          ),
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.share_rounded, color: AppColors.white),
            onPressed: () => Get.snackbar(
              'Share',
              'Share link copied!',
              backgroundColor: AppColors.surface,
              colorText: AppColors.white,
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          tabs: const [
            Tab(text: '?? Chat'),
            Tab(text: '?? Gifts'),
            Tab(text: '?? Viewers'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _ChatTab(
            comments: _comments,
            scrollCtrl: _scrollCtrl,
            commentCtrl: _commentCtrl,
            onSend: _sendComment,
            quickReplies: _quickReplies,
            reactions: _reactions,
            selectedReaction: _selectedReaction,
            onReaction: (r) => setState(() => _selectedReaction = r),
            likeCount: _likeCount,
            isLiking: _isLiking,
            onLike: _tapLike,
            isFollowing: _isFollowing,
            onFollow: () => setState(() => _isFollowing = !_isFollowing),
          ),
          const _GiftsTab(),
          const _ViewersTab(),
        ],
      ),
    );
  }
}

// --- Chat Tab -----------------------------------------------------------------
class _ChatTab extends StatelessWidget {
  final List<_Comment> comments;
  final ScrollController scrollCtrl;
  final TextEditingController commentCtrl;
  final VoidCallback onSend;
  final List<String> quickReplies;
  final List<String> reactions;
  final String selectedReaction;
  final ValueChanged<String> onReaction;
  final int likeCount;
  final bool isLiking;
  final VoidCallback onLike;
  final bool isFollowing;
  final VoidCallback onFollow;

  const _ChatTab({
    required this.comments,
    required this.scrollCtrl,
    required this.commentCtrl,
    required this.onSend,
    required this.quickReplies,
    required this.reactions,
    required this.selectedReaction,
    required this.onReaction,
    required this.likeCount,
    required this.isLiking,
    required this.onLike,
    required this.isFollowing,
    required this.onFollow,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Reactions bar
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: reactions.length,
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => onReaction(reactions[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: selectedReaction == reactions[i]
                      ? AppColors.primary.withValues(alpha: 0.2)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selectedReaction == reactions[i]
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: Text(reactions[i], style: const TextStyle(fontSize: 18)),
              ),
            ),
          ),
        ),
        // Comments list
        Expanded(
          child: ListView.builder(
            controller: scrollCtrl,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: comments.length,
            itemBuilder: (_, i) => _CommentBubble(comment: comments[i]),
          ),
        ),
        // Quick replies
        SizedBox(
          height: 36,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: quickReplies.length,
            itemBuilder: (_, i) => GestureDetector(
              onTap: () {
                commentCtrl.text = quickReplies[i];
                onSend();
              },
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  quickReplies[i],
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Input bar
        Padding(
          padding: EdgeInsets.fromLTRB(
            12,
            0,
            12,
            MediaQuery.of(context).padding.bottom + 8,
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.inputFill,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: commentCtrl,
                    style:
                        const TextStyle(color: AppColors.white, fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: 'Say something...',
                      hintStyle:
                          TextStyle(color: AppColors.hintText, fontSize: 13),
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    onSubmitted: (_) => onSend(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onLike,
                child: AnimatedScale(
                  scale: isLiking ? 1.3 : 1.0,
                  duration: const Duration(milliseconds: 150),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.4)),
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.error,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onSend,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CommentBubble extends StatelessWidget {
  final _Comment comment;
  const _CommentBubble({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundImage: NetworkImage(comment.avatar),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.username,
                      style: TextStyle(
                        color: comment.isOwn
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _timeAgo(comment.time),
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: comment.isOwn
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: comment.isOwn
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    comment.text,
                    style:
                        const TextStyle(color: AppColors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    return '${diff.inHours}h';
  }
}

// --- Gifts Tab ----------------------------------------------------------------
class _GiftsTab extends StatelessWidget {
  const _GiftsTab();

  static const _recentGifts = [
    _GiftEntry(
      'Luna Star',
      'https://i.pravatar.cc/150?img=5',
      'Yacht ???',
      1000,
      Color(0xFF2575FC),
    ),
    _GiftEntry(
      'Alex Gamer',
      'https://i.pravatar.cc/150?img=8',
      'Diamond Ring ??',
      100,
      Color(0xFF9C27B0),
    ),
    _GiftEntry(
      'Sofia',
      'https://i.pravatar.cc/150?img=9',
      'Sports Car ??',
      500,
      Color(0xFFFF4D8D),
    ),
    _GiftEntry(
      'Kai ??',
      'https://i.pravatar.cc/150?img=12',
      'Rose ??',
      1,
      Color(0xFF4CAF50),
    ),
    _GiftEntry(
      'Mia ??',
      'https://i.pravatar.cc/150?img=15',
      'Heart ??',
      5,
      Color(0xFFFF8C42),
    ),
    _GiftEntry(
      'Jake ??',
      'https://i.pravatar.cc/150?img=20',
      'Castle ??',
      5000,
      Color(0xFFFFD700),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final total = _recentGifts.fold(0, (s, g) => s + g.coins);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      children: [
        // Total gifts card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.goldGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Text('🎁', style: TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Gifts Received',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  Text(
                    '$total coins',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Recent Gifts',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        ..._recentGifts.map((g) => _GiftRow(gift: g)),
      ],
    );
  }
}

class _GiftRow extends StatelessWidget {
  final _GiftEntry gift;
  const _GiftRow({required this.gift});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 18, backgroundImage: NetworkImage(gift.avatar)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gift.username,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'sent ${gift.giftName}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: gift.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: gift.color.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: AppColors.coinGold,
                  size: 12,
                ),
                const SizedBox(width: 3),
                Text(
                  '+${gift.coins}',
                  style: TextStyle(
                    color: gift.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Viewers Tab --------------------------------------------------------------
class _ViewersTab extends StatelessWidget {
  const _ViewersTab();

  static const _viewers = [
    _ViewerEntry(
      'Luna Star',
      'https://i.pravatar.cc/150?img=5',
      42,
      true,
      'VIP 5',
    ),
    _ViewerEntry(
      'Alex Gamer',
      'https://i.pravatar.cc/150?img=8',
      38,
      true,
      'VIP 3',
    ),
    _ViewerEntry('Sofia', 'https://i.pravatar.cc/150?img=9', 35, false, null),
    _ViewerEntry('Kai ??', 'https://i.pravatar.cc/150?img=12', 29, false, null),
    _ViewerEntry(
      'Mia ??',
      'https://i.pravatar.cc/150?img=15',
      24,
      true,
      'VIP 1',
    ),
    _ViewerEntry(
      'Jake ??',
      'https://i.pravatar.cc/150?img=20',
      18,
      false,
      null,
    ),
    _ViewerEntry('Zara ?', 'https://i.pravatar.cc/150?img=25', 15, false, null),
    _ViewerEntry('Sam ??', 'https://i.pravatar.cc/150?img=30', 12, false, null),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.people_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                '${_viewers.length} Viewers Online',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ..._viewers.asMap().entries.map(
              (e) => _ViewerRow(
                viewer: e.value,
                rank: e.key + 1,
              ),
            ),
      ],
    );
  }
}

class _ViewerRow extends StatelessWidget {
  final _ViewerEntry viewer;
  final int rank;
  const _ViewerRow({required this.viewer, required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '#$rank',
              style: const TextStyle(
                color: AppColors.grey,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          CircleAvatar(
              radius: 18, backgroundImage: NetworkImage(viewer.avatar)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  viewer.username,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Lv.${viewer.level}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
          if (viewer.vipBadge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                viewer.vipBadge!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: const Text(
                'Follow',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Data Classes -------------------------------------------------------------
class _Comment {
  final String username, avatar, text;
  final DateTime time;
  final int id;
  final bool isOwn;
  const _Comment(
    this.username,
    this.avatar,
    this.text,
    this.time,
    this.id, {
    this.isOwn = false,
  });
}

class _GiftEntry {
  final String username, avatar, giftName;
  final int coins;
  final Color color;
  const _GiftEntry(
    this.username,
    this.avatar,
    this.giftName,
    this.coins,
    this.color,
  );
}

class _ViewerEntry {
  final String username, avatar;
  final int level;
  final bool isVip;
  final String? vipBadge;
  const _ViewerEntry(
    this.username,
    this.avatar,
    this.level,
    this.isVip,
    this.vipBadge,
  );
}
