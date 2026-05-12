import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/custom_text_field.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _bioController;
  late TextEditingController _cityController;
  String _selectedGender = 'male';
  File? _newAvatar;
  bool _isSaving = false;

  final List<String> _interests = [
    'Gaming',
    'Music',
    'Dance',
    'Travel',
    'Food',
    'Art',
    'Sports',
    'Tech',
    'Fashion',
    'Fitness',
  ];
  final List<String> _selectedInterests = [];

  // Track initial values for change detection
  late String _initialName;
  late String _initialUsername;
  late String _initialBio;
  late String _initialCity;
  late String _initialGender;
  late List<String> _initialInterests;

  @override
  void initState() {
    super.initState();
    final user = Get.find<AuthController>().currentUser.value;
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _usernameController = TextEditingController(text: user?.username ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
    _cityController = TextEditingController(text: user?.city ?? '');
    _selectedGender = user?.gender.isNotEmpty == true ? user!.gender : 'male';
    _selectedInterests.addAll(user?.interests ?? []);

    // Store initial values
    _initialName = _nameController.text;
    _initialUsername = _usernameController.text;
    _initialBio = _bioController.text;
    _initialCity = _cityController.text;
    _initialGender = _selectedGender;
    _initialInterests = List.from(_selectedInterests);
  }

  bool get _hasChanges {
    return _nameController.text != _initialName ||
        _usernameController.text != _initialUsername ||
        _bioController.text != _initialBio ||
        _cityController.text != _initialCity ||
        _selectedGender != _initialGender ||
        _selectedInterests.length != _initialInterests.length ||
        !_selectedInterests.every((e) => _initialInterests.contains(e)) ||
        _newAvatar != null;
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    final result = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Discard Changes?',
          style: TextStyle(color: AppColors.white),
        ),
        content: const Text(
          'You have unsaved changes. Are you sure you want to leave?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (picked != null) {
        setState(() => _newAvatar = File(picked.path));
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image. Please try again.',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _save() async {
    // Validation
    if (_nameController.text.trim().isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Display name cannot be empty',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (_usernameController.text.trim().isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Username cannot be empty',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Username validation (alphanumeric and underscore only)
    final usernameRegex = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!usernameRegex.hasMatch(_usernameController.text.trim())) {
      Get.snackbar(
        'Validation Error',
        'Username can only contain letters, numbers, and underscores',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final currentUser = Get.find<AuthController>().currentUser.value;
      if (currentUser != null) {
        final updatedUser = currentUser.copyWith(
          displayName: _nameController.text.trim(),
          username: _usernameController.text.trim(),
          bio: _bioController.text.trim(),
          city: _cityController.text.trim(),
          gender: _selectedGender,
          interests: _selectedInterests,
        );
        await Get.find<ProfileController>().updateProfile(updatedUser);
      }

      // Update AuthController's current user as well
      final authController = Get.find<AuthController>();
      if (authController.currentUser.value != null) {
        authController.currentUser.value =
            authController.currentUser.value!.copyWith(
          displayName: _nameController.text.trim(),
          username: _usernameController.text.trim(),
          bio: _bioController.text.trim(),
          city: _cityController.text.trim(),
          gender: _selectedGender,
          interests: _selectedInterests,
        );
      }

      Get.back(result: true); // Return true to indicate successful update
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile. Please try again.',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Get.find<AuthController>().currentUser.value;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop) {
          Get.back();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Edit Profile'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: _isSaving ? null : _save,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Save',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              Center(
                child: GestureDetector(
                  onTap: _pickAvatar,
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                          border:
                              Border.all(color: AppColors.primary, width: 3),
                        ),
                        child: ClipOval(
                          child: _newAvatar != null
                              ? Image.file(_newAvatar!, fit: BoxFit.cover)
                              : user?.avatar.isNotEmpty == true
                                  ? Image.network(user!.avatar,
                                      fit: BoxFit.cover)
                                  : const Icon(
                                      Icons.person_rounded,
                                      color: Colors.white,
                                      size: 50,
                                    ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.background,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Tap to change photo',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Fields
              const _Label('Display Name'),
              CustomTextField(
                controller: _nameController,
                hint: 'Your display name',
                prefixIcon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 16),

              const _Label('Username'),
              CustomTextField(
                controller: _usernameController,
                hint: '@username',
                prefixIcon: Icons.alternate_email_rounded,
              ),
              const SizedBox(height: 16),

              const _Label('Bio'),
              TextField(
                controller: _bioController,
                style: const TextStyle(color: AppColors.white),
                maxLines: 3,
                maxLength: 150,
                decoration: InputDecoration(
                  hintText: 'Tell people about yourself...',
                  hintStyle: const TextStyle(color: AppColors.hintText),
                  filled: true,
                  fillColor: AppColors.inputFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  counterStyle: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 16),

              const _Label('City'),
              CustomTextField(
                controller: _cityController,
                hint: 'Your city',
                prefixIcon: Icons.location_city_rounded,
              ),
              const SizedBox(height: 20),

              const _Label('Gender'),
              Row(
                children: [
                  _GenderBtn(
                    label: '♂️ Male',
                    value: 'male',
                    selected: _selectedGender,
                    onTap: () => setState(() => _selectedGender = 'male'),
                  ),
                  const SizedBox(width: 12),
                  _GenderBtn(
                    label: '♀️ Female',
                    value: 'female',
                    selected: _selectedGender,
                    onTap: () => setState(() => _selectedGender = 'female'),
                  ),
                  const SizedBox(width: 12),
                  _GenderBtn(
                    label: '⚧️ Other',
                    value: 'other',
                    selected: _selectedGender,
                    onTap: () => setState(() => _selectedGender = 'other'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const _Label('Interests'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _interests.map((interest) {
                  final selected = _selectedInterests.contains(interest);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (selected) {
                        _selectedInterests.remove(interest);
                      } else if (_selectedInterests.length < 5) {
                        _selectedInterests.add(interest);
                      } else {
                        Get.snackbar(
                          'Limit Reached',
                          'You can select up to 5 interests only',
                          backgroundColor: AppColors.warning,
                          colorText: AppColors.white,
                          snackPosition: SnackPosition.BOTTOM,
                          duration: const Duration(seconds: 2),
                        );
                      }
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: selected ? AppColors.primaryGradient : null,
                        color: selected ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              selected ? Colors.transparent : AppColors.border,
                        ),
                      ),
                      child: Text(
                        interest,
                        style: TextStyle(
                          color:
                              selected ? Colors.white : AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Text(
                'Select up to 5 interests (${_selectedInterests.length}/5)',
                style: const TextStyle(color: AppColors.grey, fontSize: 11),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
}

class _GenderBtn extends StatelessWidget {
  final String label, value, selected;
  final VoidCallback onTap;
  const _GenderBtn({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.primaryGradient : null,
            color: isSelected ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? Colors.transparent : AppColors.border,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
