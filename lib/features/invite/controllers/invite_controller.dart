import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/mock/mock_data.dart';
import '../../../core/mock/mock_service.dart';
import '../../../core/services/deep_link_service.dart';
import '../../../core/services/social_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';

class InviteController extends GetxController {
  final RxString referralCode = 'SASH123'.obs;
  final RxString inviteLink = ''.obs;
  final RxInt totalInvites = 0.obs;
  final RxDouble earnedCommission = 0.0.obs;
  final RxInt totalCoinsEarned = 0.obs;
  final RxList<Map<String, dynamic>> referralHistory =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;

  // Milestone thresholds and rewards
  static const List<Map<String, Object>> milestones = [
    {'count': 1, 'reward': 500, 'label': '500 Coins'},
    {'count': 5, 'reward': 3000, 'label': '3,000 Coins + Badge'},
    {'count': 10, 'reward': 8000, 'label': '8,000 Coins + Frame'},
    {'count': 25, 'reward': 25000, 'label': '25,000 Coins + Title'},
    {'count': 50, 'reward': 60000, 'label': '60,000 Coins + VIP'},
    {'count': 100, 'reward': 150000, 'label': '150,000 Coins + SVIP'},
  ];

  @override
  void onInit() {
    super.onInit();
    loadInviteData();
  }

  Future<void> loadInviteData() async {
    isLoading.value = true;
    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null) {
        referralCode.value = user.inviteCode ?? _generateCode(user.uid);
        inviteLink.value =
            DeepLinkService.generateInviteLink(referralCode.value);
        // UserModel doesn't expose totalInvites directly — derive from history
      }

      // Load referral history
      if (MockService.enabled) {
        referralHistory.value = MockData.users.take(4).map((u) {
          final idx = MockData.users.indexOf(u);
          return {
            'name': u.displayName,
            'avatar': u.avatar,
            'joinedAt': DateTime.now()
                .subtract(Duration(days: idx * 5 + 1))
                .toIso8601String(),
            'coinsEarned': 500,
            'status': idx % 3 == 0 ? 'inactive' : 'active',
          };
        }).toList();
        totalInvites.value = referralHistory.length;
        totalCoinsEarned.value = referralHistory.length * 500;
      } else {
        final social = Get.find<SocialService>();
        final uid = Get.find<AuthController>().currentUser.value?.uid ?? '';
        referralHistory.value = await social.fetchReferralHistory(uid);
        totalInvites.value = referralHistory.length;
        totalCoinsEarned.value = referralHistory.length * 500;
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Share invite link via native share sheet
  Future<void> shareInviteLink() async {
    final code = referralCode.value;
    final link = inviteLink.value.isNotEmpty
        ? inviteLink.value
        : DeepLinkService.generateInviteLink(code);
    try {
      await Share.share(
        '🎉 Join me on SashLive — the best live streaming app!\n\nUse my invite code: $code\n$link\n\nWe both get 500 coins when you sign up!',
      );
    } catch (e) {
      Get.snackbar(
        'Share Failed',
        'Could not open share sheet',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
    }
  }

  /// Copy invite code to clipboard
  void copyCode() {
    Clipboard.setData(ClipboardData(text: referralCode.value));
    Get.snackbar(
      '✅ Copied!',
      'Invite code copied to clipboard',
      backgroundColor: AppColors.success,
      colorText: AppColors.white,
      duration: const Duration(seconds: 2),
    );
  }

  /// Copy invite link to clipboard
  void copyLink() {
    final link = inviteLink.value.isNotEmpty
        ? inviteLink.value
        : DeepLinkService.generateInviteLink(referralCode.value);
    Clipboard.setData(ClipboardData(text: link));
    Get.snackbar(
      '✅ Copied!',
      'Invite link copied to clipboard',
      backgroundColor: AppColors.success,
      colorText: AppColors.white,
      duration: const Duration(seconds: 2),
    );
  }

  /// Get next milestone info
  Map<String, Object>? get nextMilestone {
    for (final m in milestones) {
      if (totalInvites.value < (m['count'] as int)) return m;
    }
    return null;
  }

  /// Progress toward next milestone (0.0 – 1.0)
  double get milestoneProgress {
    final next = nextMilestone;
    if (next == null) return 1.0;
    final count = next['count'] as int;
    // Find previous milestone count
    final idx = milestones.indexOf(next);
    final prevCount = idx > 0 ? (milestones[idx - 1]['count'] as int) : 0;
    final range = count - prevCount;
    final progress = totalInvites.value - prevCount;
    return (progress / range).clamp(0.0, 1.0);
  }

  String _generateCode(String uid) {
    final suffix =
        uid.length >= 6 ? uid.substring(0, 6).toUpperCase() : uid.toUpperCase();
    return 'SASH$suffix';
  }
}
