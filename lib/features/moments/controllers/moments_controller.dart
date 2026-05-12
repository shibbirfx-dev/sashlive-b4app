import 'dart:async';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class MomentsController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;
  bool get _isMock => MockService.enabled;

  final RxList<Map<String, dynamic>> moments = <Map<String, dynamic>>[].obs;
  final RxInt currentMomentIndex = 0.obs;
  final RxBool isLoading = false.obs;
  StreamSubscription? _momentsSub;

  Map<String, dynamic>? get currentMoment =>
      currentMomentIndex.value < moments.length
          ? moments[currentMomentIndex.value]
          : null;

  @override
  void onInit() {
    super.onInit();
    loadMoments();
  }

  @override
  void onClose() {
    _momentsSub?.cancel();
    super.onClose();
  }

  Future<void> loadMoments() async {
    isLoading.value = true;
    try {
      if (_isMock) {
        _loadMockMoments();
        return;
      }
      await _fetchFromParse();
      _startRealtimeListener();
    } catch (e) {
      Get.log('MomentsController error: $e');
      _loadMockMoments();
    } finally {
      isLoading.value = false;
    }
  }

  void _loadMockMoments() {
    moments.value = MockData.users
        .map((u) => {
              'id': 'moment_${u.uid}',
              'userId': u.uid,
              'userName': u.displayName,
              'userAvatar': u.avatar,
              'type': 'image',
              'imageUrl': 'https://picsum.photos/seed/${u.uid}/400/600',
              'thumbnail': 'https://picsum.photos/seed/${u.uid}/400/600',
              'text': u.bio,
              'likeCount': u.totalGiftsReceived ~/ 100,
              'viewCount': u.followers ~/ 10,
              'isViewed': false,
              'createdAt': DateTime.now()
                  .subtract(Duration(hours: MockData.users.indexOf(u) * 2)),
            })
        .toList();
  }

  Future<void> _fetchFromParse() async {
    final cutoff = DateTime.now().subtract(const Duration(hours: 24));
    
    final docs = await _parseRepo.getCollection(
      'moments',
      filters: {'createdAt': {r'$gte': {'__type': 'Date', 'iso': cutoff.toIso8601String()}}},
      orderBy: 'createdAt',
      descending: true,
      limit: 50,
    );
    moments.value = docs.map((d) => {...d, 'id': d['objectId']}).toList();
  }

  void _startRealtimeListener() {
    if (_isMock) return;
    final cutoff = DateTime.now().subtract(const Duration(hours: 24));
    
    _momentsSub?.cancel();
    _momentsSub = _parseRepo.collectionStream(
      'moments',
      filters: {'createdAt': {r'$gte': {'__type': 'Date', 'iso': cutoff.toIso8601String()}}},
      orderBy: 'createdAt',
      descending: true,
      limit: 50,
    ).listen((docs) {
      moments.value = docs.map((d) => {...d, 'id': d['objectId']}).toList();
    }, onError: (e) => Get.log('MomentsController stream error: $e'));
  }

  void viewMoment(int index) {
    currentMomentIndex.value = index;
    Get.toNamed(AppRoutes.viewMoment);
    _markAsViewed(moments[index]['id'] as String);
  }

  void nextMoment() {
    if (currentMomentIndex.value < moments.length - 1) {
      currentMomentIndex.value++;
      _markAsViewed(moments[currentMomentIndex.value]['id'] as String);
    }
  }

  void previousMoment() {
    if (currentMomentIndex.value > 0) {
      currentMomentIndex.value--;
    }
  }

  Future<void> likeMoment() async {
    final moment = currentMoment;
    if (moment == null) return;
    final user = Get.find<AuthController>().currentUser.value;
    final uid = user?.uid;

    // Optimistic update
    final idx = moments.indexWhere((m) => m['id'] == moment['id']);
    if (idx != -1) {
      moments[idx] = {
        ...moments[idx],
        'likeCount': (moments[idx]['likeCount'] as int? ?? 0) + 1,
      };
    }

    if (_isMock || uid == null) return;
    
    // In Parse, we can't easily do increment and arrayUnion in one call with ParseRepository as written
    // So we'll fetch and update
    try {
      final doc = await _parseRepo.getById('moments', moment['id'] as String);
      if (doc != null) {
        final currentLikes = List<String>.from(doc['likes'] ?? []);
        if (!currentLikes.contains(uid)) {
          currentLikes.add(uid);
          await _parseRepo.update('moments', moment['id'] as String, {
            'likeCount': (doc['likeCount'] as int? ?? 0) + 1,
            'likes': currentLikes,
          });
        }
      }
    } catch (e) {
      Get.log('likeMoment error: $e');
    }
  }

  Future<void> commentOnMoment(String text) async {
    final moment = currentMoment;
    if (moment == null) return;
    final user = Get.find<AuthController>().currentUser.value;
    final uid = user?.uid;

    if (_isMock || uid == null) {
      Get.snackbar('Comment Posted', 'Your comment has been added');
      return;
    }

    try {
      await _parseRepo.create('moment_comments', {
        'momentId': moment['id'],
        'userId': uid,
        'text': text,
      });
    } catch (e) {
      Get.log('commentOnMoment error: $e');
    }
  }

  Future<void> _markAsViewed(String momentId) async {
    final idx = moments.indexWhere((m) => m['id'] == momentId);
    if (idx >= 0) {
      moments[idx] = {...moments[idx], 'isViewed': true};
    }
    if (_isMock) return;
    final user = Get.find<AuthController>().currentUser.value;
    final uid = user?.uid;
    if (uid == null) return;

    try {
      final doc = await _parseRepo.getById('moments', momentId);
      if (doc != null) {
        final currentViews = List<String>.from(doc['views'] ?? []);
        if (!currentViews.contains(uid)) {
          currentViews.add(uid);
          await _parseRepo.update('moments', momentId, {
            'viewCount': (doc['viewCount'] as int? ?? 0) + 1,
            'views': currentViews,
          });
        }
      }
    } catch (e) {
      Get.log('markAsViewed error: $e');
    }
  }

  Future<void> createMoment({
    required String imageUrl,
    String? videoUrl,
    String? text,
  }) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    if (_isMock) {
      moments.insert(0, {
        'id': 'moment_new_${DateTime.now().millisecondsSinceEpoch}',
        'userId': user.uid,
        'userName': user.displayName,
        'userAvatar': user.avatar,
        'type': videoUrl != null ? 'video' : 'image',
        'imageUrl': imageUrl,
        'videoUrl': videoUrl,
        'thumbnail': imageUrl,
        'text': text,
        'likeCount': 0,
        'viewCount': 0,
        'isViewed': false,
        'createdAt': DateTime.now(),
      });
      Get.snackbar('Success', 'Moment posted!',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      await _parseRepo.create('moments', {
        'userId': user.uid,
        'userName': user.displayName,
        'userAvatar': user.avatar,
        'type': videoUrl != null ? 'video' : 'image',
        'imageUrl': imageUrl,
        'videoUrl': videoUrl,
        'text': text,
        'likeCount': 0,
        'viewCount': 0,
        'likes': [],
        'views': [],
      });
      Get.snackbar('Success', 'Moment posted!',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.log('createMoment error: $e');
    }
  }

  Future<void> deleteMoment(String momentId) async {
    moments.removeWhere((m) => m['id'] == momentId);
    if (_isMock) return;
    try {
      await _parseRepo.delete('moments', momentId);
    } catch (e) {
      Get.log('deleteMoment error: $e');
    }
  }
}
