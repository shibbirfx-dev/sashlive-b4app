import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/services/deep_link_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:share_plus/share_plus.dart';

import '../../auth/controllers/auth_controller.dart';

class InviteScreen extends StatelessWidget {
  const InviteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Get.find<AuthController>().currentUser.value;
    final inviteCode = user?.inviteCode ?? '';
    final inviteLink = DeepLinkService.generateInviteLink(inviteCode);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Invite & Earn')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Hero card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),),
              child: const Column(
                children: [
                  Icon(Icons.people_rounded,
                      color: AppColors.white, size: 56,),
                  SizedBox(height: 16),
                  Text('Invite Friends & Earn!',
                      style: TextStyle(
                          color: AppColors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,),),
                  SizedBox(height: 8),
                  Text(
                      'Earn coins for every friend who joins using your link!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 14),),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // QR Code
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),),
              child: QrImageView(
                  data: inviteLink, version: QrVersions.auto, size: 160,),
            ),
            const SizedBox(height: 24),

            // Invite code
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Your Invite Code',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 12,),),
                        Text(inviteCode,
                            style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 4,),),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded,
                        color: AppColors.primary,),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: inviteCode));
                      Get.snackbar('Copied!', 'Invite code copied',
                          backgroundColor: AppColors.success,);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Share buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Share.share(
                      'Join me on SashLive! Use my invite code: $inviteCode\n$inviteLink',
                    ),
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('Share Link'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Earnings link
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.earnings),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),),
                child: const Row(
                  children: [
                    Icon(Icons.bar_chart_rounded, color: AppColors.coinGold),
                    SizedBox(width: 12),
                    Expanded(
                        child: Text('View Invite Earnings',
                            style: TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,),),),
                    Icon(Icons.arrow_forward_ios_rounded,
                        color: AppColors.grey, size: 16,),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

