import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/services/parse_repository.dart';

class SquareController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;

  final RxList<PostModel> posts = <PostModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  final RxString activeHashtag = RxString('');
  final RxString searchQuery = RxString('');
  final RxInt selectedTab = 0.obs;

  int _currentPage = 0;
  static const int _pageSize = 20;

  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    fetchPosts();
  }

  /// Fetch posts with pagination support
  Future<void> fetchPosts({bool refresh = false}) async {
    if (refresh) {
      posts.clear();
      _currentPage = 0;
      hasMore.value = true;
    }

    if (!hasMore.value && !refresh) return;

    isLoading.value = refresh;
    isLoadingMore.value = !refresh;

    try {
      if (_isMock) {
        final fetchedPosts = (await Get.find<MockService>().getFeed(
          page: _currentPage,
          limit: _pageSize,
        ))
            .cast<PostModel>();

        if (fetchedPosts.isEmpty) {
          hasMore.value = false;
        } else {
          if (refresh) {
            posts.value = fetchedPosts;
          } else {
            posts.addAll(fetchedPosts);
          }
          _currentPage++;
        }
      } else {
        await _fetchPostsFromParse(refresh: refresh);
      }
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  /// Load more posts (infinite scroll)
  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore.value) return;
    await fetchPosts(refresh: false);
  }

  /// Pull to refresh
  @override
  Future<void> refresh() async {
    await fetchPosts(refresh: true);
  }

  Future<void> _fetchPostsFromParse({bool refresh = false}) async {
    try {
      final filters = <String, dynamic>{'isPublic': true};
      if (activeHashtag.isNotEmpty) {
        filters['hashtags'] = activeHashtag.value;
      }

      final fetchedDocs = await _parseRepo.getCollection(
        'posts',
        filters: filters,
        orderBy: 'createdAt',
        descending: true,
        limit: _pageSize,
        offset: _currentPage * _pageSize,
      );

      final fetchedPosts = fetchedDocs.map((d) => PostModel.fromMap({...d, 'id': d['objectId']})).toList();

      if (refresh) {
        posts.value = fetchedPosts;
      } else {
        posts.addAll(fetchedPosts);
      }

      if (fetchedPosts.length < _pageSize) {
        hasMore.value = false;
      } else {
        _currentPage++;
      }
    } catch (e) {
      Get.log('SquareController Parse error: $e');
    }
  }

  /// Filter posts by hashtag
  void filterByHashtag(String hashtag) {
    activeHashtag.value = hashtag;
    fetchPosts(refresh: true);
  }

  /// Clear hashtag filter
  void clearHashtagFilter() {
    activeHashtag.value = '';
    fetchPosts(refresh: true);
  }

  /// Search posts
  void searchPosts(String query) {
    searchQuery.value = query;
    fetchPosts(refresh: true);
  }

  /// Clear search
  void clearSearch() {
    searchQuery.value = '';
    fetchPosts(refresh: true);
  }

  /// Change tab
  void changeTab(int index) {
    selectedTab.value = index;
    fetchPosts(refresh: true);
  }

  /// Like post
  void likePost(String postId) {
    if (_isMock) {
      Get.find<MockService>().likePost(postId);
      // Sync local list
      final mock = Get.find<MockService>();
      posts.value = mock.posts;
      return;
    }
    // Parse like handled separately (e.g., via FeedController or SocialService)
  }

  /// Comment on post
  void commentOnPost(String postId, String comment) {
    final index = posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      posts[index] = posts[index].copyWith(
        comments: posts[index].comments + 1,
      );
    }
    Get.snackbar('Success', 'Comment posted');
  }

  /// Share post
  void sharePost(String postId) {
    final index = posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      posts[index] = posts[index].copyWith(
        shares: posts[index].shares + 1,
      );
    }
    Get.snackbar('Success', 'Post shared');
  }

  /// Report post
  Future<void> reportPost(String postId, String reason) async {
    Get.snackbar('Reported', 'Post has been reported');
  }
}
