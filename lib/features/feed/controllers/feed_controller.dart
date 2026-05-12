import 'dart:async';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../notifications/controllers/notification_controller.dart';

class FeedController extends GetxController {
  final _db = ParseRepository.to;
  final RxList<PostModel> feedPosts = <PostModel>[].obs;
  final RxList<PostModel> reels = <PostModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  int _currentPage = 0;
  static const int _pageSize = 20;
  int _skip = 0;
  StreamSubscription<List<Map<String, dynamic>>>? _feedSub;
  bool get _isMock => MockService.enabled;

  @override
  void onInit() { super.onInit(); fetchFeed(); fetchReels(); }

  @override
  void onClose() { _feedSub?.cancel(); super.onClose(); }

  Future<void> fetchFeed({bool refresh = false}) async {
    if (refresh) { feedPosts.clear(); _currentPage = 0; _skip = 0; hasMore.value = true; }
    if (!hasMore.value && !refresh) return;
    isLoading.value = refresh; isLoadingMore.value = !refresh;
    try {
      if (_isMock) {
        final posts = await Get.find<MockService>().getFeed(page: _currentPage, limit: _pageSize);
        if (posts.isEmpty) { hasMore.value = false; }
        else { if (refresh) {
          feedPosts.value = posts;
        } else {
          feedPosts.addAll(posts);
        } _currentPage++; }
      } else { await _fetchFromParse(refresh: refresh); }
    } catch (e) { Get.log('FeedController fetchFeed error: $e'); }
    finally { isLoading.value = false; isLoadingMore.value = false; }
  }

  Future<void> _fetchFromParse({bool refresh = false}) async {
    final posts = await _db.getCollection(
      'Post',
      where: [['isPublic', '==', true]],
      orderBy: 'createdAt',
      descending: true,
      limit: _pageSize,
      skip: refresh ? 0 : _skip,
    );
    
    if (posts.isEmpty) { hasMore.value = false; return; }
    final postModels = posts.map((d) => PostModel.fromMap({...d, 'id': d['objectId']})).toList();
    if (refresh) {
      feedPosts.value = postModels;
    } else {
      feedPosts.addAll(postModels);
    }
    if (postModels.length < _pageSize) {
      hasMore.value = false;
    } else {
      _skip += _pageSize;
    }
  }

  void startRealtimeFeed(String userId) {
    if (_isMock) return;
    _feedSub?.cancel();
    _feedSub = _db.collectionStream(
      'Post',
      where: [['isPublic', '==', true]],
      orderBy: 'createdAt',
      descending: true,
      limit: 5,
    ).listen((posts) {
      final newModels = posts.map((d) => PostModel.fromMap({...d, 'id': d['objectId']})).toList();
      feedPosts.value = newModels;
    }, onError: (e) => Get.log('FeedController stream error: $e'));
  }

  Future<void> loadMore() async { if (isLoadingMore.value || !hasMore.value) return; await fetchFeed(refresh: false); }
  Future<void> refreshFeed() async => fetchFeed(refresh: true);

  Future<void> fetchReels() async {
    if (_isMock) { reels.value = await Get.find<MockService>().fetchReels(); return; }
    try {
      final posts = await _db.getCollection(
        'Post',
        where: [['type', '==', 'reel'], ['isPublic', '==', true]],
        orderBy: 'createdAt',
        descending: true,
        limit: 20,
      );
      reels.value = posts.map((d) => PostModel.fromMap({...d, 'id': d['objectId']})).toList();
    } catch (e) { Get.log('FeedController fetchReels error: $e'); }
  }

  Future<void> likePost(String postId) async {
    if (_isMock) {
      Get.find<MockService>().likePost(postId);
      final idx = feedPosts.indexWhere((p) => p.id == postId);
      if (idx != -1) { final updated = Get.find<MockService>().posts.firstWhereOrNull((p) => p.id == postId); if (updated != null) feedPosts[idx] = updated; }
      return;
    }
    final user = await _db.getCurrentUser();
    final uid = user?.objectId;
    if (uid == null) return;
    final idx = feedPosts.indexWhere((p) => p.id == postId); if (idx == -1) return;
    final post = feedPosts[idx];
    final isLiked = post.likedBy.contains(uid);
    final newLikedBy = List<String>.from(post.likedBy);
    if (isLiked) {
      newLikedBy.remove(uid);
    } else {
      newLikedBy.add(uid);
    }
    feedPosts[idx] = post.copyWith(likes: newLikedBy.length, likedBy: newLikedBy);
    
    _db.updateDoc('Post', postId, {
      'likedBy': newLikedBy,
      'likes': newLikedBy.length,
    }).catchError((e) { feedPosts[idx] = post; Get.log('likePost error: $e'); });
  }

  Future<void> commentOnPost(String postId, String comment) async {
    if (comment.isEmpty || comment.length > 500) return;
    final index = feedPosts.indexWhere((p) => p.id == postId);
    if (index != -1) feedPosts[index] = feedPosts[index].copyWith(comments: feedPosts[index].comments + 1);
    if (!_isMock) {
    final user = await _db.getCurrentUser();
    final uid = user?.objectId;
    if (uid != null) {
      _db.addDoc('Comment', {
          'postId': postId,
          'userId': uid,
          'text': comment,
          'createdAt': DateTime.now(),
        });
        _db.increment('Post', postId, 'comments', 1);
      }
    }
    if (Get.isRegistered<NotificationController>()) Get.find<NotificationController>().sendNotification(title: 'New Comment', body: 'Someone commented on your post', type: 'comment');
  }

  void sharePost(String postId) {
    final index = feedPosts.indexWhere((p) => p.id == postId);
    if (index != -1) feedPosts[index] = feedPosts[index].copyWith(shares: feedPosts[index].shares + 1);
    if (!_isMock) _db.increment('Post', postId, 'shares', 1).catchError((_) {});
  }

  Future<void> deletePost(String postId) async {
    feedPosts.removeWhere((p) => p.id == postId);
    if (!_isMock) await _db.deleteDoc('Post', postId).catchError((e) => Get.log('deletePost error: $e'));
    Get.snackbar('Deleted', 'Post removed', backgroundColor: AppColors.error, colorText: AppColors.white, duration: const Duration(seconds: 2), snackPosition: SnackPosition.BOTTOM);
  }

  Future<void> reportPost(String postId, String reason) async {
    if (!_isMock) { 
      final user = await _db.getCurrentUser();
    final uid = user?.objectId;
    if (uid != null) {
      await _db.addDoc('Report', {
        'type': 'post',
        'targetId': postId,
        'reporterId': uid,
        'reason': reason,
        'createdAt': DateTime.now(),
      });
    } 
    }
    Get.snackbar('Reported', 'Post reported', backgroundColor: AppColors.error, colorText: AppColors.white, duration: const Duration(seconds: 2), snackPosition: SnackPosition.BOTTOM);
  }

  Future<void> incrementView(String postId) async {
    if (_isMock) return;
    _db.increment('Post', postId, 'viewCount', 1).catchError((_) {});
  }

  Future<String?> createPost({required String caption, required List<String> mediaUrls, required String type, List<String> tags = const [], String? location, String? musicName}) async {
    final user = await _db.getCurrentUser();
    final uid = user?.objectId;
    if (uid == null) return null;
    if (_isMock) {
      final mock = Get.find<MockService>(); final user = mock.currentUser.value; if (user == null) return null;
      final post = PostModel(id: 'post_new', userId: uid, authorName: user.displayName, authorAvatar: user.avatar, caption: caption, mediaUrls: mediaUrls, type: PostType.values.firstWhere((t) => t.name == type, orElse: () => PostType.image), tags: tags, location: location, musicName: musicName, isPublic: true, createdAt: DateTime.now());
      mock.posts.insert(0, post); feedPosts.insert(0, post); return post.id;
    }
    try {
      final userData = await _db.getDoc('User', uid) ?? {};
      final postId = await _db.addDoc('Post', {
        'userId': uid,
        'authorName': userData['displayName'] ?? '',
        'authorAvatar': userData['avatar'] ?? '',
        'caption': caption,
        'mediaUrls': mediaUrls,
        'type': type,
        'tags': tags,
        'location': location,
        'musicName': musicName,
        'isPublic': true,
        'likes': 0,
        'comments': 0,
        'shares': 0,
        'gifts': 0,
        'likedBy': [],
        'viewCount': 0,
        'createdAt': DateTime.now(),
      });
      return postId;
    } catch (e) { Get.log('createPost error: $e'); return null; }
  }
}
