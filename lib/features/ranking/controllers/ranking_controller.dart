import 'dart:async';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/services/parse_repository.dart';

class RankingController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;
  bool get _isMock => MockService.enabled;

  final RxBool isLoading = false.obs;
  final RxList<UserModel> dailyRanking = <UserModel>[].obs;
  final RxList<UserModel> weeklyRanking = <UserModel>[].obs;
  final RxList<UserModel> hostRanking = <UserModel>[].obs;
  final RxList<UserModel> giftRanking = <UserModel>[].obs;
  final RxInt selectedTab = 0.obs;
  final RxBool hasMore = true.obs;
  final RxBool isLoadingMore = false.obs;
  StreamSubscription? _rankingSub;
  static const int _pageSize = 50;

  @override
  void onInit() {
    super.onInit();
    fetchRankings();
    // Start real-time listener for top 20 immediately in production
    startRealtimeLeaderboard();
  }

  @override
  void onClose() {
    _rankingSub?.cancel();
    super.onClose();
  }

  Future<void> fetchRankings({bool refresh = false}) async {
    if (refresh) {
      hasMore.value = true;
      dailyRanking.clear();
      weeklyRanking.clear();
      hostRanking.clear();
      giftRanking.clear();
    }
    if (!hasMore.value && !refresh) return;
    isLoading.value = refresh;
    isLoadingMore.value = !refresh;
    try {
      if (_isMock) {
        final users = List<UserModel>.from(MockData.users);
        final sorted = users
          ..sort(
              (a, b) => b.totalGiftsReceived.compareTo(a.totalGiftsReceived));
        dailyRanking.value = sorted;
        weeklyRanking.value = List<UserModel>.from(sorted.reversed);
        hostRanking.value = sorted.where((u) => u.isHost).toList();
        giftRanking.value = sorted;
        hasMore.value = false;
      } else {
        await _fetchFromParse();
      }
    } catch (e) {
      Get.log('RankingController error: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> _fetchFromParse() async {
    try {
      // Daily ranking — top gifters
      final dailyDocs = await _parseRepo.getCollection(
        'users',
        orderBy: 'totalGiftsReceived',
        descending: true,
        limit: _pageSize,
      );
      dailyRanking.value = dailyDocs.map((d) => UserModel.fromMap(d)).toList();

      // Weekly ranking — top hosts by followers
      final weeklyDocs = await _parseRepo.getCollection(
        'users',
        filters: {'isHost': true},
        orderBy: 'followers',
        descending: true,
        limit: _pageSize,
      );
      weeklyRanking.value = weeklyDocs.map((d) => UserModel.fromMap(d)).toList();

      hostRanking.value = weeklyRanking.where((u) => u.isHost).toList();
      giftRanking.value = dailyRanking;
      hasMore.value = false;
    } catch (e) {
      Get.log('RankingController Parse error: $e');
    }
  }

  /// Real-time leaderboard listener — top 20 by gifts received.
  void startRealtimeLeaderboard() {
    if (_isMock) return;
    _rankingSub?.cancel();
    _rankingSub = _parseRepo
        .collectionStream(
      'users',
      orderBy: 'totalGiftsReceived',
      descending: true,
      limit: 20,
    )
        .listen(
      (docs) {
        dailyRanking.value = docs.map((d) => UserModel.fromMap(d)).toList();
      },
      onError: (e) => Get.log('RankingController stream error: $e'),
    );
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore.value) return;
    await fetchRankings(refresh: false);
  }

  Future<void> refreshRankings() async => fetchRankings(refresh: true);
}
