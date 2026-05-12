import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:video_player/video_player.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class ReelsController extends GetxController {
  final _db = ParseRepository.to;
  final _authController = Get.find<AuthController>();

  bool get _isMock => MockService.enabled;

  final RxList<PostModel> reels = <PostModel>[].obs;
  final RxInt currentIndex = 0.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasMore = true.obs;
  final RxInt skip = 0.obs;

  // Video player controllers
  final Map<int, VideoPlayerController> _videoControllers = {};
  final RxBool isPlaying = true.obs;
  final RxBool isMuted = false.obs;

  // Page controller for vertical scrolling
  late PageController pageController;

  @override
  void onInit() {
    super.onInit();
    pageController = PageController();
    loadReels();
  }

  @override
  void onClose() {
    _disposeAllControllers();
    pageController.dispose();
    super.onClose();
  }

  Future<void> loadReels({bool refresh = false}) async {
    if (isLoading.value) return;

    if (refresh) {
      reels.clear();
      skip.value = 0;
      hasMore.value = true;
    }

    if (_isMock) {
      _loadMockReels();
      return;
    }

    try {
      isLoading.value = true;

      final results = await _db.getCollection(
        'Post',
        where: [['type', '==', 'reel']],
        orderBy: 'createdAt',
        descending: true,
        limit: 10,
        skip: skip.value,
      );

      if (results.isEmpty) {
        hasMore.value = false;
        return;
      }

      final newReels = results.map((data) {
        return PostModel.fromMap({...data, 'id': data['objectId']});
      }).toList();

      reels.addAll(newReels);
      skip.value += newReels.length;

      if (newReels.length < 10) {
        hasMore.value = false;
      }

      // Preload video controllers for first few reels
      _preloadVideos();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load reels: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _loadMockReels() {
    final mockReels =
        MockData.posts.where((p) => p.type == PostType.reel).toList();
    reels.value = mockReels;
    _preloadVideos();
  }

  void _preloadVideos() {
    // Preload current and next 2 videos
    for (int i = currentIndex.value;
        i < currentIndex.value + 3 && i < reels.length;
        i++) {
      if (!_videoControllers.containsKey(i)) {
        _initializeVideoController(i);
      }
    }
  }

  Future<void> _initializeVideoController(int index) async {
    if (index >= reels.length) return;

    final reel = reels[index];
    if (reel.mediaUrls.isEmpty) return;

    try {
      final controller =
          VideoPlayerController.networkUrl(Uri.parse(reel.mediaUrls.first));
      await controller.initialize();
      controller.setLooping(true);
      controller.setVolume(isMuted.value ? 0 : 1);

      _videoControllers[index] = controller;

      // Auto-play if it's the current video
      if (index == currentIndex.value && isPlaying.value) {
        controller.play();
      }
    } catch (e) {
      debugPrint('Error initializing video $index: $e');
    }
  }

  void _disposeAllControllers() {
    for (var controller in _videoControllers.values) {
      controller.dispose();
    }
    _videoControllers.clear();
  }

  void onPageChanged(int index) {
    // Pause previous video
    final prevController = _videoControllers[currentIndex.value];
    prevController?.pause();

    currentIndex.value = index;

    // Play current video
    final currentController = _videoControllers[index];
    if (currentController != null) {
      if (isPlaying.value) {
        currentController.play();
      }
    } else {
      _initializeVideoController(index);
    }

    // Preload next videos
    _preloadVideos();

    // Dispose old controllers (keep only 5 around current)
    _disposeOldControllers(index);

    // Load more if near end
    if (index >= reels.length - 3 && hasMore.value && !isLoading.value) {
      loadReels();
    }
  }

  void _disposeOldControllers(int currentIndex) {
    final keysToRemove = <int>[];
    for (var key in _videoControllers.keys) {
      if ((key < currentIndex - 2 || key > currentIndex + 2)) {
        _videoControllers[key]?.dispose();
        keysToRemove.add(key);
      }
    }
    for (var key in keysToRemove) {
      _videoControllers.remove(key);
    }
  }

  void togglePlayPause() {
    final controller = _videoControllers[currentIndex.value];
    if (controller == null) return;

    if (controller.value.isPlaying) {
      controller.pause();
      isPlaying.value = false;
    } else {
      controller.play();
      isPlaying.value = true;
    }
  }

  void toggleMute() {
    isMuted.value = !isMuted.value;
    for (var controller in _videoControllers.values) {
      controller.setVolume(isMuted.value ? 0 : 1);
    }
  }

  VideoPlayerController? getController(int index) {
    return _videoControllers[index];
  }

  Future<void> likeReel(String reelId) async {
    final index = reels.indexWhere((r) => r.id == reelId);
    if (index == -1) return;

    final reel = reels[index];
    final userId = _authController.currentUser.value?.uid;
    if (userId == null) return;

    final isLiked = reel.likedBy.contains(userId);

    if (_isMock) {
      final updatedLikedBy = List<String>.from(reel.likedBy);
      if (isLiked) {
        updatedLikedBy.remove(userId);
      } else {
        updatedLikedBy.add(userId);
      }
      reels[index] = reel.copyWith(
        likedBy: updatedLikedBy,
        likes: updatedLikedBy.length,
      );
      return;
    }

    try {
      final updatedLikedBy = List<String>.from(reel.likedBy);
      if (isLiked) {
        updatedLikedBy.remove(userId);
      } else {
        updatedLikedBy.add(userId);
      }

      await _db.updateDoc('Post', reelId, {
        'likedBy': updatedLikedBy,
        'likes': updatedLikedBy.length,
      });

      // Update local state
      reels[index] = reel.copyWith(
        likedBy: updatedLikedBy,
        likes: updatedLikedBy.length,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to like reel: $e');
    }
  }

  Future<void> shareReel(String reelId) async {
    Get.snackbar(
      'Share Reel',
      'Sharing this reel...',
      backgroundColor: AppColors.info,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> reportReel(String reelId) async {
    Get.dialog(
      AlertDialog(
        title: const Text('Report Reel'),
        content: const Text('Are you sure you want to report this reel?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              Get.snackbar('Reported', 'Thank you for your report');
            },
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }

  Future<void> deleteReel(String reelId) async {
    final userId = _authController.currentUser.value?.uid;
    if (userId == null) return;

    final reel = reels.firstWhereOrNull((r) => r.id == reelId);
    if (reel == null || reel.userId != userId) {
      Get.snackbar('Error', 'You can only delete your own reels');
      return;
    }

    Get.dialog(
      AlertDialog(
        title: const Text('Delete Reel'),
        content: const Text('Are you sure you want to delete this reel?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();

              if (_isMock) {
                reels.removeWhere((r) => r.id == reelId);
                Get.snackbar('Deleted', 'Reel deleted successfully');
                return;
              }

              try {
                await _db.deleteDoc('Post', reelId);
                reels.removeWhere((r) => r.id == reelId);
                Get.snackbar('Deleted', 'Reel deleted successfully');
              } catch (e) {
                Get.snackbar('Error', 'Failed to delete reel: $e');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  bool isReelLiked(String reelId) {
    final userId = _authController.currentUser.value?.uid;
    if (userId == null) return false;

    final reel = reels.firstWhereOrNull((r) => r.id == reelId);
    return reel?.likedBy.contains(userId) ?? false;
  }

  bool isUserFollowing(String targetUserId) {
    // This should check if current user is following the target user
    // For now, return false - implement with proper follow system
    return false;
  }

  Future<void> toggleLike(String reelId) async {
    await likeReel(reelId);
  }

  Future<void> followUser(String targetUserId) async {
    final userId = _authController.currentUser.value?.uid;
    if (userId == null) return;

    if (_isMock) {
      Get.snackbar('Success', 'User followed');
      return;
    }

    try {
      final user = await _db.getDoc('User', userId);
      final target = await _db.getDoc('User', targetUserId);
      
      final following = List<String>.from(user?['following'] ?? []);
      final followers = List<String>.from(target?['followers'] ?? []);
      
      if (!following.contains(targetUserId)) {
        following.add(targetUserId);
        await _db.updateDoc('User', userId, {'following': following});
      }
      
      if (!followers.contains(userId)) {
        followers.add(userId);
        await _db.updateDoc('User', targetUserId, {'followers': followers});
      }

      Get.snackbar('Success', 'User followed');
    } catch (e) {
      Get.snackbar('Error', 'Failed to follow user: $e');
    }
  }

  Future<void> sendGift(String reelId, dynamic gift) async {
    final userId = _authController.currentUser.value?.uid;
    if (userId == null) return;

    if (_isMock) {
      Get.snackbar('Gift Sent', 'Your gift has been sent!');
      return;
    }

    try {
      await _db.addDoc('Gift', {
        'senderId': userId,
        'reelId': reelId,
        'giftId': gift.id,
        'timestamp': DateTime.now().toIso8601String(),
      });

      Get.snackbar('Gift Sent', 'Your gift has been sent!');
    } catch (e) {
      Get.snackbar('Error', 'Failed to send gift: $e');
    }
  }

  Future<void> refreshReels() async {
    await loadReels(refresh: true);
  }

  @override
  Future<void> refresh() async {
    await loadReels(refresh: true);
  }
}
