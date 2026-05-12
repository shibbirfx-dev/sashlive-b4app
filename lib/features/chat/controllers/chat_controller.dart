import 'dart:async';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/message_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/services/content_filter_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';

class ChatController extends GetxController {
  final _db = ParseRepository.to;
  final RxList<Map<String, dynamic>> chatList = <Map<String, dynamic>>[].obs;
  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxBool isRecording = false.obs;
  final RxBool isLoading = false.obs;
  final RxInt unreadMessages = 3.obs;
  StreamSubscription<List<Map<String, dynamic>>>? _chatListSub;
  StreamSubscription<List<Map<String, dynamic>>>? _messagesSub;
  String? _currentChatId;
  String? get activeChatId => _currentChatId;
  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    ever(Get.find<AuthController>().currentUser, (user) {
      if (user != null) {
        fetchChatList();
        _startChatListListener();
      }
    });
    if (Get.find<AuthController>().currentUser.value != null) {
      fetchChatList();
      _startChatListListener();
    }
  }

  @override
  void onClose() {
    _chatListSub?.cancel();
    _messagesSub?.cancel();
    super.onClose();
  }

  void fetchChatList() {
    if (_isMock) {
      chatList.value = MockData.chatConversations;
      return;
    }
  }

  Future<void> _startChatListListener() async {
    if (_isMock) return;
    final user = await _db.getCurrentUser();
    final uid = user?.objectId;
    if (uid == null) return;
    _chatListSub?.cancel();
    
    _chatListSub = _db.collectionStream(
      'Chat',
      where: [['participants', '==', uid]],
      orderBy: 'lastMessageAt',
      descending: true,
      limit: 50,
    ).listen((chats) {
      chatList.value = chats.map((c) => {...c, 'chatId': c['objectId']}).toList();
      // Count conversations where unread count for this user is > 0
      unreadMessages.value = chatList.where((c) {
        final unreadMap = c['unreadCount'] as Map?;
        if (unreadMap == null) return false;
        final count = unreadMap[uid];
        return count != null && (count as num) > 0;
      }).length;
    }, onError: (e) => Get.log('ChatController chatList error: $e'));
  }

  void listenToMessages(String chatId) {
    _currentChatId = chatId;
    if (_isMock) {
      messages.value =
          MockData.messages.where((m) => m.chatId == chatId).toList();
      return;
    }
    _messagesSub?.cancel();
    
    _messagesSub = _db.collectionStream(
      'Message',
      where: [['chatId', '==', chatId]],
      orderBy: 'createdAt',
      descending: false,
      limit: 100,
    ).listen((msgs) {
      messages.value = msgs
          .map((d) => MessageModel.fromMap({...d, 'id': d['objectId']}))
          .toList();
      _markRead(chatId);
    }, onError: (e) => Get.log('ChatController messages error: $e'));
  }

  void stopListeningToMessages() {
    _messagesSub?.cancel();
    _currentChatId = null;
  }

  Future<void> _markRead(String chatId) async {
    if (_isMock) return;
    final user = await _db.getCurrentUser();
    final uid = user?.objectId;
    if (uid == null) return;
    final chatData = await _db.getDoc('Chat', chatId);
    if (chatData != null) {
      final unreadMap = Map<String, dynamic>.from(chatData['unreadCount'] as Map? ?? {});
      unreadMap[uid] = 0;
      await _db.updateDoc('Chat', chatId, {'unreadCount': unreadMap}).catchError((_) {});
    }
  }

  Future<void> sendTextMessage(
      String chatId, String text, String receiverId) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    if (!_isMock && Get.isRegistered<ContentFilterService>()) {
      final isSafe = await Get.find<ContentFilterService>().checkText(text);
      if (!isSafe) {
        Get.snackbar('Blocked', 'Inappropriate content');
        return;
      }
    }
    final msg = MessageModel(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        chatId: chatId,
        senderId: user.uid,
        senderName: user.displayName,
        senderAvatar: user.avatar,
        content: text,
        type: MessageType.text,
        status: MessageStatus.sent,
        createdAt: DateTime.now());
    messages.add(msg);
    if (_isMock) {
      final idx = chatList.indexWhere((c) => c['chatId'] == chatId);
      if (idx != -1) {
        final u = Map<String, dynamic>.from(chatList[idx]);
        u['lastMessage'] = text;
        u['lastMessageTime'] = DateTime.now();
        chatList[idx] = u;
      }
      return;
    }
    try {
      // Create message
      final msgId = await _db.addDoc('Message', {
        'chatId': chatId,
        'senderId': user.uid,
        'senderName': user.displayName,
        'senderAvatar': user.avatar,
        'content': text,
        'type': 'text',
        'createdAt': DateTime.now(),
        'status': 'delivered',
      });
      
      // Update chat metadata
      await _db.setDoc('Chat', chatId, {
        'participants': [user.uid, receiverId],
        'lastMessage': text,
        'lastMessageAt': DateTime.now(),
      }, merge: true);
      
      if (msgId != null) {
        messages[messages.length - 1] =
            msg.copyWith(id: msgId, status: MessageStatus.delivered);
      }
    } catch (e) {
      Get.log('sendTextMessage error: $e');
    }
  }

  Future<void> sendImageMessage(String chatId, String receiverId) async {
    if (_isMock) {
      Get.snackbar('Mock', 'Image sending simulated');
      return;
    }
  }

  Future<void> startRecording() async => isRecording.value = true;
  Future<void> stopRecording(String chatId, String receiverId) async {
    isRecording.value = false;
  }

  Future<void> sendGiftMessage(
      String chatId, String receiverId, Map<String, dynamic> gift) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    final msg = MessageModel(
        id: 'msg_gift_${DateTime.now().millisecondsSinceEpoch}',
        chatId: chatId,
        senderId: user.uid,
        senderName: user.displayName,
        senderAvatar: user.avatar,
        content: gift['name'] as String? ?? 'Gift',
        type: MessageType.gift,
        giftId: gift['id'] as String?,
        status: MessageStatus.sent,
        createdAt: DateTime.now());
    messages.add(msg);
    if (!_isMock) {
      await _db.addDoc('Message', {
        'chatId': chatId,
        'senderId': user.uid,
        'content': gift['name'],
        'type': 'gift',
        'giftId': gift['id'],
        'createdAt': DateTime.now(),
      }).catchError((Object _) { return null; });
    }
  }

  String getChatId(String u1, String u2) {
    final ids = [u1, u2]..sort();
    return ids.join('_');
  }

  Future<void> createOrOpenChat(
      String otherUserId, String otherUserName, String otherUserAvatar) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    final chatId = getChatId(user.uid, otherUserId);
    if (!_isMock) {
      await _db.setDoc('Chat', chatId, {
        'participants': [user.uid, otherUserId],
        'createdAt': DateTime.now(),
      }, merge: true);
    }
    Get.toNamed(AppRoutes.chat, arguments: {
      'chatId': chatId,
      'otherUserId': otherUserId,
      'otherUserName': otherUserName,
      'otherUserAvatar': otherUserAvatar
    });
  }

  Future<void> deleteMessage(String chatId, String messageId) async {
    messages.removeWhere((m) => m.id == messageId);
    if (!_isMock) {
      await _db.deleteDoc('Message', messageId);
    }
  }
}
