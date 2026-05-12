import 'dart:async';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class EventsController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;
  bool get _isMock => MockService.enabled;

  final RxBool isLoading = false.obs;
  final RxList<Map<String, dynamic>> activeEvents =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> upcomingEvents =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> pastEvents = <Map<String, dynamic>>[].obs;
  final Rx<Map<String, dynamic>?> selectedEvent =
      Rx<Map<String, dynamic>?>(null);
  StreamSubscription? _eventsSub;

  @override
  void onInit() {
    super.onInit();
    fetchEvents();
    _startRealtimeListener();
  }

  @override
  void onClose() {
    _eventsSub?.cancel();
    super.onClose();
  }

  Future<void> fetchEvents() async {
    isLoading.value = true;
    try {
      if (_isMock) {
        _loadMockEvents();
        return;
      }
      await _fetchFromParse();
    } catch (e) {
      Get.log('EventsController error: $e');
      _loadMockEvents();
    } finally {
      isLoading.value = false;
    }
  }

  void _loadMockEvents() {
    final now = DateTime.now();
    activeEvents.value = [
      {
        'id': 'evt_001',
        'title': 'Weekly Star Contest',
        'description': 'Top gifters win exclusive rewards and badges!',
        'type': 'gifting',
        'startDate': now.subtract(const Duration(days: 1)),
        'endDate': now.add(const Duration(days: 6)),
        'prize': '50,000 SC + Exclusive Badge',
        'participants': 1240,
        'imageUrl': 'https://picsum.photos/seed/evt1/600/300',
        'isJoined': false,
        'status': 'active',
        'hostId': 'system',
        'hostName': 'SashLive',
      },
      {
        'id': 'evt_002',
        'title': 'PK Battle Championship',
        'description': 'Host vs Host — who gets the most gifts in 5 minutes?',
        'type': 'pk_battle',
        'startDate': now,
        'endDate': now.add(const Duration(days: 3)),
        'prize': '100,000 SC + Champion Frame',
        'participants': 856,
        'imageUrl': 'https://picsum.photos/seed/evt2/600/300',
        'isJoined': true,
        'status': 'active',
        'hostId': 'system',
        'hostName': 'SashLive',
      },
      {
        'id': 'evt_003',
        'title': 'New Host Boost',
        'description': 'New hosts get 2x diamonds for their first 7 days!',
        'type': 'boost',
        'startDate': now.subtract(const Duration(days: 3)),
        'endDate': now.add(const Duration(days: 4)),
        'prize': '2x Diamond Earnings',
        'participants': 3200,
        'imageUrl': 'https://picsum.photos/seed/evt3/600/300',
        'isJoined': false,
        'status': 'active',
        'hostId': 'system',
        'hostName': 'SashLive',
      },
    ];
    upcomingEvents.value = [
      {
        'id': 'evt_004',
        'title': 'Season Grand Finale',
        'description': 'The biggest event of the season — massive prizes!',
        'type': 'season',
        'startDate': now.add(const Duration(days: 7)),
        'endDate': now.add(const Duration(days: 14)),
        'prize': '1,000,000 SC + Legendary Title',
        'participants': 0,
        'imageUrl': 'https://picsum.photos/seed/evt4/600/300',
        'isJoined': false,
        'status': 'upcoming',
        'hostId': 'system',
        'hostName': 'SashLive',
      },
    ];
    pastEvents.value = [
      {
        'id': 'evt_005',
        'title': 'Valentine\'s Day Special',
        'description': 'Send love gifts and win romantic rewards!',
        'type': 'holiday',
        'startDate': now.subtract(const Duration(days: 30)),
        'endDate': now.subtract(const Duration(days: 23)),
        'prize': 'Completed',
        'participants': 8900,
        'imageUrl': 'https://picsum.photos/seed/evt5/600/300',
        'isJoined': false,
        'status': 'ended',
        'hostId': 'system',
        'hostName': 'SashLive',
      },
    ];
  }

  Future<void> _fetchFromParse() async {
    // Active events
    final activeDocs = await _parseRepo.getCollection(
      'events',
      filters: {'status': 'active'},
      orderBy: 'endDate',
      descending: false,
      limit: 20,
    );
    activeEvents.value =
        activeDocs.map((d) => {...d, 'id': d['objectId']}).toList();

    // Upcoming events
    final upcomingDocs = await _parseRepo.getCollection(
      'events',
      filters: {'startDate': {r'$gt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()}}},
      orderBy: 'startDate',
      limit: 10,
    );
    upcomingEvents.value =
        upcomingDocs.map((d) => {...d, 'id': d['objectId']}).toList();

    // Past events
    final pastDocs = await _parseRepo.getCollection(
      'events',
      filters: {'status': 'ended'},
      orderBy: 'endDate',
      descending: true,
      limit: 10,
    );
    pastEvents.value =
        pastDocs.map((d) => {...d, 'id': d['objectId']}).toList();
  }

  void _startRealtimeListener() {
    if (_isMock) return;
    _eventsSub?.cancel();
    _eventsSub = _parseRepo.collectionStream(
      'events',
      filters: {'status': 'active'},
    ).listen(
      (docs) {
        activeEvents.value =
            docs.map((d) => {...d, 'id': d['objectId']}).toList();
      },
      onError: (e) => Get.log('EventsController stream error: $e'),
    );
  }

  Future<void> joinEvent(String eventId) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    final uid = user.uid;

    final idx = activeEvents.indexWhere((e) => e['id'] == eventId);
    if (idx == -1) return;

    if (_isMock) {
      final updated = Map<String, dynamic>.from(activeEvents[idx]);
      updated['isJoined'] = true;
      updated['participants'] = (updated['participants'] as int? ?? 0) + 1;
      activeEvents[idx] = updated;
      Get.snackbar(
        '✅ Joined!',
        'You joined ${updated['title']}',
        backgroundColor: AppColors.success,
        colorText: AppColors.white,
      );
      return;
    }

    try {
      final doc = await _parseRepo.getById('events', eventId);
      if (doc != null) {
        final participantIds = List<String>.from(doc['participantIds'] ?? []);
        if (!participantIds.contains(uid)) {
          participantIds.add(uid);
          await _parseRepo.update('events', eventId, {
            'participants': (doc['participants'] as int? ?? 0) + 1,
            'participantIds': participantIds,
          });
          final updated = Map<String, dynamic>.from(activeEvents[idx]);
          updated['isJoined'] = true;
          updated['participants'] = (updated['participants'] as int? ?? 0) + 1;
          activeEvents[idx] = updated;
          Get.snackbar(
            '✅ Joined!',
            'You joined ${updated['title']}',
            backgroundColor: AppColors.success,
            colorText: AppColors.white,
          );
        }
      }
    } catch (e) {
      Get.log('joinEvent error: $e');
    }
  }

  Future<void> createEvent({
    required String title,
    required String description,
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required String prize,
  }) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    final uid = user.uid;

    if (_isMock) {
      final event = {
        'id': 'evt_new_${DateTime.now().millisecondsSinceEpoch}',
        'title': title,
        'description': description,
        'type': type,
        'startDate': startDate,
        'endDate': endDate,
        'prize': prize,
        'participants': 0,
        'isJoined': false,
        'status': 'upcoming',
        'hostId': uid,
        'hostName': 'You',
      };
      upcomingEvents.insert(0, event);
      Get.back();
      Get.snackbar(
        '🎉 Event Created!',
        title,
        backgroundColor: AppColors.success,
        colorText: AppColors.white,
      );
      return;
    }

    try {
      await _parseRepo.create('events', {
        'title': title,
        'description': description,
        'type': type,
        'startDate': {'__type': 'Date', 'iso': startDate.toIso8601String()},
        'endDate': {'__type': 'Date', 'iso': endDate.toIso8601String()},
        'prize': prize,
        'participants': 0,
        'participantIds': [],
        'status': 'upcoming',
        'hostId': uid,
      });
      Get.back();
      Get.snackbar(
        '🎉 Event Created!',
        title,
        backgroundColor: AppColors.success,
        colorText: AppColors.white,
      );
      await fetchEvents();
    } catch (e) {
      Get.log('createEvent error: $e');
    }
  }

  Future<void> refreshEvents() async => fetchEvents();
}
