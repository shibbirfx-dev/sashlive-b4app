import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';

// --- Report Screen ------------------------------------------------------------
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _parseRepo = ParseRepository.to;
  String? _selectedReason;
  final _detailCtrl = TextEditingController();
  bool _isSubmitting = false;
  bool _blockUser = true;
  final List<String> _evidencePaths = [];
  final _picker = ImagePicker();
  // Safe: MockService is only registered when MockService.enabled is true.
  MockService? get _mockService =>
      MockService.enabled && Get.isRegistered<MockService>()
          ? Get.find<MockService>()
          : null;
  final _authController = Get.find<AuthController>();

  final String _targetId =
      ((Get.arguments as Map<String, dynamic>?)?['targetId'] as String?) ?? '';
  final String _targetType =
      ((Get.arguments as Map<String, dynamic>?)?['targetType'] as String?) ??
          'user';
  final String _targetName =
      ((Get.arguments as Map<String, dynamic>?)?['userName'] as String?) ??
          'This User';

  static const _reasons = [
    _Reason(
      'spam',
      '🚩 Spam or Scam',
      'Sending spam messages or scam links',
    ),
    _Reason(
      'inappropriate',
      '🔞 Inappropriate Content',
      'Sexual, violent, or disturbing content',
    ),
    _Reason(
      'harassment',
      '😤 Harassment or Bullying',
      'Targeting or bullying other users',
    ),
    _Reason(
      'hate',
      '🚫 Hate Speech',
      'Discriminatory or hateful content',
    ),
    _Reason(
      'fake',
      '👤 Fake Account',
      'Impersonating another person or brand',
    ),
    _Reason(
      'underage',
      '🔞 Underage User',
      'User appears to be under 18',
    ),
    _Reason(
      'copyright',
      '©️ Copyright Violation',
      'Using copyrighted content without permission',
    ),
    _Reason(
      'other',
      '❓ Other',
      'Something else not listed above',
    ),
  ];

  @override
  void dispose() {
    _detailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: AppColors.white,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Report $_targetName',
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              children: [
                // Info banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.info.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.shield_rounded,
                        color: AppColors.info,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Your report is anonymous. We review all reports within 24 hours.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Why are you reporting this?',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                // Reason list
                ..._reasons.map((r) {
                  final isSelected = _selectedReason == r.id;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _selectedReason = r.id);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.error.withValues(alpha: 0.08)
                            : AppColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.error.withValues(alpha: 0.4)
                              : AppColors.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(r.emoji, style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.label.substring(2).trim(),
                                  style: TextStyle(
                                    color: isSelected
                                        ? AppColors.error
                                        : AppColors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  r.desc,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.error
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.error
                                    : AppColors.border,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 12,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                if (_selectedReason != null) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Additional Details (Optional)',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _detailCtrl,
                    maxLines: 4,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Provide more details about the issue...',
                      hintStyle: const TextStyle(color: AppColors.hintText),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Evidence upload section
                  const Text(
                    'Evidence (Optional)',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.image_rounded,
                              color: AppColors.grey,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Upload screenshots or images as evidence',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_evidencePaths.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _evidencePaths.map((path) {
                              final index = _evidencePaths.indexOf(path);
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      File(path),
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _evidencePaths.removeAt(index);
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close_rounded,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: _pickEvidence,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_rounded,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Add Evidence',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Block user toggle
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.block_rounded,
                          color: AppColors.grey,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Also block this user',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                'They won\'t be able to contact you',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _blockUser,
                          onChanged: (v) => setState(() => _blockUser = v),
                          activeThumbColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Submit button
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            decoration: const BoxDecoration(
              color: AppColors.navBar,
              border: Border(
                top: BorderSide(color: AppColors.border, width: 0.5),
              ),
            ),
            child: GestureDetector(
              onTap: _selectedReason == null || _isSubmitting ? null : _submit,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: _selectedReason != null && !_isSubmitting
                      ? const LinearGradient(
                          colors: [AppColors.error, Color(0xFFFF6B6B)],
                        )
                      : null,
                  color: _selectedReason == null || _isSubmitting
                      ? AppColors.border
                      : null,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Submit Report',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_selectedReason == null) return;

    setState(() => _isSubmitting = true);

    try {
      final currentUser = _authController.currentUser.value;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // In mock mode, use MockService
      if (MockService.enabled) {
        final success = await _mockService!.submitReport(
          targetId: _targetId,
          targetType: _targetType,
          targetName: _targetName,
          reason: _selectedReason!,
          description:
              _detailCtrl.text.trim().isEmpty ? null : _detailCtrl.text.trim(),
          evidenceUrls: _evidencePaths,
          blockUser: _blockUser,
        );

        if (!success) {
          throw Exception('Failed to submit report');
        }
      } else {
        // Parse mode: submit to reports collection
        final reportData = {
          'reporterId': currentUser.uid,
          'reporterName': currentUser.displayName,
          'targetId': _targetId,
          'targetType': _targetType,
          'targetName': _targetName,
          'reason': _selectedReason!,
          'description':
              _detailCtrl.text.trim().isEmpty ? null : _detailCtrl.text.trim(),
          'evidenceUrls': _evidencePaths,
          'blockUser': _blockUser,
          'status': 'pending',
          'createdAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        };

        await _parseRepo.create('reports', reportData);

        // If user chose to block, add to blocked_users collection
        if (_blockUser) {
          await _parseRepo.create('blocked_users', {
            'userId': currentUser.uid,
            'blockedId': _targetId,
            'blockedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
            'userName': _targetName,
          });
        }
      }

      setState(() => _isSubmitting = false);
      Get.back();
      Get.snackbar(
        '🏁 Report Submitted',
        'Thank you. We\'ll review this report within 24 hours.',
        backgroundColor: AppColors.success.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      setState(() => _isSubmitting = false);
      Get.snackbar(
        '⚠️ Error',
        'Failed to submit report. Please try again.',
        backgroundColor: AppColors.error.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> _pickEvidence() async {
    try {
      final picked = await _picker.pickMultiImage(imageQuality: 80);
      if (picked.isNotEmpty) {
        setState(() {
          // Limit to 5 images
          final remaining = 5 - _evidencePaths.length;
          final toAdd = picked.take(remaining).map((e) => e.path).toList();
          _evidencePaths.addAll(toAdd);
        });

        if (picked.length > 5 - (_evidencePaths.length - picked.length)) {
          Get.snackbar(
            'Limit Reached',
            'You can upload up to 5 evidence images.',
            backgroundColor: AppColors.warning.withValues(alpha: 0.9),
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick images. Please try again.',
        backgroundColor: AppColors.error.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }
  }
}

class _Reason {
  final String id;
  final String label;
  final String desc;
  String get emoji => label.split(' ').first;
  const _Reason(this.id, this.label, this.desc);
}
