import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';

/// Floating Action Menu - Quick access to main actions
class FloatingActionMenu extends StatefulWidget {
  const FloatingActionMenu({super.key});

  @override
  State<FloatingActionMenu> createState() => _FloatingActionMenuState();
}

class _FloatingActionMenuState extends State<FloatingActionMenu>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  final RxBool isExpanded = false.obs;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _rotationAnimation = Tween<double>(begin: 0, end: 0.75).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    if (isExpanded.value) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    isExpanded.value = !isExpanded.value;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        // Backdrop
        Obx(() => isExpanded.value
            ? GestureDetector(
                onTap: _toggleMenu,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.5),
                ),
              )
            : const SizedBox(),),

        // Menu items
        Positioned(
          right: 16,
          bottom: 80,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildMenuItem(
                  icon: Icons.videocam,
                  label: 'Go Live',
                  color: Colors.red,
                  onTap: () {
                    _toggleMenu();
                    Get.toNamed('/go-live');
                  },
                ),
                const SizedBox(height: 12),
                _buildMenuItem(
                  icon: Icons.people,
                  label: 'Party Room',
                  color: Colors.purple,
                  onTap: () {
                    _toggleMenu();
                    Get.toNamed('/party-room');
                  },
                ),
                const SizedBox(height: 12),
                _buildMenuItem(
                  icon: Icons.add_photo_alternate,
                  label: 'Create Post',
                  color: Colors.blue,
                  onTap: () {
                    _toggleMenu();
                    Get.toNamed('/create-post');
                  },
                ),
                const SizedBox(height: 12),
                _buildMenuItem(
                  icon: Icons.video_library,
                  label: 'Create Reel',
                  color: Colors.orange,
                  onTap: () {
                    _toggleMenu();
                    Get.toNamed('/create-reel');
                  },
                ),
                const SizedBox(height: 12),
                _buildMenuItem(
                  icon: Icons.casino,
                  label: 'Games',
                  color: Colors.green,
                  onTap: () {
                    _toggleMenu();
                    Get.toNamed('/games-lobby');
                  },
                ),
              ],
            ),
          ),
        ),

        // Main FAB
        Positioned(
          right: 16,
          bottom: 16,
          child: RotationTransition(
            turns: _rotationAnimation,
            child: FloatingActionButton(
              onPressed: _toggleMenu,
              backgroundColor: AppColors.primary,
              child: Obx(() => Icon(
                    isExpanded.value ? Icons.close : Icons.add,
                    size: 32,
                  ),),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.7)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }
}

