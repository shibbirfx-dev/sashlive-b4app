import 'package:get/get.dart';

import '../models/family_model.dart';
import '../models/gift_model.dart';
import '../models/live_model.dart';
import '../models/message_model.dart';
import '../models/post_model.dart';
import '../models/report_model.dart';
import '../models/user_model.dart';
import '../routes/app_routes.dart';
import 'mock_data.dart';

/// Drop-in mock service that simulates Firebase/backend calls.
/// Set [MockService.enabled] = true in main.dart to bypass Firebase.
///
/// IMPORTANT: This flag MUST remain false in production builds.
/// Enable only for local development / UI testing without Firebase credentials.
class MockService extends GetxService {
  static bool enabled = false;

  // Reactive state
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxList<PostModel> posts = <PostModel>[].obs;
  final RxList<LiveModel> lives = <LiveModel>[].obs;
  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxList<FamilyModel> families = <FamilyModel>[].obs;
  final RxList<GiftModel> gifts = <GiftModel>[].obs;
  final RxList<Map<String, dynamic>> conversations =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> notifications =
      <Map<String, dynamic>>[].obs;
  final RxList<ReportModel> reports = <ReportModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadMockData();
  }

  void _loadMockData() {
    posts.value = MockData.posts;
    lives.value = MockData.lives;
    messages.value = MockData.messages;
    families.value = MockData.families;
    gifts.value = MockData.gifts;
    conversations.value = MockData.chatConversations;
    notifications.value = MockData.notifications;
  }

  // ─── Auth ─────────────────────────────────────────────────────────────────

  Future<bool> loginWithEmail(String email, String password) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 800));
    isLoading.value = false;

    // Accept any non-empty credentials in mock mode
    if (email.isNotEmpty && password.isNotEmpty) {
      currentUser.value = MockData.currentUser;
      Get.offAllNamed(AppRoutes.main);
      return true;
    }
    return false;
  }

  Future<bool> loginWithGoogle() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    currentUser.value = MockData.currentUser;
    isLoading.value = false;
    Get.offAllNamed(AppRoutes.main);
    return true;
  }

  Future<bool> loginWithFacebook() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    currentUser.value = MockData.currentUser;
    isLoading.value = false;
    Get.offAllNamed(AppRoutes.main);
    return true;
  }

  Future<bool> loginWithPhone(String phone) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    currentUser.value = MockData.currentUser;
    isLoading.value = false;
    Get.offAllNamed(AppRoutes.main);
    return true;
  }

  Future<bool> sendOtp(String phone) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 400));
    isLoading.value = false;
    return true;
  }

  Future<bool> verifyOtp(String phone, String otp) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 500));
    // Accept any 6-digit OTP in mock mode
    if (otp.length == 6) {
      currentUser.value = MockData.currentUser;
      isLoading.value = false;
      Get.offAllNamed(AppRoutes.main);
      return true;
    }
    isLoading.value = false;
    return false;
  }

  Future<bool> loginWithApple() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    currentUser.value = MockData.currentUser;
    isLoading.value = false;
    Get.offAllNamed(AppRoutes.main);
    return true;
  }

  Future<bool> loginAsGuest() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 400));
    // Create a guest user based on MockData.currentUser but with guest attributes
    currentUser.value = MockData.currentUser.copyWith(
      uid: 'guest_${DateTime.now().millisecondsSinceEpoch}',
      displayName: 'Guest User',
      username: 'guest_${DateTime.now().millisecondsSinceEpoch}',
      email: 'guest@example.com',
      coins: 0,
      diamonds: 0,
      level: 1,
      vipLevel: 0,
    );
    isLoading.value = false;
    Get.offAllNamed(AppRoutes.main);
    return true;
  }

  Future<bool> register(String email, String password) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 800));
    currentUser.value = MockData.currentUser;
    isLoading.value = false;
    Get.offAllNamed(AppRoutes.profileSetup);
    return true;
  }

  void signOut() {
    currentUser.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  // ─── Feed ─────────────────────────────────────────────────────────────────

  Future<List<PostModel>> fetchFeed({int page = 0}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return MockData.posts.where((p) => p.type != PostType.reel).toList();
  }

  Future<List<PostModel>> fetchReels() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.posts.where((p) => p.type == PostType.reel).toList();
  }

  void likePost(String postId) {
    final idx = posts.indexWhere((p) => p.id == postId);
    if (idx == -1) return;
    final post = posts[idx];
    final uid = currentUser.value?.uid ?? '';
    final liked = post.likedBy.contains(uid);
    posts[idx] = post.copyWith(
      likes: liked ? post.likes - 1 : post.likes + 1,
      likedBy: liked
          ? (List<String>.from(post.likedBy)..remove(uid))
          : (List<String>.from(post.likedBy)..add(uid)),
    );
  }

  // ─── Live ─────────────────────────────────────────────────────────────────

  Future<List<LiveModel>> fetchLives() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.lives;
  }

  Future<LiveModel?> createLive({
    required String title,
    required LiveType type,
    String? coverImage,
    String? password,
  }) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 500));
    isLoading.value = false;

    final live = LiveModel(
      id: 'live_${DateTime.now().millisecondsSinceEpoch}',
      hostId: currentUser.value?.uid ?? 'mock_user_001',
      hostName: currentUser.value?.displayName ?? 'Demo User',
      hostAvatar: currentUser.value?.avatar ?? '',
      title: title,
      coverImage: coverImage ?? '',
      type: type,
      status: LiveStatus.live,
      viewerCount: 0,
      likeCount: 0,
      totalGifts: 0,
      agoraChannel: 'channel_${DateTime.now().millisecondsSinceEpoch}',
      agoraToken: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
      startedAt: DateTime.now(),
      password: password,
      isPrivate: password != null,
    );

    lives.insert(0, live);
    return live;
  }

  Future<bool> joinLive(String liveId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final idx = lives.indexWhere((l) => l.id == liveId);
    if (idx == -1) return false;

    lives[idx] = lives[idx].copyWith(
      viewerCount: lives[idx].viewerCount + 1,
    );
    return true;
  }

  Future<bool> endLive(String liveId) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 400));
    isLoading.value = false;

    final idx = lives.indexWhere((l) => l.id == liveId);
    if (idx == -1) return false;

    lives[idx] = lives[idx].copyWith(
      status: LiveStatus.ended,
      endedAt: DateTime.now(),
    );
    return true;
  }

  Future<bool> sendGift(
    String giftId,
    String receiverId, {
    String? liveId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final gift = gifts.firstWhereOrNull((g) => g.id == giftId);
    if (gift == null) return false;

    // Deduct coins from sender
    if (!spendCoins(gift.coins)) return false;

    // Update live total gifts if in a live stream
    if (liveId != null) {
      final idx = lives.indexWhere((l) => l.id == liveId);
      if (idx != -1) {
        lives[idx] = lives[idx].copyWith(
          totalGifts: lives[idx].totalGifts + gift.coins,
        );
      }
    }

    return true;
  }

  Future<List<UserModel>> getViewers(String liveId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // Return random subset of users as viewers
    return MockData.users.take(5).toList();
  }

  // ─── Chat ─────────────────────────────────────────────────────────────────

  Future<List<MessageModel>> fetchMessages(String chatId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return MockData.messages.where((m) => m.chatId == chatId).toList();
  }

  void sendMessage(String chatId, String text) {
    final msg = MessageModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      chatId: chatId,
      senderId: currentUser.value?.uid ?? 'mock_user_001',
      senderName: currentUser.value?.displayName ?? 'Demo User',
      senderAvatar: currentUser.value?.avatar ?? '',
      content: text,
      type: MessageType.text,
      status: MessageStatus.sent,
      createdAt: DateTime.now(),
    );
    messages.add(msg);
  }

  // ─── User ─────────────────────────────────────────────────────────────────

  Future<UserModel?> fetchUser(String uid) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return MockData.users.firstWhereOrNull((u) => u.uid == uid);
  }

  Future<List<UserModel>> searchUsers(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (query.isEmpty) return MockData.users;
    return MockData.users
        .where(
          (u) =>
              u.displayName.toLowerCase().contains(query.toLowerCase()) ||
              u.username.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  // ─── Coins ────────────────────────────────────────────────────────────────

  void addCoins(int amount) {
    if (currentUser.value == null) return;
    currentUser.value = currentUser.value!.copyWith(
      coins: currentUser.value!.coins + amount,
    );
  }

  bool spendCoins(int amount) {
    if (currentUser.value == null) return false;
    if (currentUser.value!.coins < amount) return false;
    currentUser.value = currentUser.value!.copyWith(
      coins: currentUser.value!.coins - amount,
    );
    return true;
  }

  void deductCoins(int amount) {
    if (currentUser.value == null) return;
    currentUser.value = currentUser.value!.copyWith(
      coins:
          (currentUser.value!.coins - amount).clamp(0, double.infinity).toInt(),
    );
  }

  void addDiamonds(int amount) {
    if (currentUser.value == null) return;
    currentUser.value = currentUser.value!.copyWith(
      diamonds: currentUser.value!.diamonds + amount,
    );
  }

  void deductDiamonds(int amount) {
    if (currentUser.value == null) return;
    currentUser.value = currentUser.value!.copyWith(
      diamonds: (currentUser.value!.diamonds - amount)
          .clamp(0, double.infinity)
          .toInt(),
    );
  }

  void creditHostDiamonds(String hostId, int amount) {
    // In production, this would update the host's diamond balance in Firestore
    // For mock mode, we just log it
    Get.log('Credited $amount diamonds to host $hostId');
    // If the host is the current user, update their balance
    if (currentUser.value?.uid == hostId) {
      addDiamonds(amount);
    }
  }

  // ─── Wallet ───────────────────────────────────────────────────────────────

  Future<Map<String, int>> getBalance() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return {
      'coins': currentUser.value?.coins ?? 0,
      'diamonds': currentUser.value?.diamonds ?? 0,
    };
  }

  Future<bool> purchaseCoins(String packageId, int coins, int price) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 800));
    isLoading.value = false;

    // Simulate successful purchase
    addCoins(coins);
    return true;
  }

  Future<bool> requestWithdrawal(int diamonds, String method) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    isLoading.value = false;

    if (currentUser.value == null) return false;
    if (currentUser.value!.diamonds < diamonds) return false;
    if (diamonds < 1000) return false; // Minimum withdrawal

    // Deduct diamonds
    currentUser.value = currentUser.value!.copyWith(
      diamonds: currentUser.value!.diamonds - diamonds,
    );
    return true;
  }

  Future<List<Map<String, dynamic>>> getTransactions() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      {
        'id': 'tx_001',
        'type': 'purchase',
        'amount': 1000,
        'currency': 'coins',
        'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
        'description': 'SashCoin purchase',
      },
      {
        'id': 'tx_002',
        'type': 'gift_sent',
        'amount': -50,
        'currency': 'coins',
        'timestamp': DateTime.now().subtract(const Duration(hours: 5)),
        'description': 'Sent Teddy Bear to Luna Star',
      },
      {
        'id': 'tx_003',
        'type': 'gift_received',
        'amount': 100,
        'currency': 'diamonds',
        'timestamp': DateTime.now().subtract(const Duration(days: 1)),
        'description': 'Received Diamond Ring from Diamond King',
      },
    ];
  }

  // ─── Social ───────────────────────────────────────────────────────────────

  Future<List<PostModel>> getFeed({int page = 0, int limit = 20}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final start = page * limit;
    final end = start + limit;
    final allPosts = MockData.posts;
    if (start >= allPosts.length) return [];
    return allPosts.sublist(start, end.clamp(0, allPosts.length));
  }

  Future<List<PostModel>> getPosts(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.posts.where((p) => p.userId == userId).toList();
  }

  Future<List<UserModel>> getFollowers(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Return random subset as followers
    return MockData.users.take(8).toList();
  }

  Future<UserModel?> getProfile(String userId) async {
    await Future.delayed(const Duration(milliseconds: 250));
    return MockData.users.firstWhereOrNull((u) => u.uid == userId);
  }

  // ─── Reports ──────────────────────────────────────────────────────────────

  Future<bool> submitReport({
    required String targetId,
    required String targetType,
    required String targetName,
    required String reason,
    String? description,
    List<String> evidenceUrls = const [],
    bool blockUser = false,
  }) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 800));
    isLoading.value = false;

    if (currentUser.value == null) return false;

    final report = ReportModel(
      id: 'report_${DateTime.now().millisecondsSinceEpoch}',
      reporterId: currentUser.value!.uid,
      reporterName: currentUser.value!.displayName,
      targetId: targetId,
      targetType: targetType,
      targetName: targetName,
      reason: reason,
      description: description,
      evidenceUrls: evidenceUrls,
      blockUser: blockUser,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    reports.add(report);
    return true;
  }

  Future<List<ReportModel>> getReports({String? userId}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (userId != null) {
      return reports.where((r) => r.reporterId == userId).toList();
    }
    return reports.toList();
  }
}
