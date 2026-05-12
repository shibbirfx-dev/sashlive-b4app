import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/services/parse_repository.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/family_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';

class FamilyController extends GetxController {
  final _db = ParseRepository.to;
  final _authController = Get.find<AuthController>();

  final Rx<FamilyModel?> currentFamily = Rx<FamilyModel?>(null);
  final RxList<FamilyModel> topFamilies = <FamilyModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isCreating = false.obs;

  bool get _isMock => MockService.enabled;
  String? get _uid => _authController.currentUser.value?.uid;

  @override
  void onInit() {
    super.onInit();
    loadUserFamily();
    loadTopFamilies();
  }

  // ── Load ────────────────────────────────────────────────────────────────────

  Future<void> loadUserFamily() async {
    if (_isMock) {
      currentFamily.value = MockData.families.first;
      return;
    }
    try {
      final uid = _uid;
      if (uid == null) return;
      // Find family where user is a member
      final results = await _db.getCollection(
        'Family',
        where: [['memberIds', 'arrayContains', uid]],
        limit: 1,
      );
      if (results.isNotEmpty) {
        final data = results.first;
        currentFamily.value = FamilyModel.fromMap(
          {...data, 'id': data['objectId']},
        );
      }
    } catch (e) {
      debugPrint('[FamilyController] loadUserFamily error: $e');
    }
  }

  Future<void> loadTopFamilies() async {
    if (_isMock) {
      topFamilies.value = MockData.families;
      return;
    }
    try {
      final results = await _db.getCollection(
        'Family',
        where: [['isPublic', '==', true]],
        orderBy: 'weeklyCoins',
        descending: true,
        limit: 20,
      );
      topFamilies.value = results
          .map((d) => FamilyModel.fromMap({...d, 'id': d['objectId']}))
          .toList();
    } catch (e) {
      debugPrint('[FamilyController] loadTopFamilies error: $e');
    }
  }

  // ── Create ──────────────────────────────────────────────────────────────────

  Future<void> createFamily({
    required String name,
    required String description,
    String? logoUrl,
  }) async {
    if (name.trim().isEmpty) {
      Get.snackbar('Error', 'Family name cannot be empty',
          backgroundColor: AppColors.error, colorText: Colors.white);
      return;
    }
    isCreating.value = true;
    try {
      final uid = _uid;
      if (uid == null) return;

      final family = FamilyModel(
        id: _isMock ? 'family_${DateTime.now().millisecondsSinceEpoch}' : '',
        name: name.trim(),
        description: description.trim(),
        logoUrl: logoUrl,
        ownerId: uid,
        memberIds: [uid],
        createdAt: DateTime.now(),
      );

      if (_isMock) {
        currentFamily.value = family;
        topFamilies.insert(0, family);
      } else {
        final newId = await _db.addDoc('Family', family.toMap());
        if (newId != null) {
          // Update user's familyId
          await _db.updateDoc('User', uid, {'familyId': newId});
          currentFamily.value = family.copyWith(id: newId);
          topFamilies.insert(0, currentFamily.value!);
        }
      }

      Get.back();
      Get.snackbar(
        '🎉 Family Created!',
        '"${name.trim()}" is ready to recruit members',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('[FamilyController] createFamily error: $e');
      Get.snackbar('Error', 'Failed to create family: $e',
          backgroundColor: AppColors.error, colorText: Colors.white);
    } finally {
      isCreating.value = false;
    }
  }

  // ── Join ────────────────────────────────────────────────────────────────────

  Future<void> joinFamily(String familyId) async {
    final uid = _uid;
    if (uid == null) return;

    if (_isMock) {
      final family =
          MockData.families.firstWhereOrNull((f) => f.id == familyId);
      if (family != null) currentFamily.value = family;
      Get.back();
      Get.snackbar('✅ Joined!', 'Welcome to the family!',
          backgroundColor: AppColors.success, colorText: Colors.white);
      return;
    }

    try {
      final data = await _db.getDoc('Family', familyId);
      if (data == null) throw 'Family not found';

      final members = List<String>.from(data['memberIds'] as List? ?? []);
      final maxMembers = (data['maxMembers'] as int?) ?? 50;

      if (members.contains(uid)) throw 'Already a member';
      if (members.length >= maxMembers) throw 'Family is full';

      members.add(uid);
      await _db.updateDoc('Family', familyId, {'memberIds': members});
      await _db.updateDoc('User', uid, {'familyId': familyId});

      await loadUserFamily();
      Get.back();
      Get.snackbar('✅ Joined!', 'Welcome to the family!',
          backgroundColor: AppColors.success, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to join family: $e',
          backgroundColor: AppColors.error, colorText: Colors.white);
    }
  }

  // ── Leave ───────────────────────────────────────────────────────────────────

  Future<void> leaveFamily() async {
    final uid = _uid;
    final family = currentFamily.value;
    if (uid == null || family == null) return;

    // Owner must transfer ownership before leaving
    if (family.isOwner(uid) && family.memberIds.length > 1) {
      Get.snackbar(
        'Cannot Leave',
        'Transfer ownership to another member before leaving',
        backgroundColor: AppColors.warning,
        colorText: Colors.white,
      );
      return;
    }

    if (_isMock) {
      currentFamily.value = null;
      Get.snackbar('Left Family', 'You have left the family',
          backgroundColor: AppColors.info, colorText: Colors.white);
      return;
    }

    try {
      final data = await _db.getDoc('Family', family.id);
      if (data == null) return;

      final members = List<String>.from(
        (data['memberIds'] as List? ?? []),
      );
      members.remove(uid);

      if (members.isEmpty) {
        // Delete family if no members left
        await _db.deleteDoc('Family', family.id);
      } else {
        await _db.updateDoc('Family', family.id, {'memberIds': members});
      }
      await _db.updateDoc('User', uid, {'familyId': null});

      currentFamily.value = null;
      Get.snackbar('Left Family', 'You have left the family',
          backgroundColor: AppColors.info, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to leave family: $e',
          backgroundColor: AppColors.error, colorText: Colors.white);
    }
  }

  // ── Transfer Ownership ──────────────────────────────────────────────────────

  Future<void> transferOwnership(String newOwnerId) async {
    final family = currentFamily.value;
    if (family == null) return;

    if (_isMock) {
      currentFamily.value = family.copyWith(ownerId: newOwnerId);
      Get.snackbar('Ownership Transferred', 'New owner assigned',
          backgroundColor: AppColors.success, colorText: Colors.white);
      return;
    }

    try {
      await _db.updateDoc('Family', family.id, {
        'ownerId': newOwnerId,
      });
      currentFamily.value = family.copyWith(ownerId: newOwnerId);
      Get.snackbar('Ownership Transferred', 'New owner assigned',
          backgroundColor: AppColors.success, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to transfer ownership: $e',
          backgroundColor: AppColors.error, colorText: Colors.white);
    }
  }

  // ── Kick Member ─────────────────────────────────────────────────────────────

  Future<void> kickMember(String memberId) async {
    final family = currentFamily.value;
    final uid = _uid;
    if (family == null || uid == null) return;
    if (!family.isOwner(uid)) {
      Get.snackbar('Permission Denied', 'Only the owner can kick members',
          backgroundColor: AppColors.error, colorText: Colors.white);
      return;
    }

    if (_isMock) {
      final newMembers = List<String>.from(family.memberIds)..remove(memberId);
      currentFamily.value = family.copyWith(memberIds: newMembers);
      Get.snackbar('Member Removed', 'Member has been kicked',
          backgroundColor: AppColors.warning, colorText: Colors.white);
      return;
    }

    try {
      final data = await _db.getDoc('Family', family.id);
      if (data == null) return;
      
      final members = List<String>.from(
        (data['memberIds'] as List? ?? []),
      );
      members.remove(memberId);
      await _db.updateDoc('Family', family.id, {'memberIds': members});
      await _db.updateDoc('User', memberId, {'familyId': null});

      final newMembers = List<String>.from(family.memberIds)..remove(memberId);
      currentFamily.value = family.copyWith(memberIds: newMembers);
      Get.snackbar('Member Removed', 'Member has been kicked',
          backgroundColor: AppColors.warning, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to kick member: $e',
          backgroundColor: AppColors.error, colorText: Colors.white);
    }
  }

  // ── Weekly Contribution ─────────────────────────────────────────────────────

  Future<void> addWeeklyContribution(int coins) async {
    final family = currentFamily.value;
    if (family == null) return;

    if (_isMock) {
      currentFamily.value =
          family.copyWith(weeklyCoins: family.weeklyCoins + coins);
      return;
    }

    try {
      final data = await _db.getDoc('Family', family.id);
      final currentCoins = (data?['weeklyCoins'] as num?)?.toInt() ?? 0;
      await _db.updateDoc('Family', family.id, {
        'weeklyCoins': currentCoins + coins,
      });
      currentFamily.value =
          family.copyWith(weeklyCoins: family.weeklyCoins + coins);
    } catch (e) {
      debugPrint('[FamilyController] addWeeklyContribution error: $e');
    }
  }
}
