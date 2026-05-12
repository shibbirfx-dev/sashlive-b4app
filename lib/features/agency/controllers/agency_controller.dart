import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart' as app_mock;
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/agency_model.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class AgencyController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;
  bool get _isMock => MockService.enabled;

  final Rx<AgencyModel?> agency = Rx<AgencyModel?>(null);
  final RxList<UserModel> hosts = <UserModel>[].obs;
  final RxList<AgencyHostRequestModel> pendingRequests = <AgencyHostRequestModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString selectedPeriod = 'today'.obs;

  StreamSubscription? _requestsSub;

  @override
  void onInit() {
    super.onInit();
    ever(Get.find<AuthController>().currentUser, (user) {
      if (user != null) loadAgency();
    });
    if (Get.find<AuthController>().currentUser.value != null) {
      loadAgency();
    }
  }

  @override
  void onClose() {
    _requestsSub?.cancel();
    super.onClose();
  }

  Future<void> loadAgency() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    
    isLoading.value = true;
    try {
      if (_isMock) {
        _loadMockAgency(user);
        return;
      }
      await _loadFromParse(user);
    } catch (e) {
      debugPrint('[AgencyController] loadAgency error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _loadMockAgency(UserModel user) {
    if (!user.isAgent) {
      agency.value = null;
      return;
    }

    agency.value = AgencyModel(
      id: user.agencyId ?? 'agency_mock',
      name: "${user.displayName}'s Agency",
      ownerId: user.uid,
      ownerName: user.displayName,
      ownerAvatar: user.avatar,
      totalHosts: app_mock.MockData.users.where((u) => u.isHost).length,
      totalEarnings: 284500.0,
      todayEarnings: 1240.0,
      isVerified: true,
      rank: 12,
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
    );

    hosts.assignAll(app_mock.MockData.users.where((u) => u.isHost).toList());
    
    pendingRequests.assignAll([
      AgencyHostRequestModel(
        id: 'req_1',
        agencyId: agency.value!.id,
        hostId: 'user_99',
        hostName: 'Future Star',
        hostAvatar: 'https://i.pravatar.cc/150?img=15',
        level: 8,
        followers: 1200,
        status: 'pending',
        requestedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ]);
  }

  Future<void> _loadFromParse(UserModel user) async {
    if (!user.isAgent || user.agencyId == null) return;

    try {
      final agencyDoc = await _parseRepo.getById('agencies', user.agencyId!);

      if (agencyDoc != null) {
        agency.value = AgencyModel.fromMap(agencyDoc, id: agencyDoc['objectId']);

        // Load hosts
        final hostsDocs = await _parseRepo.getCollection(
          'users',
          filters: {'agencyId': agencyDoc['objectId']},
        );

        hosts.assignAll(hostsDocs
            .map((d) => UserModel.fromMap(d..['uid'] = d['objectId']))
            .toList());

        // Load pending requests
        final requestsDocs = await _parseRepo.getCollection(
          'agency_host_requests',
          filters: {'agencyId': agencyDoc['objectId'], 'status': 'pending'},
        );

        pendingRequests.assignAll(requestsDocs
            .map((d) => AgencyHostRequestModel.fromMap(d, id: d['objectId']))
            .toList());
            
        _startRequestsListener(agencyDoc['objectId']);
      }
    } catch (e) {
      debugPrint('[AgencyController] _loadFromParse error: $e');
    }
  }
  
  void _startRequestsListener(String agencyId) {
    _requestsSub?.cancel();
    _requestsSub = _parseRepo.collectionStream(
      'agency_host_requests',
      filters: {'agencyId': agencyId, 'status': 'pending'},
    ).listen((docs) {
      pendingRequests.assignAll(docs
          .map((d) => AgencyHostRequestModel.fromMap(d, id: d['objectId']))
          .toList());
    });
  }

  Future<void> acceptHostRequest(String requestId, String hostId) async {
    if (_isMock) {
      pendingRequests.removeWhere((r) => r.id == requestId);
      Get.snackbar('Success', 'Host request accepted', backgroundColor: AppColors.success, colorText: Colors.white);
      return;
    }

    try {
      final agencyId = agency.value?.id;
      if (agencyId == null) return;

      // Sequential update (Atomic transaction would be better in Cloud Code)
      await _parseRepo.update('agency_host_requests', requestId, {
        'status': 'accepted',
        'processedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      });
      
      await _parseRepo.update('users', hostId, {
        'agencyId': agencyId,
        'isHost': true,
      });

      pendingRequests.removeWhere((r) => r.id == requestId);
      loadAgency();
      Get.snackbar('Success', 'Host request accepted', backgroundColor: AppColors.success, colorText: Colors.white);
    } catch (e) {
      debugPrint('[AgencyController] acceptHostRequest error: $e');
    }
  }

  Future<void> rejectHostRequest(String requestId) async {
    if (_isMock) {
      pendingRequests.removeWhere((r) => r.id == requestId);
      Get.snackbar('Rejected', 'Host request rejected', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      final agencyId = agency.value?.id;
      if (agencyId == null) return;

      await _parseRepo.update('agency_host_requests', requestId, {
        'status': 'rejected',
        'processedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      });

      pendingRequests.removeWhere((r) => r.id == requestId);
      Get.snackbar('Rejected', 'Host request rejected', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      debugPrint('[AgencyController] rejectHostRequest error: $e');
    }
  }

  Future<void> removeHost(String hostId) async {
    if (_isMock) {
      hosts.removeWhere((h) => h.uid == hostId);
      Get.snackbar('Removed', 'Host removed from agency', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      await _parseRepo.update('users', hostId, {
        'agencyId': null,
        'isHost': false,
      });
      loadAgency();
    } catch (e) {
      debugPrint('[AgencyController] removeHost error: $e');
    }
  }

  Future<void> becomeAgent(String agencyName) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    if (_isMock) {
      Get.find<AuthController>().currentUser.value = user.copyWith(
        isAgent: true,
        agencyId: 'agency_${user.uid}',
      );
      loadAgency();
      Get.snackbar('Success', 'You are now an agent!', backgroundColor: AppColors.success, colorText: Colors.white);
      return;
    }

    try {
      final agencyId = 'agency_${user.uid}';
      
      await _parseRepo.create('agencies', {
        'objectId': agencyId, // Parse might not allow manual objectId easily if it's not a new record, but we can try or use default
        'name': agencyName,
        'ownerId': user.uid,
        'ownerName': user.displayName,
        'ownerAvatar': user.avatar,
        'totalHosts': 0,
        'totalEarnings': 0.0,
        'commissionRate': 0.05,
        'isVerified': false,
      });

      await _parseRepo.update('users', user.uid, {
        'isAgent': true,
        'agencyId': agencyId,
      });

      Get.snackbar('Success', 'You are now an agent!', backgroundColor: AppColors.success, colorText: Colors.white);
      loadAgency();
    } catch (e) {
      debugPrint('[AgencyController] becomeAgent error: $e');
    }
  }
}
