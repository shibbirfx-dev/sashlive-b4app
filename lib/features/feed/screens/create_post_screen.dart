import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/feed_controller.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _parseRepo = ParseRepository.to;
  final _captionController = TextEditingController();
  final List<File> _selectedImages = [];
  bool _isUploading = false;
  bool _isPublic = true;
  String _selectedMood = '';
  final List<String> _moods = ['😀', '😍', '😎', '🥳', '😭', '😡', '🤔', '😴'];

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(picked.map((x) => File(x.path)));
      });
    }
  }

  Future<void> _pickFromCamera() async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (picked != null) {
      setState(() => _selectedImages.add(File(picked.path)));
    }
  }

  Future<void> _post() async {
    if (_selectedImages.isEmpty && _captionController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Add a photo or caption',
        backgroundColor: AppColors.error,
      );
      return;
    }
    setState(() => _isUploading = true);
    try {
      // user variable removed as it was unused in _post
      List<String> mediaUrls = [];

      if (!MockService.enabled && _selectedImages.isNotEmpty) {
        // Upload images to Parse (Back4App)
        for (final file in _selectedImages) {
          final url = await _parseRepo.uploadFile(file, name: 'post_image.jpg');
          if (url != null) {
            mediaUrls.add(url);
          }
        }
      }

      final postId = await Get.find<FeedController>().createPost(
        caption: _captionController.text.trim(),
        mediaUrls: mediaUrls,
        type: _selectedImages.isEmpty ? 'text' : 'image',
      );
      
      if (postId != null) {
        Get.back();
        Get.snackbar(
          'Posted! 🎉',
          'Your post is live',
          backgroundColor: AppColors.success,
          colorText: Colors.white,
        );
      } else {
        throw 'Failed to create post';
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to post: $e',
          backgroundColor: AppColors.error, colorText: Colors.white);
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('New Post'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Get.back(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _isUploading ? null : _post,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                decoration: BoxDecoration(
                  gradient: _isUploading ? null : AppColors.primaryGradient,
                  color: _isUploading ? AppColors.border : null,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _isUploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Text(
                        'Post',
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User info + caption
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  Obx(() {
                    final user = Get.find<AuthController>().currentUser.value;
                    return CircleAvatar(
                      radius: 22,
                      backgroundImage: user?.avatar.isNotEmpty == true
                          ? NetworkImage(user!.avatar)
                          : null,
                      backgroundColor: AppColors.surface,
                      child: user?.avatar.isEmpty != false
                          ? const Icon(
                              Icons.person_rounded,
                              color: AppColors.white,
                            )
                          : null,
                    );
                  }),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Obx(
                          () => Text(
                            Get.find<AuthController>()
                                    .currentUser
                                    .value
                                    ?.displayName ??
                                '',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _captionController,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 15,
                          ),
                          maxLines: 5,
                          minLines: 3,
                          decoration: const InputDecoration(
                            hintText: "What's on your mind?",
                            hintStyle: TextStyle(
                              color: AppColors.hintText,
                              fontSize: 15,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Mood selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mood',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: _moods
                        .map(
                          (mood) => GestureDetector(
                            onTap: () => setState(
                              () => _selectedMood =
                                  _selectedMood == mood ? '' : mood,
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: _selectedMood == mood
                                    ? AppColors.primary.withValues(alpha: 0.2)
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _selectedMood == mood
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ),
                              child: Text(
                                mood,
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Selected images preview
            if (_selectedImages.isNotEmpty) ...[
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _selectedImages.length + 1,
                  itemBuilder: (context, index) {
                    if (index == _selectedImages.length) {
                      return GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.border,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_rounded,
                                color: AppColors.primary,
                                size: 28,
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Add',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return Stack(
                      children: [
                        Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: FileImage(_selectedImages[index]),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 12,
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedImages.removeAt(index)),
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            const Divider(color: AppColors.divider),

            // Media options
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  _MediaBtn(
                    icon: Icons.photo_library_rounded,
                    label: 'Gallery',
                    color: AppColors.success,
                    onTap: _pickImages,
                  ),
                  _MediaBtn(
                    icon: Icons.camera_alt_rounded,
                    label: 'Camera',
                    color: AppColors.info,
                    onTap: _pickFromCamera,
                  ),
                  _MediaBtn(
                    icon: Icons.location_on_rounded,
                    label: 'Location',
                    color: AppColors.error,
                    onTap: () {},
                  ),
                  _MediaBtn(
                    icon: Icons.tag_rounded,
                    label: 'Tag',
                    color: AppColors.secondary,
                    onTap: () {},
                  ),
                ],
              ),
            ),

            const Divider(color: AppColors.divider),

            // Visibility toggle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    _isPublic
                        ? Icons.public_rounded
                        : Icons.lock_outline_rounded,
                    color: AppColors.grey,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _isPublic ? 'Public' : 'Private',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Switch(
                    value: _isPublic,
                    onChanged: (v) => setState(() => _isPublic = v),
                    activeThumbColor: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _MediaBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: color, size: 20),
        label: Text(label, style: TextStyle(color: color, fontSize: 12)),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}
