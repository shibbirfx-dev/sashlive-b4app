import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/gift_model.dart';
import 'package:sashlive/core/services/video_processing_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';

class VlogController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;

  final RxBool isLoading = false.obs;
  final RxBool isUploading = false.obs;
  final RxDouble uploadProgress = 0.0.obs;
  final RxList<Map<String, dynamic>> vlogs = <Map<String, dynamic>>[].obs;
  final RxInt currentIndex = 0.obs;
  final RxSet<String> likedVlogs = <String>{}.obs;
  final RxSet<String> followingUsers = <String>{}.obs;

  late PageController pageController;
  final _videoProcessingService = Get.find<VideoProcessingService>();

  @override
  void onInit() {
    super.onInit();
    pageController = PageController();
    loadVlogs();
    _loadUserPreferences();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  Future<void> _loadUserPreferences() async {
    if (MockService.enabled) {
      likedVlogs.addAll(['vlog_0', 'vlog_2', 'vlog_5']);
      followingUsers.addAll(['user_1', 'user_3']);
      return;
    }

    try {
      final userId = Get.find<AuthController>().currentUser.value?.uid;
      if (userId == null) return;

      final liked = await _parseRepo.getCollection(
        'user_liked_vlogs',
        filters: {'userId': userId},
      );
      likedVlogs.assignAll(liked.map((d) => d['vlogId'] as String).toSet());
      
      final following = await _parseRepo.getCollection(
        'user_following',
        filters: {'followerId': userId},
      );
      followingUsers.assignAll(following.map((d) => d['followingId'] as String).toSet());
    } catch (e) {
      Get.log('[VlogController] Load preferences error: $e');
    }
  }

  Future<void> loadVlogs() async {
    isLoading.value = true;

    if (MockService.enabled) {
      await Future.delayed(const Duration(seconds: 1));
      vlogs.value = List.generate(
        20,
        (index) => {
          'id': 'vlog_$index',
          'userId': 'user_$index',
          'title': 'Check out my daily vlog! #vlog #daily #lifestyle #fun',
          'thumbnail': 'https://picsum.photos/400/700?random=$index',
          'videoUrl':
              'https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4',
          'userName': 'User ${index + 1}',
          'userAvatar': 'https://i.pravatar.cc/150?img=$index',
          'likes': (index + 1) * 100 + (index * 23),
          'comments': (index + 1) * 15 + (index * 7),
          'shares': (index + 1) * 5 + (index * 2),
          'views': (index + 1) * 500 + (index * 89),
          'duration': '00:${(index + 10).toString().padLeft(2, '0')}',
          'timestamp': _getTimestamp(index),
          'hashtags': ['vlog', 'daily', 'lifestyle', 'fun'],
        },
      );
      isLoading.value = false;
      return;
    }

    try {
      final userId = Get.find<AuthController>().currentUser.value?.uid;
      if (userId == null) {
        isLoading.value = false;
        return;
      }
      
      final docs = await _parseRepo.getCollection(
        'vlogs',
        filters: {'userId': userId},
        orderBy: 'createdAt',
        descending: true,
        limit: 50,
      );

      vlogs.value = docs.map((d) => {...d, 'id': d['objectId']}).toList();
    } catch (e) {
      Get.log('[VlogController] Load vlogs error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String _getTimestamp(int index) {
    final now = DateTime.now();
    final diff = Duration(hours: index, minutes: index * 15);
    final time = now.subtract(diff);

    final difference = now.difference(time);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Future<void> refreshVlogs() async {
    await loadVlogs();
  }

  void onPageChanged(int index) {
    currentIndex.value = index;
    if (index >= vlogs.length - 3) {
      _loadMoreVlogs();
    }
  }

  Future<void> _loadMoreVlogs() async {
    if (isLoading.value) return;

    isLoading.value = true;
    await Future.delayed(const Duration(seconds: 1));

    if (MockService.enabled) {
      final startIndex = vlogs.length;
      final moreVlogs = List.generate(
        10,
        (index) => {
          'id': 'vlog_${startIndex + index}',
          'userId': 'user_${startIndex + index}',
          'title': 'Check out my daily vlog! #vlog #daily #lifestyle #fun',
          'thumbnail':
              'https://picsum.photos/400/700?random=${startIndex + index}',
          'videoUrl':
              'https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4',
          'userName': 'User ${startIndex + index + 1}',
          'userAvatar': 'https://i.pravatar.cc/150?img=${startIndex + index}',
          'likes': (startIndex + index + 1) * 100,
          'comments': (startIndex + index + 1) * 15,
          'shares': (startIndex + index + 1) * 5,
          'views': (startIndex + index + 1) * 500,
          'duration':
              '00:${(startIndex + index + 10).toString().padLeft(2, '0')}',
          'timestamp': _getTimestamp(startIndex + index),
          'hashtags': ['vlog', 'daily', 'lifestyle', 'fun'],
        },
      );
      vlogs.addAll(moreVlogs);
    }

    isLoading.value = false;
  }

  bool isVlogLiked(String vlogId) {
    return likedVlogs.contains(vlogId);
  }

  Future<void> toggleLike(String vlogId) async {
    final currentlyLiked = isVlogLiked(vlogId);
    if (currentlyLiked) {
      likedVlogs.remove(vlogId);
      _updateVlogCount(vlogId, 'likes', -1);
    } else {
      likedVlogs.add(vlogId);
      _updateVlogCount(vlogId, 'likes', 1);
    }
    vlogs.refresh();

    if (!MockService.enabled) {
      try {
        final userId = Get.find<AuthController>().currentUser.value?.uid;
        if (userId == null) return;

        if (!currentlyLiked) {
          await _parseRepo.create('user_liked_vlogs', {
            'userId': userId,
            'vlogId': vlogId,
            'likedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
          });
        } else {
          final docs = await _parseRepo.getCollection(
            'user_liked_vlogs',
            filters: {'userId': userId, 'vlogId': vlogId},
            limit: 1,
          );
          if (docs.isNotEmpty) {
            await _parseRepo.delete('user_liked_vlogs', docs.first['objectId']);
          }
        }
        
        // Update vlog likes count
        final vlogData = await _parseRepo.getById('vlogs', vlogId);
        if (vlogData != null) {
          await _parseRepo.update('vlogs', vlogId, {
            'likes': (vlogData['likes'] as int? ?? 0) + (currentlyLiked ? -1 : 1),
          });
        }
      } catch (e) {
        Get.log('[VlogController] Toggle like error: $e');
      }
    }
  }

  void _updateVlogCount(String vlogId, String field, int delta) {
    final vlogIdx = vlogs.indexWhere((v) => v['id'] == vlogId);
    if (vlogIdx != -1) {
      vlogs[vlogIdx][field] = (vlogs[vlogIdx][field] as int) + delta;
    }
  }

  bool isUserFollowing(String userId) {
    return followingUsers.contains(userId);
  }

  Future<void> followUser(String userId) async {
    final currentlyFollowing = isUserFollowing(userId);
    if (currentlyFollowing) {
      followingUsers.remove(userId);
      Get.snackbar(
        'Unfollowed',
        'You unfollowed this user',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } else {
      followingUsers.add(userId);
      Get.snackbar(
        'Following',
        'You are now following this user',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }

    if (!MockService.enabled) {
      try {
        final currentUserId = Get.find<AuthController>().currentUser.value?.uid;
        if (currentUserId == null) return;

        if (!currentlyFollowing) {
          await _parseRepo.create('user_following', {
            'followerId': currentUserId,
            'followingId': userId,
            'followedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
          });
          
          // Increment following count
          final userData = await _parseRepo.getById('users', currentUserId);
          if (userData != null) {
            await _parseRepo.update('users', currentUserId, {
              'following': (userData['following'] as int? ?? 0) + 1,
            });
          }
          
          // Increment followers count
          final targetData = await _parseRepo.getById('users', userId);
          if (targetData != null) {
            await _parseRepo.update('users', userId, {
              'followers': (targetData['followers'] as int? ?? 0) + 1,
            });
          }
        } else {
          final docs = await _parseRepo.getCollection(
            'user_following',
            filters: {'followerId': currentUserId, 'followingId': userId},
            limit: 1,
          );
          if (docs.isNotEmpty) {
            await _parseRepo.delete('user_following', docs.first['objectId']);
            
            // Decrement counts
            final userData = await _parseRepo.getById('users', currentUserId);
            if (userData != null) {
              await _parseRepo.update('users', currentUserId, {
                'following': (userData['following'] as int? ?? 0) - 1,
              });
            }
            final targetData = await _parseRepo.getById('users', userId);
            if (targetData != null) {
              await _parseRepo.update('users', userId, {
                'followers': (targetData['followers'] as int? ?? 0) - 1,
              });
            }
          }
        }
      } catch (e) {
        Get.log('[VlogController] Follow user error: $e');
      }
    }
  }

  Future<void> shareVlog(String vlogId) async {
    final vlogIdx = vlogs.indexWhere((v) => v['id'] == vlogId);
    if (vlogIdx != -1) {
      vlogs[vlogIdx]['shares'] = (vlogs[vlogIdx]['shares'] as int) + 1;
      vlogs.refresh();
      
      if (!MockService.enabled) {
        final vlogData = await _parseRepo.getById('vlogs', vlogId);
        if (vlogData != null) {
          await _parseRepo.update('vlogs', vlogId, {
            'shares': (vlogData['shares'] as int? ?? 0) + 1,
          });
        }
      }
    }

    // Share using share_plus
    Get.log('[VlogController] Sharing vlog: $vlogId');

    Get.log('[VlogController] Shared vlog: $vlogId');
  }

  Future<void> createVlog({
    required String title,
    required String videoPath,
    String? description,
    List<String>? hashtags,
    String? location,
    bool isPrivate = false,
  }) async {
    if (MockService.enabled) {
      await Future.delayed(const Duration(seconds: 2));
      Get.snackbar(
        'VLOG Posted!',
        'Your vlog has been published',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
      return;
    }

    isUploading.value = true;
    uploadProgress.value = 0.0;

    try {
      // 1. Validate video
      final isValid = await _videoProcessingService.validateVideo(videoPath);
      if (!isValid) {
        Get.snackbar('Error', 'Video is too large (max 100MB)',
            backgroundColor: Get.theme.colorScheme.error,);
        return;
      }

      uploadProgress.value = 0.2;

      // 2. Compress video
      final result = await _videoProcessingService.compressVideo(
        inputPath: videoPath,
      );

      if (!result.success) {
        Get.snackbar('Error', 'Failed to process video: ${result.error}',
            backgroundColor: Get.theme.colorScheme.error,);
        return;
      }

      uploadProgress.value = 0.6;

      // 3. Generate thumbnail
      final thumbnailResult = await _videoProcessingService.generateThumbnail(
        videoPath: result.outputPath ?? videoPath,
      );

      uploadProgress.value = 0.8;

      // 4. Upload video to Parse (Back4App)
      final userId = Get.find<AuthController>().currentUser.value?.uid;
      if (userId == null) return;

      final videoFile = File(result.outputPath ?? videoPath);
      final videoUrl = await _parseRepo.uploadFile(videoFile, name: 'vlog_video.mp4');

      if (videoUrl == null) {
        Get.snackbar('Error', 'Failed to upload video',
            backgroundColor: Get.theme.colorScheme.error,);
        return;
      }

      uploadProgress.value = 0.95;

      // 5. Upload thumbnail to Parse (if generated)
      String? thumbnailUrl;
      if (thumbnailResult.outputPath != null) {
        final thumbFile = File(thumbnailResult.outputPath!);
        if (thumbFile.existsSync()) {
          thumbnailUrl = await _parseRepo.uploadFile(thumbFile, name: 'vlog_thumb.jpg');
        }
      }

      uploadProgress.value = 0.97;

      // 6. Save metadata to Parse
      await _parseRepo.create('vlogs', {
        'title': title,
        'description': description,
        'videoUrl': videoUrl,
        'thumbnail': thumbnailUrl,
        'userId': userId,
        'hashtags': hashtags ?? [],
        'location': location,
        'isPrivate': isPrivate,
        'likes': 0,
        'comments': 0,
        'shares': 0,
        'views': 0,
        'createdAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      });

      uploadProgress.value = 1.0;

      Get.snackbar(
        'VLOG Posted!',
        'Your vlog has been published',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to upload vlog: $e',
          backgroundColor: Get.theme.colorScheme.error,);
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
    }
  }

  Future<String?> pickVideo() async {
    try {
      final picker = ImagePicker();
      final video = await picker.pickVideo(
        source: ImageSource.gallery,
      );
      return video?.path;
    } catch (e) {
      Get.log('[VlogController] Pick video error: $e');
      return null;
    }
  }

  Future<String?> recordVideo() async {
    try {
      final picker = ImagePicker();
      final video = await picker.pickVideo(
        source: ImageSource.camera,
      );
      return video?.path;
    } catch (e) {
      Get.log('[VlogController] Record video error: $e');
      return null;
    }
  }

  void playVlog(String vlogId) {
    final index = vlogs.indexWhere((v) => v['id'] == vlogId);
    if (index >= 0) {
      pageController.jumpToPage(index);
    }
  }

  /// Send a gift on a vlog
  Future<void> sendGift(String vlogId, GiftModel gift) async {
    if (MockService.enabled) {
      final success = Get.find<MockService>().spendCoins(gift.coins);
      if (!success) {
        Get.snackbar('Insufficient Coins', 'You need ${gift.coins} coins',
            snackPosition: SnackPosition.BOTTOM,);
        return;
      }
      Get.snackbar('Gift Sent!', 'You sent ${gift.name} ${gift.icon}');
      return;
    }
    try {
      final userId = Get.find<AuthController>().currentUser.value?.uid;
      if (userId == null) return;
      
      // Implement gift sending logic here (decrement coins, record gift)
      // For now, just logging
      Get.snackbar('Gift Sent!', 'You sent ${gift.name} ${gift.icon}');
      Get.log('[VlogController] Gift sent: ${gift.name} on vlog $vlogId');
    } catch (e) {
      Get.log('[VlogController] Send gift error: $e');
    }
  }
}
