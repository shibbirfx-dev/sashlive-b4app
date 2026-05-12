import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/talents_controller.dart';

class ShowcaseTalentScreen extends StatefulWidget {
  const ShowcaseTalentScreen({super.key});

  @override
  State<ShowcaseTalentScreen> createState() => _ShowcaseTalentScreenState();
}

class _ShowcaseTalentScreenState extends State<ShowcaseTalentScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedCategory = 'singing';
  String? _mediaPath;
  final _picker = ImagePicker();

  final List<Map<String, dynamic>> _categories = [
    {'id': 'singing', 'label': 'Singing', 'icon': '🎤'},
    {'id': 'dancing', 'label': 'Dancing', 'icon': '💃'},
    {'id': 'comedy', 'label': 'Comedy', 'icon': '😂'},
    {'id': 'gaming', 'label': 'Gaming', 'icon': '🎮'},
    {'id': 'art', 'label': 'Art', 'icon': '🎨'},
    {'id': 'music', 'label': 'Music', 'icon': '🎵'},
    {'id': 'sports', 'label': 'Sports', 'icon': '⚽'},
    {'id': 'other', 'label': 'Other', 'icon': '✨'},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickMedia() async {
    final source = await Get.bottomSheet<ImageSource>(
      Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: AppColors.primary,),
              title: const Text('Choose from Gallery',
                  style: TextStyle(color: AppColors.white),),
              onTap: () => Get.back(result: ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded,
                  color: AppColors.primary,),
              title: const Text('Take Photo/Video',
                  style: TextStyle(color: AppColors.white),),
              onTap: () => Get.back(result: ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source != null) {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        if (!mounted) return;
        setState(() => _mediaPath = pickedFile.path);
      }
    }
  }

  Future<void> _submitTalent() async {
    if (_titleController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please add a title',
          backgroundColor: AppColors.error, colorText: Colors.white,);
      return;
    }

    if (_mediaPath == null) {
      Get.snackbar('Error', 'Please upload a photo or video',
          backgroundColor: AppColors.error, colorText: Colors.white,);
      return;
    }

    final controller = Get.find<TalentsController>();
    await controller.submitTalent(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _selectedCategory,
      mediaUrl: _mediaPath!, // In production, upload to Firebase Storage first
    );

    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Showcase Talent'),
        leading: IconButton(
            icon: const Icon(Icons.close_rounded), onPressed: () => Get.back(),),
      ),
      body: GetBuilder<TalentsController>(
        init: Get.find<TalentsController>(),
        builder: (controller) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Text('⭐', style: TextStyle(fontSize: 36)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Share Your Talent!',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,),),
                          SizedBox(height: 4),
                          Text('Get discovered by fans and agencies worldwide',
                              style: TextStyle(
                                  color: Colors.black87, fontSize: 12,),),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Video/image upload
              GestureDetector(
                onTap: _pickMedia,
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: _mediaPath == null
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.upload_rounded,
                                  color: AppColors.primary, size: 44,),
                              SizedBox(height: 10),
                              Text('Upload Video or Photo',
                                  style: TextStyle(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,),),
                              SizedBox(height: 4),
                              Text('Show the world what you can do!',
                                  style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,),),
                            ],
                          ),
                        )
                      : Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: const Center(
                                child: Icon(Icons.check_circle_rounded,
                                    color: AppColors.success, size: 48,),
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                icon: const Icon(Icons.close_rounded,
                                    color: Colors.white,),
                                onPressed: () =>
                                    setState(() => _mediaPath = null),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),

              const _Label('Title'),
              TextField(
                controller: _titleController,
                style: const TextStyle(color: AppColors.white),
                decoration: _inputDec('e.g. "My Original Song 🎵"'),
              ),
              const SizedBox(height: 14),

              const _Label('Description'),
              TextField(
                controller: _descController,
                style: const TextStyle(color: AppColors.white),
                maxLines: 3,
                decoration: _inputDec('Tell us about your talent...'),
              ),
              const SizedBox(height: 16),

              const _Label('Category'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((c) {
                  final sel = _selectedCategory == c['id'];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = c['id'] as String),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8,),
                      decoration: BoxDecoration(
                        gradient: sel ? AppColors.primaryGradient : null,
                        color: sel ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: sel ? Colors.transparent : AppColors.border,),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(c['icon'] as String, style: const TextStyle(fontSize: 14)),
                        const SizedBox(width: 6),
                        Text(c['label'] as String,
                            style: TextStyle(
                                color: sel
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight:
                                    sel ? FontWeight.w600 : FontWeight.w400,),),
                      ],),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),

              GradientButton(
                text: controller.isLoading.value
                    ? 'Uploading...'
                    : '⭐ Showcase Now',
                isLoading: controller.isLoading.value,
                onPressed: controller.isLoading.value ? null : _submitTalent,
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.hintText),
        filled: true,
        fillColor: AppColors.inputFill,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),),
      );
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,),),
      );
}

