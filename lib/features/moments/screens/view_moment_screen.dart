import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import 'package:video_player/video_player.dart';

import '../controllers/moments_controller.dart';

/// View moment screen - full screen story viewer
class ViewMomentScreen extends StatefulWidget {
  const ViewMomentScreen({super.key});

  @override
  State<ViewMomentScreen> createState() => _ViewMomentScreenState();
}

class _ViewMomentScreenState extends State<ViewMomentScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  VideoPlayerController? _videoController;
  final _commentController = TextEditingController();
  bool _showCommentInput = false;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextMoment();
      }
    });
    _initCurrentMoment();
  }

  void _initCurrentMoment() {
    final controller = Get.find<MomentsController>();
    final moment = controller.currentMoment;
    if (moment == null) return;

    final type = moment['type'] ?? 'image';
    if (type == 'video') {
      _initVideo((moment['videoUrl'] as String?) ?? (moment['url'] as String?) ?? '');
    } else {
      _progressController.forward();
    }
  }

  Future<void> _initVideo(String url) async {
    _isVideoInitialized = false;
    _progressController.stop();
    _progressController.reset();

    await _videoController?.dispose();
    _videoController = VideoPlayerController.networkUrl(Uri.parse(url));

    try {
      await _videoController!.initialize();
      setState(() {
        _isVideoInitialized = true;
        _progressController.duration = _videoController!.value.duration;
      });
      await _videoController!.play();
      _progressController.forward();
    } catch (e) {
      debugPrint('Error initializing video: $e');
      _nextMoment(); // Skip if video fails
    }
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _progressController.dispose();
    _videoController?.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _nextMoment() {
    final controller = Get.find<MomentsController>();
    if (controller.currentMomentIndex.value < controller.moments.length - 1) {
      controller.nextMoment();
      _progressController.reset();
      _initCurrentMoment();
    } else {
      Get.back();
    }
  }

  void _previousMoment() {
    final controller = Get.find<MomentsController>();
    if (controller.currentMomentIndex.value > 0) {
      controller.previousMoment();
      _progressController.reset();
      _initCurrentMoment();
    }
  }

  void _pauseProgress() {
    _progressController.stop();
    _videoController?.pause();
  }

  void _resumeProgress() {
    _progressController.forward();
    _videoController?.play();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MomentsController>();
    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        final moment = controller.currentMoment;
        if (moment == null) return const SizedBox();

        return GestureDetector(
          onTapDown: (_) => _pauseProgress(),
          onTapUp: (details) {
            _resumeProgress();
            // Tap right to next, tap left to previous
            final screenWidth = MediaQuery.of(context).size.width;
            if (details.globalPosition.dx > screenWidth / 2) {
              _nextMoment();
            } else {
              _previousMoment();
            }
          },
          onLongPressStart: (_) => _pauseProgress(),
          onLongPressEnd: (_) => _resumeProgress(),
          onHorizontalDragEnd: (details) {
            if (details.primaryVelocity! > 0) {
              _previousMoment();
            } else {
              _nextMoment();
            }
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Content (image or video)
              _buildContent(moment),

              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.5),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              // Progress bars
              _buildProgressBars(controller),

              // Top bar
              _buildTopBar(moment),

              // Bottom actions
              _buildBottomActions(moment),

              // Comment input
              if (_showCommentInput) _buildCommentInput(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildContent(Map<String, dynamic> moment) {
    final type = moment['type'] ?? 'image';
    if (type == 'video') {
      if (_isVideoInitialized && _videoController != null) {
        return Center(
          child: AspectRatio(
            aspectRatio: _videoController!.value.aspectRatio,
            child: VideoPlayer(_videoController!),
          ),
        );
      } else {
        return Container(
          color: Colors.black,
          child: const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        );
      }
    } else {
      return Image.network(
        (moment['imageUrl'] as String?) ?? (moment['thumbnail'] as String?) ?? '',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Container(
          color: Colors.black,
          child: const Center(
            child: Icon(Icons.broken_image, color: Colors.white54, size: 64),
          ),
        ),
      );
    }
  }

  Widget _buildProgressBars(MomentsController controller) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: List.generate(
              controller.moments.length,
              (index) => Expanded(
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: Colors.white30,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: AnimatedBuilder(
                    animation: _progressController,
                    builder: (context, child) {
                      double progress = 0;
                      if (index < controller.currentMomentIndex.value) {
                        progress = 1;
                      } else if (index == controller.currentMomentIndex.value) {
                        progress = _progressController.value;
                      }
                      return FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: progress,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(Map<String, dynamic> moment) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Row(
            children: [
              UserAvatar(
                url: (moment['userAvatar'] as String?) ?? '',
                size: 36,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moment['userName'] as String? ?? 'User',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _formatTime(moment['createdAt']),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onPressed: () => _showOptions(moment),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Get.back(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions(Map<String, dynamic> moment) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _showCommentInput = true);
                    _pauseProgress();
                  },
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.white30),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            color: Colors.white70, size: 20,),
                        SizedBox(width: 8),
                        Text(
                          'Send message...',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _ActionButton(
                icon: Icons.favorite_border,
                count: (moment['likeCount'] as num?)?.toInt() ?? 0,
                onTap: () => Get.find<MomentsController>().likeMoment(),
              ),
              const SizedBox(width: 12),
              _ActionButton(
                icon: Icons.send_rounded,
                onTap: () => _shareMoment(moment),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentInput() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        color: Colors.black87,
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 12,
          bottom: MediaQuery.of(context).viewInsets.bottom + 12,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Send message...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white12,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                onSubmitted: (text) => _sendComment(text),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.send, color: AppColors.primary),
              onPressed: () => _sendComment(_commentController.text),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white54),
              onPressed: () {
                setState(() => _showCommentInput = false);
                _resumeProgress();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _sendComment(String text) {
    if (text.trim().isEmpty) return;
    Get.find<MomentsController>().commentOnMoment(text.trim());
    _commentController.clear();
    setState(() => _showCommentInput = false);
    _resumeProgress();
    Get.snackbar('Sent', 'Your message was sent',
        snackPosition: SnackPosition.BOTTOM,);
  }

  void _showOptions(Map<String, dynamic> moment) {
    _pauseProgress();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.report, color: Colors.red),
              title:
                  const Text('Report', style: TextStyle(color: Colors.white)),
              onTap: () {
                Get.back();
                _resumeProgress();
              },
            ),
            ListTile(
              leading: const Icon(Icons.block, color: Colors.orange),
              title: const Text('Block User',
                  style: TextStyle(color: Colors.white),),
              onTap: () {
                Get.back();
                _resumeProgress();
              },
            ),
          ],
        ),
      ),
    ).then((_) => _resumeProgress());
  }

  void _shareMoment(Map<String, dynamic> moment) {
    Get.snackbar('Share', 'Sharing moment...',
        snackPosition: SnackPosition.BOTTOM,);
  }

  String _formatTime(dynamic createdAt) {
    if (createdAt == null) return '';

    DateTime dateTime;
    if (createdAt is DateTime) {
      dateTime = createdAt;
    } else if (createdAt is int) {
      dateTime = DateTime.fromMillisecondsSinceEpoch(createdAt);
    } else if (createdAt is String) {
      dateTime = DateTime.tryParse(createdAt) ?? DateTime.now();
    } else {
      return '';
    }

    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final int? count;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          if (count != null && count! > 0) ...[
            const SizedBox(height: 4),
            Text(
              _formatCount(count!),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }
}

