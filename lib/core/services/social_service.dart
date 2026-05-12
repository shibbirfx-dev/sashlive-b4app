import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../mock/mock_data.dart';
import '../mock/mock_service.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import 'parse_repository.dart';

/// SocialService — unified social graph operations:
///  - Follow / unfollow with Parse persistence
///  - Block / unblock users
///  - Mute / unmute users
///  - Post sharing (native share sheet)
///  - Comment reactions
///  - Hashtag follow
///  - Referral / Invite rewards
class SocialService extends GetxService {
  ParseRepository get _parseRepo => ParseRepository.to;


  // ── Follow / Unfollow ──────────────────────────────────────────────────────

  /// Follow a user. Returns true on success.
  Future<bool> followUser({
    required String currentUserId,
    required String targetUserId,
  }) async {
    if (currentUserId == targetUserId) return false;
    if (MockService.enabled) {
      debugPrint('[SocialService] MOCK: $currentUserId follows $targetUserId');
      return true;
    }
    try {
      // 1. Create follow record
      await _parseRepo.create('user_following', {
        'followerId': currentUserId,
        'followingId': targetUserId,
        'followedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      });

      // 2. Increment counters (sequential)
      final followerData = await _parseRepo.getDoc('users', currentUserId);
      final targetData = await _parseRepo.getDoc('users', targetUserId);
      
      if (followerData != null) {
        await _parseRepo.updateDoc('users', currentUserId, {
          'following': (followerData['following'] as int? ?? 0) + 1,
        });
      }
      
      if (targetData != null) {
        await _parseRepo.updateDoc('users', targetUserId, {
          'followers': (targetData['followers'] as int? ?? 0) + 1,
        });
      }
      return true;
    } catch (e) {
      debugPrint('[SocialService] followUser error: $e');
      return false;
    }
  }

  /// Unfollow a user. Returns true on success.
  Future<bool> unfollowUser({
    required String currentUserId,
    required String targetUserId,
  }) async {
    if (MockService.enabled) {
      debugPrint(
          '[SocialService] MOCK: $currentUserId unfollows $targetUserId');
      return true;
    }
    try {
      // 1. Find and delete follow record
      final docs = await _parseRepo.getCollection(
        'user_following',
        where: [['followerId', '==', currentUserId], ['followingId', '==', targetUserId]],
        limit: 1,
      );
      
      if (docs.isNotEmpty) {
        await _parseRepo.delete('user_following', docs.first['objectId']);

        // 2. Decrement counters
        final followerData = await _parseRepo.getDoc('users', currentUserId);
        final targetData = await _parseRepo.getDoc('users', targetUserId);
        
        if (followerData != null) {
          await _parseRepo.updateDoc('users', currentUserId, {
            'following': (followerData['following'] as int? ?? 0) - 1,
          });
        }
        
        if (targetData != null) {
          await _parseRepo.updateDoc('users', targetUserId, {
            'followers': (targetData['followers'] as int? ?? 0) - 1,
          });
        }
      }
      return true;
    } catch (e) {
      debugPrint('[SocialService] unfollowUser error: $e');
      return false;
    }
  }

  /// Check if currentUser follows targetUser
  Future<bool> isFollowing({
    required String currentUserId,
    required String targetUserId,
  }) async {
    if (MockService.enabled) return false;
    try {
      final docs = await _parseRepo.getCollection(
        'user_following',
        where: [['followerId', '==', currentUserId], ['followingId', '==', targetUserId]],
        limit: 1,
      );
      return docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Fetch followers list for a user
  Future<List<UserModel>> fetchFollowers(String userId,
      {int limit = 50}) async {
    if (MockService.enabled) {
      return MockData.users.take(limit).toList();
    }
    try {
      final docs = await _parseRepo.getCollection(
        'user_following',
        where: [['followingId', '==', userId]],
        limit: limit,
      );
      
      final followerIds = docs.map((d) => d['followerId'] as String).toList();
      
      final users = await Future.wait(
        followerIds.map((uid) => _parseRepo.getDoc('users', uid)),
      );
      
      return users
          .where((d) => d != null)
          .map((d) => UserModel.fromMap(d!..['uid'] = d['objectId']))
          .toList();
    } catch (e) {
      debugPrint('[SocialService] fetchFollowers error: $e');
      return [];
    }
  }

  /// Fetch following list for a user
  Future<List<UserModel>> fetchFollowing(String userId,
      {int limit = 50}) async {
    if (MockService.enabled) {
      return MockData.users.take(limit).toList();
    }
    try {
      final docs = await _parseRepo.getCollection(
        'user_following',
        where: [['followerId', '==', userId]],
        limit: limit,
      );
      
      final followingIds = docs.map((d) => d['followingId'] as String).toList();
      
      final users = await Future.wait(
        followingIds.map((uid) => _parseRepo.getDoc('users', uid)),
      );
      
      return users
          .where((d) => d != null)
          .map((d) => UserModel.fromMap(d!..['uid'] = d['objectId']))
          .toList();
    } catch (e) {
      debugPrint('[SocialService] fetchFollowing error: $e');
      return [];
    }
  }

  // ── Block / Unblock ────────────────────────────────────────────────────────

  Future<bool> blockUser({
    required String currentUserId,
    required String targetUserId,
    String? reason,
  }) async {
    if (MockService.enabled) {
      debugPrint('[SocialService] MOCK: $currentUserId blocks $targetUserId');
      return true;
    }
    try {
      await _parseRepo.create('blocked_users', {
        'userId': currentUserId,
        'targetUserId': targetUserId,
        'blockedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        'reason': reason,
      });
      // Also unfollow if following
      await unfollowUser(
        currentUserId: currentUserId,
        targetUserId: targetUserId,
      );
      return true;
    } catch (e) {
      debugPrint('[SocialService] blockUser error: $e');
      return false;
    }
  }

  Future<bool> unblockUser({
    required String currentUserId,
    required String targetUserId,
  }) async {
    if (MockService.enabled) return true;
    try {
      final docs = await _parseRepo.getCollection(
        'blocked_users',
        where: [['userId', '==', currentUserId], ['targetUserId', '==', targetUserId]],
        limit: 1,
      );
      if (docs.isNotEmpty) {
        await _parseRepo.delete('blocked_users', docs.first['objectId']);
      }
      return true;
    } catch (e) {
      debugPrint('[SocialService] unblockUser error: $e');
      return false;
    }
  }

  Future<List<String>> fetchBlockedUserIds(String userId) async {
    if (MockService.enabled) return [];
    try {
      final docs = await _parseRepo.getCollection(
        'blocked_users',
        where: [['userId', '==', userId]],
      );
      return docs.map((d) => d['targetUserId'] as String).toList();
    } catch (e) {
      return [];
    }
  }

  // ── Mute / Unmute ──────────────────────────────────────────────────────────

  Future<bool> muteUser({
    required String currentUserId,
    required String targetUserId,
  }) async {
    if (MockService.enabled) return true;
    try {
      await _parseRepo.create('muted_users', {
        'userId': currentUserId,
        'targetUserId': targetUserId,
        'mutedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> unmuteUser({
    required String currentUserId,
    required String targetUserId,
  }) async {
    if (MockService.enabled) return true;
    try {
      final docs = await _parseRepo.getCollection(
        'muted_users',
        where: [['userId', '==', currentUserId], ['targetUserId', '==', targetUserId]],
        limit: 1,
      );
      if (docs.isNotEmpty) {
        await _parseRepo.delete('muted_users', docs.first['objectId']);
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Post sharing ───────────────────────────────────────────────────────────

  /// Share a post via native share sheet
  Future<void> sharePost(PostModel post) async {
    try {
      final text = post.caption.isNotEmpty
          ? '${post.caption}\n\nShared from SashLive 🔥\nhttps://sashlive.app/post/${post.id}'
          : 'Check this out on SashLive!\nhttps://sashlive.app/post/${post.id}';
      await Share.share(text);
    } catch (e) {
      debugPrint('[SocialService] sharePost error: $e');
    }
  }

  /// Share a user profile
  Future<void> shareProfile(UserModel user) async {
    try {
      final text =
          'Follow ${user.displayName} on SashLive!\nhttps://sashlive.app/user/${user.uid}';
      await Share.share(text);
    } catch (e) {
      debugPrint('[SocialService] shareProfile error: $e');
    }
  }

  // ── Comment reactions ──────────────────────────────────────────────────────

  /// Add a reaction to a comment
  Future<bool> reactToComment({
    required String postId,
    required String commentId,
    required String userId,
    required String emoji,
  }) async {
    if (MockService.enabled) return true;
    try {
      await _parseRepo.create('comment_reactions', {
        'postId': postId,
        'commentId': commentId,
        'userId': userId,
        'emoji': emoji,
        'reactedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      });
      return true;
    } catch (e) {
      debugPrint('[SocialService] reactToComment error: $e');
      return false;
    }
  }

  // ── Hashtag follow ─────────────────────────────────────────────────────────

  Future<bool> followHashtag({
    required String userId,
    required String hashtag,
  }) async {
    if (MockService.enabled) return true;
    try {
      await _parseRepo.create('user_followed_hashtags', {
        'userId': userId,
        'hashtag': hashtag,
        'followedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> unfollowHashtag({
    required String userId,
    required String hashtag,
  }) async {
    if (MockService.enabled) return true;
    try {
      final docs = await _parseRepo.getCollection(
        'user_followed_hashtags',
        where: [['userId', '==', userId], ['hashtag', '==', hashtag]],
        limit: 1,
      );
      if (docs.isNotEmpty) {
        await _parseRepo.delete('user_followed_hashtags', docs.first['objectId']);
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Referral / Invite ──────────────────────────────────────────────────────

  /// Record a successful referral and distribute rewards
  Future<bool> recordReferral({
    required String referrerId,
    required String newUserId,
    required String inviteCode,
  }) async {
    if (MockService.enabled) {
      debugPrint(
          '[SocialService] MOCK: referral recorded $referrerId -> $newUserId');
      return true;
    }
    try {
      // Record referral
      await _parseRepo.create('referrals', {
        'referrerId': referrerId,
        'newUserId': newUserId,
        'inviteCode': inviteCode,
        'rewardDistributed': false,
      });

      // Increment referrer's invite count
      final referrerData = await _parseRepo.getDoc('users', referrerId);
      if (referrerData != null) {
        await _parseRepo.updateDoc('users', referrerId, {
          'totalInvites': (referrerData['totalInvites'] as int? ?? 0) + 1,
        });
      }

      // Distribute rewards (500 coins each)
      await _distributeReferralReward(
          referrerId: referrerId, newUserId: newUserId);
      return true;
    } catch (e) {
      debugPrint('[SocialService] recordReferral error: $e');
      return false;
    }
  }

  Future<void> _distributeReferralReward({
    required String referrerId,
    required String newUserId,
  }) async {
    const rewardCoins = 500;
    
    final referrerData = await _parseRepo.getDoc('users', referrerId);
    final newUserData = await _parseRepo.getDoc('users', newUserId);
    
    if (referrerData != null) {
      await _parseRepo.updateDoc('users', referrerId, {
        'coins': (referrerData['coins'] as int? ?? 0) + rewardCoins,
      });
    }
    
    if (newUserData != null) {
      await _parseRepo.updateDoc('users', newUserId, {
        'coins': (newUserData['coins'] as int? ?? 0) + rewardCoins,
      });
    }
  }

  /// Fetch referral history for a user
  Future<List<Map<String, dynamic>>> fetchReferralHistory(String userId) async {
    if (MockService.enabled) {
      return [
        {
          'name': 'Luna Star',
          'avatar': 'https://i.pravatar.cc/150?img=5',
          'joinedAt': DateTime.now()
              .subtract(const Duration(days: 5))
              .toIso8601String(),
          'coinsEarned': 500,
          'status': 'active',
        },
        {
          'name': 'Alex Gamer',
          'avatar': 'https://i.pravatar.cc/150?img=8',
          'joinedAt': DateTime.now()
              .subtract(const Duration(days: 12))
              .toIso8601String(),
          'coinsEarned': 500,
          'status': 'active',
        },
      ];
    }
    try {
      final docs = await _parseRepo.getCollection(
        'referrals',
        where: [['referrerId', '==', userId]],
        orderBy: 'createdAt',
        descending: true,
      );
      return docs;
    } catch (e) {
      return [];
    }
  }
}
