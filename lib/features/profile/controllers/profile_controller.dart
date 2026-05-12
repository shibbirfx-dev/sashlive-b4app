import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/services/progression_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/core/models/post_model.dart';
import '../../auth/controllers/auth_controller.dart';

class ProfileController extends GetxController {
  final Rx<UserModel?> viewedUser = Rx<UserModel?>(null);
  final RxBool isFollowing = false.obs;
  final RxBool isLoading = false.obs;
  final RxList<PostModel> userPosts = <PostModel>[].obs;
  final RxList<UserModel> followersList = <UserModel>[].obs;
  final RxList<UserModel> followingList = <UserModel>[].obs;
  final RxInt followersCount = 0.obs;
  final RxInt followingCount = 0.obs;

  bool get _isMock => MockService.enabled;

  String? get _currentUserId =>
      Get.find<AuthController>().currentUser.value?.uid;

  @override
  void onInit() {
    super.onInit();
    final auth = Get.find<AuthController>();
    ever(auth.currentUser, (user) {
      if (viewedUser.value != null) {
        loadUserProfile(viewedUser.value!.uid);
      } else if (user != null) {
        loadUserProfile(user.uid);
      }
    });
    if (auth.currentUser.value != null) {
      loadUserProfile(auth.currentUser.value!.uid);
    }
  }

  Future<void> loadUserProfile(String userId, {bool refresh = false}) async {
    isLoading.value = true;
    try {
      if (_isMock) {
        viewedUser.value =
            MockData.users.firstWhereOrNull((u) => u.uid == userId) ??
                MockData.currentUser;
        isFollowing.value = false;
        userPosts.value =
            MockData.posts.where((p) => p.userId == userId).toList();
        followersCount.value = viewedUser.value?.followers ?? 0;
        followingCount.value = viewedUser.value?.following ?? 0;
        return;
      }

      await _loadFromParse(userId, refresh: refresh);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadFromParse(String userId, {bool refresh = false}) async {
    try {
      final query = QueryBuilder<ParseObject>(ParseObject('User'))
        ..whereEqualTo('objectId', userId);
      final result = await query.first();

      if (result != null) {
        final doc = result;
        final data = {...doc.toJson(), 'uid': doc.objectId};
        final user = UserModel.fromMap(data);
        viewedUser.value = user;
        followersCount.value = user.followers;
        followingCount.value = user.following;

        // Check if current user is following this user
        if (_currentUserId != null) {
          final followQuery = QueryBuilder<ParseObject>(ParseObject('Follow'))
            ..whereEqualTo('followerId', _currentUserId)
            ..whereEqualTo('followingId', userId);
          final followRes = await followQuery.first();
          isFollowing.value = followRes != null;
        }

        // Load followers/following lists and posts
        await _loadFollowers(userId, refresh: refresh);
        await _loadFollowing(userId, refresh: refresh);
        await _loadUserPosts(userId, refresh: refresh);
      }
    } catch (e) {
      Get.log('[ProfileController] Load user error: $e');
    }
  }

  Future<void> _loadUserPosts(String userId, {bool refresh = false}) async {
    try {
      final query = QueryBuilder<ParseObject>(ParseObject('Post'))
        ..whereEqualTo('userId', userId)
        ..orderByDescending('createdAt')
        ..setLimit(20);

      final response = await query.find();
      if (response.isNotEmpty) {
        userPosts.value = response
            .map((doc) =>
                PostModel.fromMap({...doc.toJson(), 'id': doc.objectId}))
            .toList();
      } else {
        userPosts.clear();
      }
    } catch (e) {
      Get.log('[ProfileController] Load user posts error: $e');
    }
  }

  final RxBool hasMoreFollowers = true.obs;
  final RxBool hasMoreFollowing = true.obs;
  final RxBool isLoadingFollowers = false.obs;
  final RxBool isLoadingFollowing = false.obs;
  static const int _pageSize = 20;

  Future<void> _loadFollowers(String userId, {bool refresh = false}) async {
    if (isLoadingFollowers.value) return;
    isLoadingFollowers.value = true;

    try {
      if (refresh) {
        hasMoreFollowers.value = true;
        followersList.clear();
      }

      final query = QueryBuilder<ParseObject>(ParseObject('Follow'))
        ..whereEqualTo('followingId', userId)
        ..orderByDescending('createdAt')
        ..setLimit(_pageSize);

      final snapshot = await query.find();
      if (snapshot.isEmpty) {
        hasMoreFollowers.value = false;
        return;
      }

      final userDocs = await Future.wait(snapshot.map((doc) {
        final q = QueryBuilder<ParseObject>(ParseObject('User'))
          ..whereEqualTo('objectId', doc.get<String>('followerId'));
        return q.first();
      }));

      final users = userDocs.where((doc) => doc != null).map((doc) {
        return UserModel.fromMap({...doc!.toJson(), 'uid': doc.objectId});
      }).toList();

      followersList.addAll(users);
      hasMoreFollowers.value = snapshot.length >= _pageSize;
    } catch (e) {
      Get.log('[ProfileController] Load followers error: $e');
    } finally {
      isLoadingFollowers.value = false;
    }
  }

  Future<void> _loadFollowing(String userId, {bool refresh = false}) async {
    if (isLoadingFollowing.value) return;
    isLoadingFollowing.value = true;

    try {
      if (refresh) {
        hasMoreFollowing.value = true;
        followingList.clear();
      }

      final query = QueryBuilder<ParseObject>(ParseObject('Follow'))
        ..whereEqualTo('followerId', userId)
        ..orderByDescending('createdAt')
        ..setLimit(_pageSize);

      final snapshot = await query.find();
      if (snapshot.isEmpty) {
        hasMoreFollowing.value = false;
        return;
      }

      final userDocs = await Future.wait(snapshot.map((doc) {
        final q = QueryBuilder<ParseObject>(ParseObject('User'))
          ..whereEqualTo('objectId', doc.get<String>('followingId'));
        return q.first();
      }));

      final users = userDocs.where((doc) => doc != null).map((doc) {
        return UserModel.fromMap({...doc!.toJson(), 'uid': doc.objectId});
      }).toList();

      followingList.addAll(users);
      hasMoreFollowing.value = snapshot.length >= _pageSize;
    } catch (e) {
      Get.log('[ProfileController] Load following error: $e');
    } finally {
      isLoadingFollowing.value = false;
    }
  }

  Future<void> toggleFollow(String targetUserId) async {
    if (_currentUserId == null) {
      Get.snackbar('Error', 'Please login to follow users');
      return;
    }

    final newFollowingState = !isFollowing.value;
    isFollowing.value = newFollowingState;

    // Optimistic UI update
    if (newFollowingState) {
      followersCount.value++;
    } else {
      followersCount.value = (followersCount.value - 1).clamp(0, 999999999);
    }

    if (_isMock) {
      _handleMockFollow(newFollowingState, targetUserId);
      return;
    }

    try {
      if (newFollowingState) {
        // Follow
        final follow = ParseObject('Follow')
          ..set('followerId', _currentUserId)
          ..set('followingId', targetUserId);
        await follow.save();

        final currentUser = ParseObject('User')..objectId = _currentUserId;
        currentUser.setIncrement('following', 1);
        await currentUser.save();

        final targetUser = ParseObject('User')..objectId = targetUserId;
        targetUser.setIncrement('followers', 1);
        await targetUser.save();
      } else {
        // Unfollow
        final query = QueryBuilder<ParseObject>(ParseObject('Follow'))
          ..whereEqualTo('followerId', _currentUserId)
          ..whereEqualTo('followingId', targetUserId);
        final res = await query.find();
        if (res.isNotEmpty) {
          await res.first.delete();
        }

        final currentUser = ParseObject('User')..objectId = _currentUserId;
        currentUser.setIncrement('following', -1);
        await currentUser.save();

        final targetUser = ParseObject('User')..objectId = targetUserId;
        targetUser.setIncrement('followers', -1);
        await targetUser.save();
      }

      // Send follow notification
      if (newFollowingState) {
        await _sendFollowNotification(targetUserId);
        // Award XP
        try {
          Get.find<ProgressionService>().earnXP('follow_user');
          Get.find<ProgressionService>().checkBadge('first_follow');
        } catch (_) {}
      }

      final user = viewedUser.value;
      if (user != null) {
        viewedUser.value = user.copyWith(
          followers: followersCount.value,
          following: followingCount.value,
        );
      }
    } catch (e) {
      // Rollback on error
      isFollowing.value = !newFollowingState;
      followersCount.value += newFollowingState ? -1 : 1;
      Get.snackbar(
        'Error',
        'Failed to update follow status',
        backgroundColor: Get.theme.colorScheme.error,
      );
      Get.log('[ProfileController] Toggle follow error: $e');
    }
  }

  Future<void> _sendFollowNotification(String targetUserId) async {
    try {
      final notif = ParseObject('Notification')
        ..set('type', 'follow')
        ..set('fromUserId', _currentUserId)
        ..set('toUserId', targetUserId)
        ..set('read', false);
      await notif.save();
    } catch (e) {
      Get.log('[ProfileController] Send follow notification error: $e');
    }
  }

  void _handleMockFollow(bool isFollowing, String targetUserId) {
    final user = viewedUser.value;
    if (user != null) {
      viewedUser.value = user.copyWith(
        followers: followersCount.value,
      );
    }

    Get.snackbar(
      isFollowing ? '✅ Following' : 'Unfollowed',
      isFollowing
          ? 'You are now following ${user?.displayName ?? 'this user'}'
          : 'You unfollowed ${user?.displayName ?? 'this user'}',
      backgroundColor: isFollowing
          ? Get.theme.colorScheme.primary
          : Get.theme.colorScheme.secondary,
      colorText: Get.theme.colorScheme.onPrimary,
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.BOTTOM,
    );

    if (isFollowing) {
      try {
        Get.find<ProgressionService>().earnXP('follow_user');
        Get.find<ProgressionService>().checkBadge('first_follow');
      } catch (_) {}
    }
  }

  Future<void> updateAvatar() async {
    if (_isMock) {
      Get.snackbar('Mock Mode', 'Avatar update simulated');
      return;
    }

    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        isLoading.value = true;
        // Upload to Parse Storage
        final url = await ParseRepository.to
            .uploadFile(image.path, name: 'avatar_$_currentUserId.jpg');

        if (url != null && _currentUserId != null) {
          // Update user profile
          final user = await ParseUser.currentUser() as ParseUser;
          user.set('photoUrl', url);
          user.set('avatar', url); // Some places use avatar, some use photoUrl
          await user.save();

          // Update local state
          if (viewedUser.value?.uid == _currentUserId) {
            viewedUser.value = viewedUser.value?.copyWith(avatar: url);
          }

          // Update AuthController
          Get.find<AuthController>().currentUser.value =
              Get.find<AuthController>()
                  .currentUser
                  .value
                  ?.copyWith(avatar: url);

          Get.snackbar(
            'Success',
            'Avatar updated successfully',
            backgroundColor: Get.theme.colorScheme.primary,
            colorText: Get.theme.colorScheme.onPrimary,
          );
        } else {
          Get.snackbar('Error', 'Failed to upload avatar');
        }
      }
    } catch (e) {
      Get.log('[ProfileController] Update avatar error: $e');
      Get.snackbar('Error', 'An error occurred while updating avatar');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    isLoading.value = true;
    try {
      if (_isMock) {
        viewedUser.value = updatedUser;
        Get.back();
        Get.snackbar('Success', 'Profile updated (mock mode)');
        return;
      }

      ParseObject('User')
        ..objectId = updatedUser.uid
        ..set('username', updatedUser.username)
        ..set('displayName', updatedUser.displayName)
        ..set('bio', updatedUser.bio)
        ..set('gender', updatedUser.gender)
        ..set('avatar', updatedUser.avatar)
        ..set('city', updatedUser.city)
        ..set('country', updatedUser.country)
        ..save();

      viewedUser.value = updatedUser;
      Get.back();
      Get.snackbar('Success', 'Profile updated successfully');
    } catch (e) {
      Get.log('[ProfileController] updateProfile error: $e');
      Get.snackbar('Error', 'Failed to update profile');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> blockUser(String userId) async {
    final currentUid = _currentUserId;
    if (currentUid == null) return;

    if (_isMock) {
      Get.snackbar(
        '🚫 User Blocked',
        'User has been blocked',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      // Direct Parse Block
      final blockObj = ParseObject('BlockedUser')
        ..set('userId', currentUid)
        ..set('blockedUserId', userId);
      await blockObj.save();

      // Also unfollow if following
      if (isFollowing.value) {
        await toggleFollow(userId);
      }

      Get.snackbar(
        '🚫 User Blocked',
        'User has been blocked and removed from your feed',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.log('[ProfileController] blockUser error: $e');
      Get.snackbar('Error', 'Failed to block user',
          backgroundColor: Get.theme.colorScheme.error);
    }
  }

  Future<void> reportUser(String userId, String reason) async {
    final user = viewedUser.value;
    Get.toNamed(
      '/report-user',
      arguments: {
        'targetId': userId,
        'targetType': 'user',
        'userName': user?.displayName ?? 'This User',
      },
    );
  }

  /// Get suggested users to follow
  Future<List<UserModel>> getSuggestedUsers() async {
    if (_isMock) {
      return MockData.users
          .where((u) => u.uid != _currentUserId)
          .take(5)
          .toList();
    }

    try {
      final query = QueryBuilder<ParseObject>(ParseObject('User'))
        ..whereNotEqualTo('objectId', _currentUserId)
        ..setLimit(10);
      final results = await query.find();

      return results.map((doc) {
        return UserModel.fromMap({...doc.toJson(), 'uid': doc.objectId});
      }).toList();
    } catch (e) {
      Get.log('[ProfileController] Get suggested users error: $e');
      return [];
    }
  }
}
