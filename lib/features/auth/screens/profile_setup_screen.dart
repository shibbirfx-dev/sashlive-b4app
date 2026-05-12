import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/custom_text_field.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _usernameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  File? _avatarFile;
  DateTime? _selectedBirthDate;
  String _selectedGender = 'male';
  bool _isUploading = false;
  int _currentStep = 0;

  final List<String> _genders = ['male', 'female', 'other'];

  Future<void> _pickAvatar() async {
    HapticFeedback.lightImpact();
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _avatarFile = File(picked.path));
  }

  Future<void> _selectBirthDate() async {
    HapticFeedback.lightImpact();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedBirthDate = picked);
  }

  Future<String?> _uploadAvatar(String uid) async {
    if (_avatarFile == null) return null;
    return 'https://i.pravatar.cc/150?img=1';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.mediumImpact();
    setState(() => _isUploading = true);
    try {
      final auth = Get.find<AuthController>();
      final uid = auth.currentUser.value?.uid ?? auth.parseUser.value?.objectId ?? 'mock_user_001';
      final email = auth.currentUser.value?.email ?? auth.parseUser.value?.emailAddress ?? '';
      final phone = auth.currentUser.value?.phone ?? '';
      
      final avatarUrl = await _uploadAvatar(uid);
      final userModel = UserModel(
        uid: uid,
        username: _usernameController.text.trim().toLowerCase(),
        displayName: _displayNameController.text.trim(),
        email: email,
        phone: phone,
        avatar: avatarUrl ?? '',
        bio: _bioController.text.trim(),
        gender: _selectedGender,
        birthDate: _selectedBirthDate,
        createdAt: DateTime.now(),
        inviteCode: _generateInviteCode(uid),
      );
      await auth.createUserProfile(userModel);
    } finally {
      setState(() => _isUploading = false);
    }
  }

  String _generateInviteCode(String uid) {
    return uid.substring(0, 8).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _currentStep > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white70),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  setState(() => _currentStep--);
                },
              )
            : null,
        actions: [
          if (_currentStep < 2)
            TextButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                setState(() => _currentStep = 2);
              },
              child: const Text('Skip', style: TextStyle(color: AppColors.grey)),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (_currentStep + 1) / 3,
                    minHeight: 6,
                    backgroundColor: AppColors.surface,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentStep == 0
                            ? 'Set Up Profile'
                            : _currentStep == 1
                                ? 'Personal Info'
                                : 'Almost Done',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          fontSize: 28,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentStep == 0
                            ? 'Your identity in SashLive community'
                            : _currentStep == 1
                                ? 'Help us personalize your experience'
                                : 'Welcome to the future of live streaming',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 40),
                      if (_currentStep == 0) ...[
                        Center(
                          child: GestureDetector(
                            onTap: _pickAvatar,
                            child: Stack(
                              children: [
                                Container(
                                  width: 110,
                                  height: 110,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.primary, width: 2),
                                    image: _avatarFile != null
                                        ? DecorationImage(
                                            image: FileImage(_avatarFile!),
                                            fit: BoxFit.cover)
                                        : null,
                                  ),
                                  child: _avatarFile == null
                                      ? Container(
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppColors.surface,
                                          ),
                                          child: const Icon(Icons.person_rounded,
                                              color: AppColors.grey, size: 60),
                                        )
                                      : null,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.primaryGradient,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.background, width: 2),
                                    ),
                                    child: const Icon(Icons.camera_alt_rounded,
                                        color: AppColors.white, size: 18),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        CustomTextField(
                          controller: _usernameController,
                          hint: 'Username',
                          prefixIcon: Icons.alternate_email_rounded,
                          validator: (v) {
                            if (v!.isEmpty) return 'Enter a username';
                            if (v.length < 3) return 'Username too short';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _displayNameController,
                          hint: 'Display Name',
                          prefixIcon: Icons.badge_outlined,
                          validator: (v) => v!.isEmpty ? 'Enter your name' : null,
                        ),
                      ],
                      if (_currentStep == 1) ...[
                        const Text('Gender', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Row(
                          children: _genders.map((g) {
                            final sel = _selectedGender == g;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _selectedGender = g);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                    gradient: sel ? AppColors.primaryGradient : null,
                                    color: sel ? null : AppColors.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: sel ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 10)] : null,
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        g == 'male' ? Icons.male_rounded : g == 'female' ? Icons.female_rounded : Icons.transgender_rounded,
                                        color: sel ? Colors.white : AppColors.grey,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(g.capitalize!, style: TextStyle(color: sel ? Colors.white : AppColors.grey, fontSize: 12, fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                        const Text('Birthdate', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: _selectBirthDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 20),
                                const SizedBox(width: 12),
                                Text(
                                  _selectedBirthDate == null
                                      ? 'Select Birthdate'
                                      : '${_selectedBirthDate!.day}/${_selectedBirthDate!.month}/${_selectedBirthDate!.year}',
                                  style: TextStyle(
                                    color: _selectedBirthDate == null ? AppColors.hintText : Colors.white,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        CustomTextField(
                          controller: _bioController,
                          hint: 'Bio (optional)',
                          prefixIcon: Icons.info_outline_rounded,
                          maxLines: 3,
                        ),
                      ],
                      if (_currentStep == 2) ...[
                        Center(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 80),
                              ),
                              const SizedBox(height: 24),
                              const Text('Verification Complete!',
                                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                              const SizedBox(height: 12),
                              const Text(
                                  'Your profile is ready. Step into the spotlight and start your SashLive journey!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 40),
                      GradientButton(
                        text: _currentStep == 2 ? 'Start SashLive' : 'Continue',
                        isLoading: _isUploading,
                        onPressed: () {
                          if (_currentStep < 2) {
                            if (_formKey.currentState!.validate()) {
                              HapticFeedback.selectionClick();
                              setState(() => _currentStep++);
                            }
                          } else {
                            _submit();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

