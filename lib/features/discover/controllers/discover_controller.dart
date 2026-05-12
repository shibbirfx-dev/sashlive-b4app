import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/models/user_model.dart';
import '../../auth/controllers/auth_controller.dart';

class DiscoverController extends GetxController {
  String? get _currentUid => Get.find<AuthController>().currentUser.value?.uid;

  bool get _isMock => MockService.enabled;

  // ── State ──────────────────────────────────────────────────────────────────
  final RxBool isLoading = false.obs;
  final RxBool isSearching = false.obs;
  final RxBool isLoadingNearby = false.obs;

  // Search
  final RxString searchQuery = ''.obs;
  final RxList<UserModel> searchResults = <UserModel>[].obs;
  final RxList<PostModel> searchPostResults = <PostModel>[].obs;
  final RxList<String> recentSearches = <String>[].obs;
  final RxString searchTab = 'users'.obs; // users, posts, lives, hashtags

  // Trending
  final RxList<Map<String, dynamic>> trendingTopics =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> trendingHashtags =
      <Map<String, dynamic>>[].obs;
  final RxList<UserModel> trendingHosts = <UserModel>[].obs;

  // Recommended
  final RxList<UserModel> recommendedUsers = <UserModel>[].obs;
  final RxList<PostModel> recommendedPosts = <PostModel>[].obs;

  // Nearby
  final RxList<UserModel> nearbyUsers = <UserModel>[].obs;
  final RxDouble userLatitude = 0.0.obs;
  final RxDouble userLongitude = 0.0.obs;
  final RxBool locationPermissionGranted = false.obs;
  final RxDouble nearbyRadius = 50.0.obs; // km

  // AI Recommendations
  final RxList<UserModel> aiRecommendedUsers = <UserModel>[].obs;
  final RxList<Map<String, dynamic>> aiRecommendedContent =
      <Map<String, dynamic>>[].obs;
  final RxList<String> userInterests = <String>['Music', 'Gaming', 'Dance'].obs;

  // Pagination
  final RxBool hasMoreUsers = true.obs;
  final RxBool hasMorePosts = true.obs;
  static const int _pageSize = 20;
  @override
  void onInit() {
    super.onInit();
    loadDiscoverContent();
    debounce(searchQuery, _onSearchChanged,
        time: const Duration(milliseconds: 400));
  }

  // ─── Load ──────────────────────────────────────────────────────────────────

  Future<void> loadDiscoverContent() async {
    isLoading.value = true;
    try {
      await Future.wait([
        _loadTrending(),
        _loadRecommended(),
        _loadAiRecommendations(),
      ]);
    } catch (e) {
      debugPrint('[DiscoverController] loadDiscoverContent error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadTrending() async {
    if (_isMock) {
      trendingTopics.value = [
        {'tag': '#LiveStreaming', 'count': 45200, 'trend': '+12%'},
        {'tag': '#PKBattle', 'count': 38900, 'trend': '+8%'},
        {'tag': '#MusicLive', 'count': 29400, 'trend': '+15%'},
        {'tag': '#DanceChallenge', 'count': 24100, 'trend': '+22%'},
        {'tag': '#GamingLive', 'count': 19800, 'trend': '+5%'},
        {'tag': '#TalentShow', 'count': 15600, 'trend': '+18%'},
        {'tag': '#FoodLive', 'count': 12300, 'trend': '+3%'},
        {'tag': '#FitnessLive', 'count': 9800, 'trend': '+9%'},
      ];
      trendingHashtags.value = trendingTopics
          .map((t) => {'tag': t['tag'], 'count': t['count']})
          .toList();
      trendingHosts.value =
          MockData.users.where((u) => u.isHost).take(6).toList();
      return;
    }

    try {
      // Trending hashtags from Parse
      final hashtagSnap = QueryBuilder<ParseObject>(ParseObject('Hashtag'))
        ..orderByDescending('count')
        ..setLimit(10);
      final hashtagRes = await hashtagSnap.find();
      if (hashtagRes.isNotEmpty) {
        trendingHashtags.value = hashtagRes
            .map((d) =>
                {'tag': '#${d.objectId}', 'count': d.get<int>('count') ?? 0})
            .toList();
      }

      // Trending hosts (most viewers in last 24h)
      final hostSnap = QueryBuilder<ParseObject>(ParseObject('User'))
        ..whereEqualTo('isHost', true)
        ..orderByDescending('totalGiftsReceived')
        ..setLimit(6);
      final hostsSnap = await hostSnap.find();
      if (hostsSnap.isNotEmpty) {
        trendingHosts.value = hostsSnap
            .map((d) => UserModel.fromMap({...d.toJson(), 'uid': d.objectId}))
            .toList();
      }
    } catch (e) {
      debugPrint('[DiscoverController] _loadTrending error: $e');
    }
  }

  Future<void> _loadRecommended() async {
    if (_isMock) {
      recommendedUsers.value = MockData.users.take(8).toList();
      recommendedPosts.value = MockData.posts.take(10).toList();
      return;
    }

    try {
      final uid = _currentUid;
      if (uid == null) return;

      // Get users the current user doesn't follow
      final query = QueryBuilder<ParseObject>(ParseObject('User'))
        ..whereEqualTo('objectId', uid);
      final result = await query.first();
      final following = List<String>.from(
          result != null ? result.get<List>('followingIds') ?? [] : []);

      final usersQuery = QueryBuilder<ParseObject>(ParseObject('User'))
        ..whereEqualTo('isHost', true)
        ..orderByDescending('followers')
        ..setLimit(_pageSize);
      final usersSnap = await usersQuery.find();

      if (usersSnap.isNotEmpty) {
        recommendedUsers.value = usersSnap
            .where((d) => d.objectId != uid && !following.contains(d.objectId))
            .map((d) => UserModel.fromMap({...d.toJson(), 'uid': d.objectId}))
            .take(8)
            .toList();
      }

      // Recommended posts
      final postsSnap = QueryBuilder<ParseObject>(ParseObject('Post'))
        ..whereEqualTo('isPublic', true)
        ..orderByDescending('likes')
        ..setLimit(10);
      final postsResult = await postsSnap.find();

      if (postsResult.isNotEmpty) {
        recommendedPosts.value = postsResult
            .map((d) => PostModel.fromMap({...d.toJson(), 'id': d.objectId}))
            .toList();
      }
    } catch (e) {
      debugPrint('[DiscoverController] _loadRecommended error: $e');
    }
  }

  Future<void> _loadAiRecommendations() async {
    if (_isMock) {
      // Simulate AI recommendations based on mock user interests
      aiRecommendedUsers.value = MockData.users.reversed.take(6).toList();
      aiRecommendedContent.value = [
        {
          'type': 'live',
          'title': 'Music Live — Luna Star',
          'reason': 'Based on your interests',
          'score': 0.95,
        },
        {
          'type': 'post',
          'title': 'Dance Challenge #1',
          'reason': 'Trending in your area',
          'score': 0.88,
        },
        {
          'type': 'user',
          'title': 'Alex Gamer',
          'reason': 'Similar to users you follow',
          'score': 0.82,
        },
      ];
      return;
    }

    // Production: call AI recommendation Cloud Function
    try {
      final uid = _currentUid;
      if (uid == null) return;

      final userDoc = QueryBuilder<ParseObject>(ParseObject('User'))
        ..whereEqualTo('objectId', uid);
      final userRes = await userDoc.first();

      final interests = List<String>.from(
          userRes != null ? userRes.get<List>('interests') ?? [] : []);

      if (interests.isEmpty) {
        await _loadRecommended();
        aiRecommendedUsers.value = recommendedUsers;
        return;
      }

      final query = QueryBuilder<ParseObject>(ParseObject('User'))
        ..whereContainedIn('interests', interests)
        ..setLimit(6);
      final snap = await query.find();

      if (snap.isNotEmpty) {
        aiRecommendedUsers.value = snap
            .where((d) => d.objectId != uid)
            .map((d) => UserModel.fromMap({...d.toJson(), 'uid': d.objectId}))
            .toList();
      }
    } catch (e) {
      debugPrint('[DiscoverController] _loadAiRecommendations error: $e');
    }
  }

  // ─── Search ────────────────────────────────────────────────────────────────

  void _onSearchChanged(String query) {
    if (query.trim().isEmpty) {
      searchResults.clear();
      searchPostResults.clear();
      return;
    }
    search(query.trim());
  }

  Future<void> search(String query, {bool refresh = false}) async {
    if (query.isEmpty) return;
    isSearching.value = true;

    if (refresh) {
      hasMoreUsers.value = true;
      hasMorePosts.value = true;
      searchResults.clear();
      searchPostResults.clear();
    }

    // Add to recent searches
    if (!recentSearches.contains(query)) {
      recentSearches.insert(0, query);
      if (recentSearches.length > 10) recentSearches.removeLast();
    }

    try {
      if (_isMock) {
        await _searchMock(query);
        return;
      }
      await _searchParse(query);
    } catch (e) {
      debugPrint('[DiscoverController] search error: $e');
    } finally {
      isSearching.value = false;
    }
  }

  Future<void> _searchMock(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final q = query.toLowerCase();

    searchResults.value = MockData.users
        .where((u) =>
            u.displayName.toLowerCase().contains(q) ||
            u.username.toLowerCase().contains(q))
        .toList();

    searchPostResults.value = MockData.posts
        .where((p) =>
            p.caption.toLowerCase().contains(q) ||
            p.tags.any((h) => h.toLowerCase().contains(q)))
        .toList();
  }

  Future<void> _searchParse(String query) async {
    final q = query.toLowerCase();

    // Search users by username prefix
    final usersSnap = QueryBuilder<ParseObject>(ParseObject('User'))
      ..whereGreaterThanOrEqualsTo('usernameLower', q)
      ..whereLessThan('usernameLower', '${q}z')
      ..setLimit(_pageSize);
    final usersResult = await usersSnap.find();

    if (usersResult.isNotEmpty) {
      searchResults.value = usersResult
          .map((d) => UserModel.fromMap({...d.toJson(), 'uid': d.objectId}))
          .toList();
    } else {
      searchResults.clear();
    }

    // Search posts by hashtag
    final postsSnap = QueryBuilder<ParseObject>(ParseObject('Post'))
      ..whereArrayContainsAll('tags', [query.replaceAll('#', '')])
      ..orderByDescending('createdAt')
      ..setLimit(_pageSize);
    final postsResult = await postsSnap.find();

    if (postsResult.isNotEmpty) {
      searchPostResults.value = postsResult
          .map((d) => PostModel.fromMap({...d.toJson(), 'id': d.objectId}))
          .toList();
    } else {
      searchPostResults.clear();
    }
  }

  void clearSearch() {
    searchQuery.value = '';
    searchResults.clear();
    searchPostResults.clear();
  }

  void clearRecentSearches() => recentSearches.clear();

  // ─── Nearby ────────────────────────────────────────────────────────────────

  Future<void> loadNearbyUsers() async {
    isLoadingNearby.value = true;
    try {
      if (_isMock) {
        await Future.delayed(const Duration(milliseconds: 500));
        nearbyUsers.value = MockData.users.take(10).toList();
        locationPermissionGranted.value = true;
        return;
      }

      // Request location permission
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        locationPermissionGranted.value = false;
        return;
      }

      locationPermissionGranted.value = true;
      final position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.medium),
      );

      userLatitude.value = position.latitude;
      userLongitude.value = position.longitude;

      // Update user's location in Parse
      final uid = _currentUid;
      if (uid != null) {
        final userObj = ParseObject('User')..objectId = uid;
        userObj.set(
            'location',
            ParseGeoPoint(
                latitude: position.latitude, longitude: position.longitude));
        await userObj.save();
      }

      // Query nearby users
      final query = QueryBuilder<ParseObject>(ParseObject('User'))
        ..whereEqualTo('isOnline', true)
        ..setLimit(50);
      final snap = await query.find();

      // Filter by distance
      final nearby = <UserModel>[];
      if (snap.isNotEmpty) {
        for (final doc in snap) {
          if (doc.objectId == uid) continue;
          final loc = doc.get<Map<String, dynamic>>('location');
          if (loc == null) continue;

          final lat = (loc['lat'] as num?)?.toDouble() ?? 0;
          final lng = (loc['lng'] as num?)?.toDouble() ?? 0;
          final dist = Geolocator.distanceBetween(
                position.latitude,
                position.longitude,
                lat,
                lng,
              ) /
              1000; // km

          if (dist <= nearbyRadius.value) {
            nearby
                .add(UserModel.fromMap({...doc.toJson(), 'uid': doc.objectId}));
          }
        }
      }

      nearbyUsers.value = nearby;
    } catch (e) {
      debugPrint('[DiscoverController] loadNearbyUsers error: $e');
      // Fallback to mock
      nearbyUsers.value = MockData.users.take(8).toList();
    } finally {
      isLoadingNearby.value = false;
    }
  }

  // ─── Hashtag Feed ──────────────────────────────────────────────────────────

  Future<List<PostModel>> loadHashtagFeed(String hashtag,
      {bool refresh = false}) async {
    if (_isMock) {
      return MockData.posts
          .where((p) =>
              p.tags.any((h) => h.toLowerCase() == hashtag.toLowerCase()))
          .toList();
    }

    try {
      final query = QueryBuilder<ParseObject>(ParseObject('Post'))
        ..whereArrayContainsAll('tags', [hashtag.replaceAll('#', '')])
        ..orderByDescending('createdAt')
        ..setLimit(_pageSize);
      final snap = await query.find();

      if (snap.isNotEmpty) {
        return snap
            .map((d) => PostModel.fromMap({...d.toJson(), 'id': d.objectId}))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('[DiscoverController] loadHashtagFeed error: $e');
      return [];
    }
  }

  // ─── Location Feed ─────────────────────────────────────────────────────────

  Future<List<PostModel>> loadLocationFeed(String location) async {
    if (_isMock) {
      return MockData.posts.take(8).toList();
    }

    try {
      final query = QueryBuilder<ParseObject>(ParseObject('Post'))
        ..whereEqualTo('location', location)
        ..orderByDescending('createdAt')
        ..setLimit(_pageSize);
      final snap = await query.find();

      if (snap.isNotEmpty) {
        return snap
            .map((d) => PostModel.fromMap({...d.toJson(), 'id': d.objectId}))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('[DiscoverController] loadLocationFeed error: $e');
      return [];
    }
  }

  // ─── Refresh ───────────────────────────────────────────────────────────────

  @override
  Future<void> refresh() async {
    await loadDiscoverContent();
  }
}
