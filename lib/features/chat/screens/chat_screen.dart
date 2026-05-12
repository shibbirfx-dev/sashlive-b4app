import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/gift_model.dart';
import 'package:sashlive/core/models/message_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gift_panel.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';
import 'package:sashlive/features/chat/controllers/chat_controller.dart';

// --- Emoji / Sticker data -----------------------------------------------------
const _emojis = [
  '😀',
  '😂',
  '😍',
  '🥰',
  '😘',
  '😎',
  '🤩',
  '😜',
  '🤪',
  '😏',
  '🥺',
  '😢',
  '😭',
  '😤',
  '😡',
  '🤬',
  '😱',
  '😨',
  '🤔',
  '🙄',
  '😴',
  '🤤',
  '🤢',
  '🤮',
  '🤧',
  '🥵',
  '🥶',
  '😵',
  '🤯',
  '🥳',
  '😇',
  '🤠',
  '🤡',
  '👻',
  '💀',
  '👽',
  '🤖',
  '💩',
  '❤️',
  '🧡',
  '💛',
  '💚',
  '💙',
  '💜',
  '🖤',
  '💔',
  '💕',
  '💞',
  '💓',
  '💗',
];

const _stickers = [
  {'emoji': '🥺', 'label': 'Pleading'},
  {'emoji': '😏', 'label': 'Smirk'},
  {'emoji': '😄', 'label': 'Giggle'},
  {'emoji': '😴', 'label': 'Sleepy'},
  {'emoji': '🤯', 'label': 'Mind Blown'},
  {'emoji': '🥴', 'label': 'Woozy'},
  {'emoji': '😇', 'label': 'Angel'},
  {'emoji': '🤑', 'label': 'Money'},
  {'emoji': '👻', 'label': 'Ghost'},
  {'emoji': '🎃', 'label': 'Pumpkin'},
  {'emoji': '🐱', 'label': 'Cat'},
  {'emoji': '🐶', 'label': 'Dog'},
  {'emoji': '🦊', 'label': 'Fox'},
  {'emoji': '🐼', 'label': 'Panda'},
  {'emoji': '🦁', 'label': 'Lion'},
  {'emoji': '🐸', 'label': 'Frog'},
];

// Message reactions
const _reactions = ['❤️', '😂', '😮', '😢', '😡', '👍'];

// --- Chat Screen --------------------------------------------------------------
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with SingleTickerProviderStateMixin {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _focusNode = FocusNode();
  late TabController _emojiTabCtrl;

  late String chatId;
  late String otherUserId;
  late String otherUserName;
  late String otherUserAvatar;
  // ignore: unused_field
  bool _isGroup = false;

  bool _showGiftPanel = false;
  bool _showEmojiPanel = false;
  bool _showAttachPanel = false;
  bool _showCoinPanel = false;
  bool _isTyping = false;
  bool _otherTyping = false;
  bool _isSearching = false;
  String _searchQuery = '';

  MessageModel? _replyTo;
  MessageModel? _pinnedMessage;

  // Reactions map: messageId -> emoji
  final Map<String, String> _reactionsMap = {};

  Timer? _typingTimer;
  Timer? _otherTypingTimer;

  @override
  void initState() {
    super.initState();
    _emojiTabCtrl = TabController(length: 2, vsync: this);
    final args = Get.arguments as Map<String, dynamic>;
    chatId = args['chatId'] as String? ?? '';
    otherUserId = args['otherUserId'] as String? ?? '';
    otherUserName = args['otherUserName'] as String? ?? 'User';
    otherUserAvatar = args['otherUserAvatar'] as String? ?? '';
    _isGroup = args['isGroup'] as bool? ?? false;
    Get.find<ChatController>().listenToMessages(chatId);

    // Simulate pinned message
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        final msgs = Get.find<ChatController>().messages;
        if (msgs.isNotEmpty) setState(() => _pinnedMessage = msgs.first);
      }
    });

    // Simulate other user typing
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _otherTyping = true);
        _otherTypingTimer = Timer(const Duration(seconds: 2), () {
          if (mounted) setState(() => _otherTyping = false);
        });
      }
    });
  }

  @override
  void dispose() {
    _emojiTabCtrl.dispose();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _focusNode.dispose();
    _typingTimer?.cancel();
    _otherTypingTimer?.cancel();
    Get.find<ChatController>().stopListeningToMessages();
    super.dispose();
  }

  void _onTextChanged(String v) {
    setState(() => _isTyping = v.isNotEmpty);
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isTyping = false);
    });
  }

  void _sendText() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    await HapticFeedback.lightImpact();
    Get.find<ChatController>().sendTextMessage(chatId, text, otherUserId);
    _msgCtrl.clear();
    setState(() {
      _isTyping = false;
      _replyTo = null;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _closeAllPanels() {
    setState(() {
      _showGiftPanel = false;
      _showEmojiPanel = false;
      _showAttachPanel = false;
      _showCoinPanel = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<ChatController>();
    final currentUserId =
        Get.find<AuthController>().currentUser.value?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: _buildAppBar(),
      body: GestureDetector(
        onTap: () {
          _focusNode.unfocus();
          _closeAllPanels();
        },
        child: Column(
          children: [
            // Search bar (when searching)
            if (_isSearching)
              _SearchBar(
                onChanged: (v) => setState(() => _searchQuery = v),
                onClose: () => setState(() {
                  _isSearching = false;
                  _searchQuery = '';
                }),
              ),
            // Pinned message banner
            if (_pinnedMessage != null && !_isSearching)
              _PinnedMessageBanner(
                message: _pinnedMessage!,
                onTap: () => _scrollToBottom(),
                onDismiss: () => setState(() => _pinnedMessage = null),
              ),
            // Messages list
            Expanded(
              child: Obx(() {
                final msgs = ctrl.messages.where((m) {
                  if (_searchQuery.isEmpty) return true;
                  return m.content
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase());
                }).toList();

                if (msgs.isEmpty && _searchQuery.isEmpty) {
                  return _EmptyChat(
                      name: otherUserName, avatar: otherUserAvatar);
                }
                if (msgs.isEmpty && _searchQuery.isNotEmpty) {
                  return const Center(
                    child: Text(
                      'No messages found',
                      style: TextStyle(color: AppColors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  itemCount: msgs.length + (_otherTyping ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (_otherTyping && i == msgs.length) {
                      return _TypingIndicator(avatar: otherUserAvatar);
                    }
                    final msg = msgs[i];
                    final isMe = msg.senderId == currentUserId;

                    // Date separator
                    final showDate = i == 0 ||
                        !_isSameDay(msgs[i - 1].createdAt, msg.createdAt);

                    return Column(
                      children: [
                        if (showDate) _DateSeparator(date: msg.createdAt),
                        _MessageBubble(
                          message: msg,
                          isMe: isMe,
                          reaction: _reactionsMap[msg.id],
                          onReply: () => setState(() => _replyTo = msg),
                          onDelete: () => ctrl.deleteMessage(chatId, msg.id),
                          onReact: (emoji) =>
                              setState(() => _reactionsMap[msg.id] = emoji),
                          onForward: (msg) => _showForwardSheet(msg),
                          onPin: () => setState(() => _pinnedMessage = msg),
                        ),
                      ],
                    );
                  },
                );
              }),
            ),
            // Reply preview
            if (_replyTo != null)
              _ReplyPreview(
                message: _replyTo!,
                onCancel: () => setState(() => _replyTo = null),
              ),
            // Coin transfer panel
            if (_showCoinPanel)
              _CoinTransferPanel(
                onSend: (amount) {
                  ctrl.sendTextMessage(
                    chatId,
                    '🪙 Sent $amount coins',
                    otherUserId,
                  );
                  setState(() => _showCoinPanel = false);
                  _scrollToBottom();
                },
                onClose: () => setState(() => _showCoinPanel = false),
              ),
            // Gift panel
            if (_showGiftPanel)
              GiftPanel(
                onGiftSelected: (gift) {
                  ctrl.sendGiftMessage(chatId, otherUserId, gift.toMap());
                  setState(() => _showGiftPanel = false);
                  _scrollToBottom();
                },
                onClose: () => setState(() => _showGiftPanel = false),
              ),
            // Emoji / sticker panel
            if (_showEmojiPanel)
              _EmojiStickerPanel(
                tabCtrl: _emojiTabCtrl,
                onEmoji: (e) {
                  _msgCtrl.text += e;
                  _msgCtrl.selection = TextSelection.fromPosition(
                    TextPosition(offset: _msgCtrl.text.length),
                  );
                },
                onSticker: (s) {
                  ctrl.sendTextMessage(chatId, s, otherUserId);
                  setState(() => _showEmojiPanel = false);
                  _scrollToBottom();
                },
              ),
            // Attachment panel
            if (_showAttachPanel)
              _AttachPanel(
                onGallery: () {
                  ctrl.sendImageMessage(chatId, otherUserId);
                  setState(() => _showAttachPanel = false);
                },
                onCamera: () => setState(() => _showAttachPanel = false),
                onGift: () => setState(() {
                  _showAttachPanel = false;
                  _showGiftPanel = true;
                }),
                onCoins: () => setState(() {
                  _showAttachPanel = false;
                  _showCoinPanel = true;
                }),
                onLocation: () => setState(() => _showAttachPanel = false),
                onProfile: () {
                  setState(() => _showAttachPanel = false);
                  Get.toNamed(
                    AppRoutes.userProfile,
                    arguments: {'userId': otherUserId},
                  );
                },
                onVideo: () => setState(() => _showAttachPanel = false),
                onAudio: () => setState(() => _showAttachPanel = false),
              ),
            // Input bar
            _InputBar(
              msgCtrl: _msgCtrl,
              focusNode: _focusNode,
              isTyping: _isTyping,
              showEmoji: _showEmojiPanel,
              onChanged: _onTextChanged,
              onSend: _sendText,
              onEmojiToggle: () {
                _focusNode.unfocus();
                setState(() {
                  _showEmojiPanel = !_showEmojiPanel;
                  _showAttachPanel = false;
                  _showGiftPanel = false;
                  _showCoinPanel = false;
                });
              },
              onAttachToggle: () {
                _focusNode.unfocus();
                setState(() {
                  _showAttachPanel = !_showAttachPanel;
                  _showEmojiPanel = false;
                  _showGiftPanel = false;
                  _showCoinPanel = false;
                });
              },
              onGift: () {
                _focusNode.unfocus();
                setState(() {
                  _showGiftPanel = !_showGiftPanel;
                  _showEmojiPanel = false;
                  _showAttachPanel = false;
                  _showCoinPanel = false;
                });
              },
              onVoiceStart: () => ctrl.startRecording(),
              onVoiceEnd: () => ctrl.stopRecording(chatId, otherUserId),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.navBar,
      elevation: 0,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
        onPressed: () => Get.back(),
      ),
      title: GestureDetector(
        onTap: () => Get.toNamed(
          AppRoutes.userProfile,
          arguments: {'userId': otherUserId},
        ),
        child: Row(
          children: [
            Stack(
              children: [
                ClipOval(
                  child: Image.network(
                    otherUserAvatar,
                    width: 38,
                    height: 38,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 38,
                      height: 38,
                      color: AppColors.surface,
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.grey,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.online,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.navBar, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  otherUserName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                Obx(
                  () => Text(
                    Get.find<ChatController>().isRecording.value
                        ? 'Recording...'
                        : _otherTyping
                            ? 'typing...'
                            : 'Online',
                    style: TextStyle(
                      fontSize: 11,
                      color:
                          _otherTyping ? AppColors.primary : AppColors.online,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.videocam_outlined, size: 22),
          onPressed: () => Get.snackbar(
            'Video Call',
            'Calling $otherUserName...',
            backgroundColor: AppColors.info,
            colorText: Colors.white,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.call_outlined, size: 20),
          onPressed: () => Get.snackbar(
            'Voice Call',
            'Calling $otherUserName...',
            backgroundColor: AppColors.success,
            colorText: Colors.white,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.search_rounded, size: 20),
          onPressed: () => setState(() {
            _isSearching = !_isSearching;
            if (!_isSearching) _searchQuery = '';
          }),
        ),
        IconButton(
          icon: const Icon(Icons.more_vert_rounded, size: 22),
          onPressed: () => _showMoreOptions(),
        ),
      ],
    );
  }

  void _showMoreOptions() {
    Get.bottomSheet(
      _MoreOptionsSheet(
        userName: otherUserName,
        userId: otherUserId,
        onSearchInChat: () {
          setState(() {
            _isSearching = true;
          });
        },
      ),
      backgroundColor: Colors.transparent,
    );
  }

  void _showForwardSheet(MessageModel msg) {
    Get.bottomSheet(
      _ForwardSheet(message: msg),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

// --- Search Bar ---------------------------------------------------------------
class _SearchBar extends StatelessWidget {
  final Function(String) onChanged;
  final VoidCallback onClose;
  const _SearchBar({required this.onChanged, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      color: AppColors.navBar,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                autofocus: true,
                style: const TextStyle(color: AppColors.white, fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'Search messages...',
                  hintStyle: TextStyle(color: AppColors.hintText, fontSize: 13),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: AppColors.grey, size: 16),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 4, vertical: 9),
                ),
                onChanged: onChanged,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onClose,
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Pinned Message Banner ----------------------------------------------------
class _PinnedMessageBanner extends StatelessWidget {
  final MessageModel message;
  final VoidCallback onTap;
  final VoidCallback onDismiss;
  const _PinnedMessageBanner({
    required this.message,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary.withValues(alpha: 0.08),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.border, width: 0.5),
              left: BorderSide(color: AppColors.primary, width: 3),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.push_pin_rounded,
                color: AppColors.primary,
                size: 14,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pinned Message',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      message.type == MessageType.image
                          ? 'Photo'
                          : message.type == MessageType.voice
                              ? 'Voice message'
                              : message.type == MessageType.gift
                                  ? 'Gift'
                                  : message.content,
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
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onDismiss,
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.close_rounded,
                      color: AppColors.grey,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Date Separator -----------------------------------------------------------
class _DateSeparator extends StatelessWidget {
  final DateTime date;
  const _DateSeparator({required this.date});

  String _label() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(msgDay).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AppColors.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                _label(),
                style: const TextStyle(
                  color: AppColors.grey,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const Expanded(child: Divider(color: AppColors.border)),
        ],
      ),
    );
  }
}

// --- Message Bubble -----------------------------------------------------------
class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final String? reaction;
  final VoidCallback onReply;
  final VoidCallback onDelete;
  final Function(String) onReact;
  final Function(MessageModel) onForward;
  final VoidCallback onPin;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.reaction,
    required this.onReply,
    required this.onDelete,
    required this.onReact,
    required this.onForward,
    required this.onPin,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _showMessageOptions(context),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe) ...[
              ClipOval(
                child: Image.network(
                  message.senderAvatar,
                  width: 28,
                  height: 28,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 28,
                    height: 28,
                    color: AppColors.surface,
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.grey,
                      size: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  // Reply context
                  if (message.replyToContent != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        message.replyToContent!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  // Bubble
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.72,
                        ),
                        padding: message.type == MessageType.image ||
                                message.type == MessageType.gift
                            ? EdgeInsets.zero
                            : const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                        decoration: BoxDecoration(
                          gradient: isMe ? AppColors.primaryGradient : null,
                          color: isMe ? null : AppColors.surface,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(18),
                            topRight: const Radius.circular(18),
                            bottomLeft: Radius.circular(isMe ? 18 : 4),
                            bottomRight: Radius.circular(isMe ? 4 : 18),
                          ),
                        ),
                        child: _buildContent(context),
                      ),
                      // Reaction badge
                      if (reaction != null)
                        Positioned(
                          bottom: -8,
                          right: isMe ? 4 : null,
                          left: isMe ? null : 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              reaction!,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: reaction != null ? 14.0 : 2.0),
                  // Time + status
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _fmtTime(message.createdAt),
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 9,
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 3),
                        Icon(
                          message.status == MessageStatus.seen
                              ? Icons.done_all_rounded
                              : Icons.done_rounded,
                          size: 12,
                          color: message.status == MessageStatus.seen
                              ? AppColors.primary
                              : AppColors.grey,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (isMe) const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (message.type) {
      case MessageType.image:
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.network(
            message.mediaUrl ?? '',
            width: 200,
            height: 200,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 200,
              height: 120,
              color: AppColors.card,
              child: const Icon(
                Icons.broken_image_rounded,
                color: AppColors.grey,
                size: 40,
              ),
            ),
          ),
        );
      case MessageType.voice:
        return _VoiceBubble(duration: message.duration ?? 0, isMe: isMe);
      case MessageType.gift:
        // Look up the gift from MockData using the giftId
        final gift = message.giftId != null
            ? MockData.gifts.firstWhereOrNull((g) => g.id == message.giftId)
            : null;
        return _GiftBubble(gift: gift);
      default:
        return Text(
          message.isDeleted ? 'This message was deleted' : message.content,
          style: TextStyle(
            color: message.isDeleted ? AppColors.grey : AppColors.white,
            fontSize: 14,
            fontStyle: message.isDeleted ? FontStyle.italic : FontStyle.normal,
            height: 1.4,
          ),
        );
    }
  }

  void _showMessageOptions(BuildContext context) {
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
            const SizedBox(height: 12),
            // Quick reactions row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _reactions
                  .map(
                    (emoji) => GestureDetector(
                      onTap: () {
                        Get.back();
                        onReact(emoji);
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Center(
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const Divider(color: AppColors.border, height: 20),
            ListTile(
              leading:
                  const Icon(Icons.reply_rounded, color: AppColors.primary),
              title:
                  const Text('Reply', style: TextStyle(color: AppColors.white)),
              onTap: () {
                Get.back();
                onReply();
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_rounded, color: AppColors.white),
              title:
                  const Text('Copy', style: TextStyle(color: AppColors.white)),
              onTap: () {
                Clipboard.setData(ClipboardData(text: message.content));
                Get.back();
                Get.snackbar(
                  'Copied',
                  'Message copied',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.forward_rounded, color: AppColors.info),
              title: const Text('Forward',
                  style: TextStyle(color: AppColors.white)),
              onTap: () {
                Get.back();
                onForward(message);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.push_pin_rounded, color: AppColors.warning),
              title: const Text(
                'Pin Message',
                style: TextStyle(color: AppColors.white),
              ),
              onTap: () {
                Get.back();
                onPin();
              },
            ),
            if (message.senderId ==
                (Get.find<AuthController>().currentUser.value?.uid ?? ''))
              ListTile(
                leading:
                    const Icon(Icons.delete_rounded, color: AppColors.error),
                title: const Text(
                  'Delete',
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
    );
  }

  String _fmtTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

// --- Voice Bubble -------------------------------------------------------------
class _VoiceBubble extends StatefulWidget {
  final int duration;
  final bool isMe;
  const _VoiceBubble({required this.duration, required this.isMe});
  @override
  State<_VoiceBubble> createState() => _VoiceBubbleState();
}

class _VoiceBubbleState extends State<_VoiceBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _ctrl.repeat(reverse: true);
    } else {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePlay,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 22,
            ),
            const SizedBox(width: 6),
            // Animated waveform
            Row(
              children: List.generate(14, (i) {
                final heights = [
                  8.0,
                  14.0,
                  10.0,
                  18.0,
                  12.0,
                  20.0,
                  8.0,
                  16.0,
                  10.0,
                  14.0,
                  18.0,
                  8.0,
                  12.0,
                  16.0,
                ];
                return AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) => Container(
                    width: 3,
                    height: _playing
                        ? heights[i] *
                            (0.5 + 0.5 * (_ctrl.value + i * 0.07).clamp(0, 1))
                        : heights[i] * 0.5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color:
                          Colors.white.withValues(alpha: _playing ? 0.9 : 0.5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(width: 6),
            Text(
              widget.duration > 0
                  ? '0:${widget.duration.toString().padLeft(2, '0')}'
                  : '0:00',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Gift Bubble --------------------------------------------------------------
class _GiftBubble extends StatelessWidget {
  final GiftModel? gift;
  const _GiftBubble({required this.gift});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.giftPink.withValues(alpha: 0.2),
            AppColors.coinGold.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.giftPink.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.card_giftcard_rounded,
            color: AppColors.giftPink,
            size: 36,
          ),
          const SizedBox(height: 6),
          Text(
            gift?.name ?? 'Gift',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: AppColors.coinGold,
                size: 12,
              ),
              const SizedBox(width: 3),
              Text(
                '${gift?.coins ?? 0} coins',
                style: const TextStyle(color: AppColors.coinGold, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Coin Transfer Panel ------------------------------------------------------
class _CoinTransferPanel extends StatefulWidget {
  final Function(int) onSend;
  final VoidCallback onClose;
  const _CoinTransferPanel({required this.onSend, required this.onClose});
  @override
  State<_CoinTransferPanel> createState() => _CoinTransferPanelState();
}

class _CoinTransferPanelState extends State<_CoinTransferPanel> {
  int _amount = 100;
  final _presets = [50, 100, 200, 500, 1000, 5000];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.navBar,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: AppColors.coinGold,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'Send Coins',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: widget.onClose,
                child: const Icon(
                  Icons.close_rounded,
                  color: AppColors.grey,
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presets
                .map(
                  (p) => GestureDetector(
                    onTap: () => setState(() => _amount = p),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: _amount == p ? AppColors.goldGradient : null,
                        color: _amount == p ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _amount == p
                              ? AppColors.coinGold
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.monetization_on_rounded,
                            color: _amount == p
                                ? Colors.black
                                : AppColors.coinGold,
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$p',
                            style: TextStyle(
                              color:
                                  _amount == p ? Colors.black : AppColors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => widget.onSend(_amount),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Send $_amount Coins',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Input Bar ----------------------------------------------------------------
class _InputBar extends StatelessWidget {
  final TextEditingController msgCtrl;
  final FocusNode focusNode;
  final bool isTyping;
  final bool showEmoji;
  final Function(String) onChanged;
  final VoidCallback onSend;
  final VoidCallback onEmojiToggle;
  final VoidCallback onAttachToggle;
  final VoidCallback onGift;
  final VoidCallback onVoiceStart;
  final VoidCallback onVoiceEnd;

  const _InputBar({
    required this.msgCtrl,
    required this.focusNode,
    required this.isTyping,
    required this.showEmoji,
    required this.onChanged,
    required this.onSend,
    required this.onEmojiToggle,
    required this.onAttachToggle,
    required this.onGift,
    required this.onVoiceStart,
    required this.onVoiceEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        8,
        8,
        8,
        MediaQuery.of(context).padding.bottom + 8,
      ),
      decoration: const BoxDecoration(
        color: AppColors.navBar,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _IBtn(
            icon: showEmoji
                ? Icons.keyboard_rounded
                : Icons.emoji_emotions_outlined,
            color: showEmoji ? AppColors.primary : AppColors.grey,
            onTap: onEmojiToggle,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: msgCtrl,
                focusNode: focusNode,
                style: const TextStyle(color: AppColors.white, fontSize: 14),
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Message...',
                  hintStyle: TextStyle(color: AppColors.hintText, fontSize: 14),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                onChanged: onChanged,
                onSubmitted: (_) => onSend(),
              ),
            ),
          ),
          const SizedBox(width: 4),
          _IBtn(
            icon: Icons.add_circle_outline_rounded,
            color: AppColors.grey,
            onTap: onAttachToggle,
          ),
          const SizedBox(width: 4),
          _IBtn(
            icon: Icons.card_giftcard_rounded,
            color: AppColors.giftPink,
            onTap: onGift,
          ),
          const SizedBox(width: 4),
          isTyping
              ? GestureDetector(
                  onTap: onSend,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                )
              : GestureDetector(
                  onLongPressStart: (_) => onVoiceStart(),
                  onLongPressEnd: (_) => onVoiceEnd(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.mic_rounded,
                      color: AppColors.grey,
                      size: 20,
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _IBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _IBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 40,
          child: Icon(icon, color: color, size: 22),
        ),
      );
}

// --- Emoji / Sticker Panel ----------------------------------------------------
class _EmojiStickerPanel extends StatelessWidget {
  final TabController tabCtrl;
  final Function(String) onEmoji;
  final Function(String) onSticker;

  const _EmojiStickerPanel({
    required this.tabCtrl,
    required this.onEmoji,
    required this.onSticker,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      color: AppColors.navBar,
      child: Column(
        children: [
          TabBar(
            controller: tabCtrl,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            labelStyle:
                const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            tabs: const [Tab(text: 'Emoji'), Tab(text: 'Stickers')],
          ),
          Expanded(
            child: TabBarView(
              controller: tabCtrl,
              children: [
                GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                    childAspectRatio: 1,
                  ),
                  itemCount: _emojis.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => onEmoji(_emojis[i]),
                    child: Center(
                      child: Text(
                        _emojis[i],
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                ),
                GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 1.2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _stickers.length,
                  itemBuilder: (_, i) {
                    final s = _stickers[i];
                    return GestureDetector(
                      onTap: () => onSticker(s['emoji'] as String),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              s['emoji'] as String,
                              style: const TextStyle(fontSize: 28),
                            ),
                            Text(
                              s['label'] as String,
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Attach Panel -------------------------------------------------------------
class _AttachPanel extends StatelessWidget {
  final VoidCallback onGallery,
      onCamera,
      onGift,
      onCoins,
      onLocation,
      onProfile,
      onVideo,
      onAudio;

  const _AttachPanel({
    required this.onGallery,
    required this.onCamera,
    required this.onGift,
    required this.onCoins,
    required this.onLocation,
    required this.onProfile,
    required this.onVideo,
    required this.onAudio,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        'icon': Icons.photo_library_rounded,
        'label': 'Gallery',
        'color': AppColors.primary,
        'onTap': onGallery,
      },
      {
        'icon': Icons.camera_alt_rounded,
        'label': 'Camera',
        'color': AppColors.secondary,
        'onTap': onCamera,
      },
      {
        'icon': Icons.videocam_rounded,
        'label': 'Video',
        'color': AppColors.info,
        'onTap': onVideo,
      },
      {
        'icon': Icons.audiotrack_rounded,
        'label': 'Audio',
        'color': const Color(0xFF9C27B0),
        'onTap': onAudio,
      },
      {
        'icon': Icons.card_giftcard_rounded,
        'label': 'Gift',
        'color': AppColors.giftPink,
        'onTap': onGift,
      },
      {
        'icon': Icons.monetization_on_rounded,
        'label': 'Coins',
        'color': AppColors.coinGold,
        'onTap': onCoins,
      },
      {
        'icon': Icons.location_on_rounded,
        'label': 'Location',
        'color': AppColors.info,
        'onTap': onLocation,
      },
      {
        'icon': Icons.person_rounded,
        'label': 'Profile',
        'color': AppColors.pkPurple,
        'onTap': onProfile,
      },
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      color: AppColors.navBar,
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 8,
        childAspectRatio: 1.1,
        children: items.map((item) {
          final color = item['color'] as Color;
          return GestureDetector(
            onTap: item['onTap'] as VoidCallback,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: 0.4)),
                  ),
                  child: Icon(item['icon'] as IconData, color: color, size: 24),
                ),
                const SizedBox(height: 5),
                Text(
                  item['label'] as String,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// --- Reply Preview ------------------------------------------------------------
class _ReplyPreview extends StatelessWidget {
  final MessageModel message;
  final VoidCallback onCancel;
  const _ReplyPreview({required this.message, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.senderName,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  message.type == MessageType.image
                      ? 'Photo'
                      : message.type == MessageType.voice
                          ? '🎙 Voice'
                          : message.type == MessageType.gift
                              ? 'Gift'
                              : message.content,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onCancel,
            child: const Icon(
              Icons.close_rounded,
              color: AppColors.grey,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Typing Indicator ---------------------------------------------------------
class _TypingIndicator extends StatefulWidget {
  final String avatar;
  const _TypingIndicator({required this.avatar});
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          ClipOval(
            child: Image.network(
              widget.avatar,
              width: 28,
              height: 28,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 28,
                height: 28,
                color: AppColors.surface,
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.grey,
                  size: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                3,
                (i) => AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) => Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: AppColors.grey.withValues(
                        alpha: i == 0
                            ? _ctrl.value
                            : i == 1
                                ? (_ctrl.value + 0.3).clamp(0, 1)
                                : (_ctrl.value + 0.6).clamp(0, 1),
                      ),
                      shape: BoxShape.circle,
                    ),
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

// --- Empty Chat ---------------------------------------------------------------
class _EmptyChat extends StatelessWidget {
  final String name;
  final String avatar;
  const _EmptyChat({required this.name, required this.avatar});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipOval(
            child: Image.network(
              avatar,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 72,
                height: 72,
                color: AppColors.surface,
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.grey,
                  size: 36,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Say hi! 👋',
            style: TextStyle(color: AppColors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              '🔒 Messages are end-to-end encrypted',
              style: TextStyle(color: AppColors.grey, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Forward Sheet ------------------------------------------------------------
class _ForwardSheet extends StatelessWidget {
  final MessageModel message;
  const _ForwardSheet({required this.message});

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
                  Icons.forward_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Forward to...',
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
            child: ListView.builder(
              itemCount: MockData.chatConversations.length,
              itemBuilder: (_, i) {
                final chat = MockData.chatConversations[i];
                return ListTile(
                  leading: ClipOval(
                    child: Image.network(
                      chat['userAvatar'] as String,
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
                    chat['userName'] as String,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: GestureDetector(
                    onTap: () {
                      final ctrl = Get.find<ChatController>();
                      final targetChatId = chat['chatId'] as String;
                      final targetUserId = chat['userId'] as String;
                      // Forward: send the message content to the target chat
                      final content = message.type == MessageType.image
                          ? '[Photo]'
                          : message.type == MessageType.voice
                              ? '[Voice message]'
                              : message.type == MessageType.gift
                                  ? '[Gift: ${message.content}]'
                                  : message.content;
                      ctrl.sendTextMessage(targetChatId, content, targetUserId);
                      Get.back();
                      Get.snackbar(
                        'Forwarded',
                        'Message forwarded to ${chat['userName']}',
                        backgroundColor: AppColors.success,
                        colorText: Colors.white,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Send',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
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

// --- More Options Sheet -------------------------------------------------------
class _MoreOptionsSheet extends StatelessWidget {
  final String userName;
  final String userId;
  final VoidCallback? onSearchInChat;
  const _MoreOptionsSheet({
    required this.userName,
    required this.userId,
    this.onSearchInChat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          _OptionTile(
            icon: Icons.person_rounded,
            label: 'View Profile',
            onTap: () {
              Get.back();
              Get.toNamed(AppRoutes.userProfile, arguments: {'userId': userId});
            },
          ),
          _OptionTile(
            icon: Icons.wallpaper_rounded,
            label: 'Chat Wallpaper',
            onTap: () {
              Get.back();
              Get.snackbar(
                'Wallpaper',
                'Choose a chat background',
                backgroundColor: AppColors.info,
                colorText: Colors.white,
              );
            },
          ),
          _OptionTile(
            icon: Icons.notifications_off_rounded,
            label: 'Mute Notifications',
            onTap: () {
              Get.back();
              Get.snackbar(
                'Muted',
                '$userName has been muted',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
          _OptionTile(
            icon: Icons.search_rounded,
            label: 'Search in Chat',
            onTap: () {
              Get.back();
              onSearchInChat?.call();
            },
          ),
          _OptionTile(
            icon: Icons.delete_sweep_rounded,
            label: 'Clear Chat',
            color: AppColors.warning,
            onTap: () {
              Get.back();
              Get.defaultDialog(
                title: 'Clear Chat',
                middleText:
                    'All messages will be deleted. This cannot be undone.',
                textConfirm: 'Clear',
                textCancel: 'Cancel',
                confirmTextColor: Colors.white,
                buttonColor: AppColors.warning,
                onConfirm: () {
                  Get.back();
                  Get.find<ChatController>().messages.clear();
                },
              );
            },
          ),
          _OptionTile(
            icon: Icons.block_rounded,
            label: 'Block $userName',
            color: AppColors.warning,
            onTap: () {
              Get.back();
              Get.snackbar(
                'Blocked',
                '$userName has been blocked',
                backgroundColor: AppColors.warning,
                colorText: Colors.white,
              );
            },
          ),
          _OptionTile(
            icon: Icons.report_rounded,
            label: 'Report',
            color: AppColors.error,
            onTap: () {
              Get.back();
              Get.snackbar(
                'Reported',
                'Thank you for your report.',
                backgroundColor: AppColors.error,
                colorText: Colors.white,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;
  const _OptionTile({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: color ?? AppColors.white, size: 20),
        title: Text(
          label,
          style: TextStyle(color: color ?? AppColors.white, fontSize: 14),
        ),
        onTap: onTap,
        dense: true,
      );
}

// --- Helpers ------------------------------------------------------------------
// ignore: unused_element
String _fmtNum(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return '$n';
}
