import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Photo Album Screen -------------------------------------------------------
class PhotoAlbumScreen extends StatefulWidget {
  const PhotoAlbumScreen({super.key});
  @override
  State<PhotoAlbumScreen> createState() => _PhotoAlbumScreenState();
}

class _PhotoAlbumScreenState extends State<PhotoAlbumScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final RxBool _isSelecting = false.obs;
  final RxSet<int> _selected = <int>{}.obs;

  // Mock photos
  static final _photos = List.generate(
    24,
    (i) => _Photo(
      id: i,
      url: 'https://picsum.photos/seed/album$i/400/400',
      isVideo: i % 5 == 0,
      likes: (i + 1) * 23,
      views: (i + 1) * 120,
      createdAt: DateTime.now().subtract(Duration(days: i * 3)),
    ),
  );

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (picked != null) {
        // In a real app, upload to storage and add to user's album
        Get.snackbar(
          'Photo Added',
          'Photo uploaded successfully!',
          backgroundColor: AppColors.success,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick photo. Please try again.',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Photo Album',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          Obx(
            () => _isSelecting.value
                ? Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          _isSelecting.value = false;
                          _selected.clear();
                        },
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: AppColors.grey),
                        ),
                      ),
                      if (_selected.isNotEmpty)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_rounded,
                            color: AppColors.error,
                          ),
                          onPressed: () => _showDeleteConfirm(context),
                        ),
                    ],
                  )
                : Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.add_photo_alternate_rounded,
                          color: AppColors.white,
                        ),
                        onPressed: _addPhoto,
                        tooltip: 'Add Photo',
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.checklist_rounded,
                          color: AppColors.white,
                        ),
                        onPressed: () => _isSelecting.value = true,
                        tooltip: 'Select Photos',
                      ),
                    ],
                  ),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Photos'),
            Tab(text: 'Videos'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _PhotoGrid(
            photos: _photos,
            isSelecting: _isSelecting,
            selected: _selected,
          ),
          _PhotoGrid(
            photos: _photos.where((p) => !p.isVideo).toList(),
            isSelecting: _isSelecting,
            selected: _selected,
          ),
          _PhotoGrid(
            photos: _photos.where((p) => p.isVideo).toList(),
            isSelecting: _isSelecting,
            selected: _selected,
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Delete Photos',
          style: TextStyle(color: AppColors.white),
        ),
        content: Text(
          'Delete ${_selected.length} selected photo(s)?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _isSelecting.value = false;
              _selected.clear();
              Get.snackbar(
                'Deleted',
                'Photos deleted successfully',
                backgroundColor: AppColors.success,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  final List<_Photo> photos;
  final RxBool isSelecting;
  final RxSet<int> selected;

  const _PhotoGrid({
    required this.photos,
    required this.isSelecting,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_library_rounded, color: AppColors.grey, size: 56),
            SizedBox(height: 12),
            Text(
              'No photos yet',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: photos.length,
      itemBuilder: (_, i) {
        final photo = photos[i];
        return Obx(() {
          final isSelected = selected.contains(photo.id);
          return GestureDetector(
            onTap: () {
              if (isSelecting.value) {
                if (isSelected) {
                  selected.remove(photo.id);
                } else {
                  selected.add(photo.id);
                }
              } else {
                _showPhotoViewer(context, photo, photos, i);
              }
            },
            onLongPress: () {
              HapticFeedback.lightImpact();
              isSelecting.value = true;
              selected.add(photo.id);
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  photo.url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.surface,
                    child:
                        const Icon(Icons.image_rounded, color: AppColors.grey),
                  ),
                ),
                if (photo.isVideo)
                  const Positioned(
                    bottom: 4,
                    right: 4,
                    child: Icon(
                      Icons.play_circle_filled_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                if (isSelecting.value)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : Colors.black.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 14,
                            )
                          : null,
                    ),
                  ),
                if (isSelected)
                  Positioned.fill(
                    child: Container(
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
              ],
            ),
          );
        });
      },
    );
  }

  void _showPhotoViewer(
    BuildContext context,
    _Photo photo,
    List<_Photo> photos,
    int index,
  ) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (_) => _PhotoViewerDialog(photos: photos, initialIndex: index),
    );
  }
}

class _PhotoViewerDialog extends StatefulWidget {
  final List<_Photo> photos;
  final int initialIndex;
  const _PhotoViewerDialog({required this.photos, required this.initialIndex});
  @override
  State<_PhotoViewerDialog> createState() => _PhotoViewerDialogState();
}

class _PhotoViewerDialogState extends State<_PhotoViewerDialog> {
  late PageController _pageCtrl;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageCtrl = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photos[_currentIndex];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageCtrl,
            itemCount: widget.photos.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder: (_, i) => InteractiveViewer(
              child: Center(
                child: Image.network(
                  widget.photos[i].url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.broken_image_rounded,
                    color: Colors.white38,
                    size: 80,
                  ),
                ),
              ),
            ),
          ),
          // Top bar
          Positioned(
            top: MediaQuery.of(context).padding.top,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.transparent,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_currentIndex + 1} / ${widget.photos.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.share_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                    onPressed: () {
                      final photo = widget.photos[_currentIndex];
                      Share.share(
                        'Check out this photo on SashLive!\n${photo.url}',
                      );
                    },
                    tooltip: 'Share',
                  ),
                ],
              ),
            ),
          ),
          // Bottom bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                MediaQuery.of(context).padding.bottom + 12,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ViewerAction(
                    icon: Icons.favorite_border_rounded,
                    label: '${photo.likes}',
                    onTap: () {
                      Get.snackbar(
                        'Liked',
                        'Photo liked!',
                        backgroundColor: AppColors.success,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                        duration: const Duration(seconds: 1),
                      );
                    },
                  ),
                  _ViewerAction(
                    icon: Icons.visibility_rounded,
                    label: '${photo.views}',
                    onTap: () {
                      Get.snackbar('Views', 'Views are recorded automatically.',
                          backgroundColor: AppColors.primary);
                    },
                  ),
                  _ViewerAction(
                    icon: Icons.download_rounded,
                    label: 'Save',
                    onTap: () {
                      Get.snackbar(
                        'Saved',
                        'Photo saved to gallery',
                        backgroundColor: AppColors.success,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                  ),
                  _ViewerAction(
                    icon: Icons.delete_rounded,
                    label: 'Delete',
                    color: AppColors.error,
                    onTap: () {
                      Get.back(); // Close viewer first
                      Get.dialog(
                        AlertDialog(
                          backgroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          title: const Text(
                            'Delete Photo',
                            style: TextStyle(color: AppColors.white),
                          ),
                          content: const Text(
                            'Are you sure you want to delete this photo?',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Get.back(),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Get.back();
                                Get.snackbar(
                                  'Deleted',
                                  'Photo deleted successfully',
                                  backgroundColor: AppColors.success,
                                  colorText: Colors.white,
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewerAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ViewerAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(color: color, fontSize: 10)),
        ],
      ),
    );
  }
}

class _Photo {
  final int id;
  final String url;
  final bool isVideo;
  final int likes;
  final int views;
  final DateTime createdAt;
  const _Photo({
    required this.id,
    required this.url,
    required this.isVideo,
    required this.likes,
    required this.views,
    required this.createdAt,
  });
}
