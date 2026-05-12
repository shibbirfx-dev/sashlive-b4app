import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/animated_badge.dart';
import 'package:sashlive/core/models/post_model.dart';
import '../controllers/profile_controller.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    String userId = '';
    if (args is Map<String, dynamic>) {
      userId = args['userId'] as String? ?? '';
    } else if (args is String) {
      userId = args;
    }

    if (userId.isNotEmpty) {
      Get.find<ProfileController>().loadUserProfile(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();
    return Obx(() {
      final user = controller.viewedUser.value ?? MockData.users.first;
      return Scaffold(
        backgroundColor: AppColors.background,
        body: CustomScrollView(
          slivers: [
            // App bar with cover
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              backgroundColor: AppColors.background,
              actions: [
                IconButton(
                  icon: const Icon(Icons.share_rounded),
                  onPressed: _shareProfile,
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded),
                  color: AppColors.surface,
                  onSelected: (v) {
                    if (v == 'block') controller.blockUser(user.uid);
                    if (v == 'report') {
                      controller.reportUser(user.uid, 'inappropriate');
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'block',
                      child: Text(
                        'Block User',
                        style: TextStyle(color: AppColors.white),
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'report',
                      child: Text(
                        'Report',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1A0A2E), Color(0xFF0D0D0D)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Stack(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColors.primaryGradient,
                              border: Border.all(
                                color: AppColors.background,
                                width: 3,
                              ),
                            ),
                            child: ClipOval(
                              child: user.avatar.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: user.avatar,
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) =>
                                          const CircleAvatar(
                                        backgroundColor: AppColors.surface,
                                        child: Icon(
                                          Icons.person,
                                          color: AppColors.grey,
                                        ),
                                      ),
                                      errorWidget: (_, __, ___) =>
                                          const CircleAvatar(
                                        backgroundColor: AppColors.surface,
                                        child: Icon(
                                          Icons.person,
                                          color: AppColors.grey,
                                        ),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.person_rounded,
                                      color: Colors.white,
                                      size: 44,
                                    ),
                            ),
                          ),
                          if (user.isLive)
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                decoration: const BoxDecoration(
                                  gradient: AppColors.liveGradient,
                                  borderRadius: BorderRadius.vertical(
                                    bottom: Radius.circular(44),
                                  ),
                                ),
                                child: const Text(
                                  'LIVE',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // VIP badge
                    if (user.vipLevel > 0)
                      Positioned(
                        bottom: 16,
                        left: 112,
                        child: VIPBadge(level: user.vipLevel),
                      ),
                  ],
                ),
              ),
            ),

            // Profile info
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    user.displayName,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  if (user.isVerified) ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.verified_rounded,
                                      color: AppColors.primary,
                                      size: 18,
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                '@${user.username}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Level badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.goldGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Lv.${user.level}',
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Stats
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _Stat(
                          value: _fmt(user.followers),
                          label: 'Followers',
                          onTap: () => Get.toNamed(
                            AppRoutes.followers,
                            arguments: {
                              'userId': user.uid,
                              'type': 'followers',
                            },
                          ),
                        ),
                        _Stat(
                          value: _fmt(user.following),
                          label: 'Following',
                          onTap: () => Get.toNamed(
                            AppRoutes.followers,
                            arguments: {
                              'userId': user.uid,
                              'type': 'following',
                            },
                          ),
                        ),
                        _Stat(
                          value: _fmt(user.totalGiftsReceived),
                          label: 'Gifts',
                          onTap: () {},
                        ),
                        _Stat(
                          value: '${user.level}',
                          label: 'Level',
                          onTap: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: Obx(
                            () => GestureDetector(
                              onTap: () => controller.toggleFollow(user.uid),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 11),
                                decoration: BoxDecoration(
                                  gradient: controller.isFollowing.value
                                      ? null
                                      : AppColors.primaryGradient,
                                  color: controller.isFollowing.value
                                      ? AppColors.surface
                                      : null,
                                  borderRadius: BorderRadius.circular(10),
                                  border: controller.isFollowing.value
                                      ? Border.all(color: AppColors.border)
                                      : null,
                                ),
                                child: Text(
                                  controller.isFollowing.value
                                      ? '? Following'
                                      : '+ Follow',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: controller.isFollowing.value
                                        ? AppColors.textSecondary
                                        : AppColors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Material(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => Get.toNamed(
                                AppRoutes.chat,
                                arguments: {
                                  'chatId': 'chat_${user.uid}',
                                  'otherUserId': user.uid,
                                  'otherUserName': user.displayName,
                                  'otherUserAvatar': user.avatar,
                                },
                              ),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 11),
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColors.border),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'Message',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Material(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _showGiftDialog,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.card_giftcard_rounded,
                                color: AppColors.giftPink,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Bio
                    if (user.bio.isNotEmpty) ...[
                      Text(
                        user.bio,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Location & join date
                    Row(
                      children: [
                        if (user.country.isNotEmpty) ...[
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: AppColors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            user.country,
                            style: const TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: AppColors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Joined ${_formatDate(user.createdAt)}',
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Posts grid
            Obx(
              () => SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 2,
                  mainAxisSpacing: 2,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= controller.userPosts.length) return null;
                    final post = controller.userPosts[index];
                    final mediaUrls = post.mediaUrls;
                    return GestureDetector(
                      onTap: () => _viewPostDetail(post),
                      child: mediaUrls.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: mediaUrls.first,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                color: AppColors.surface,
                              ),
                              errorWidget: (_, __, ___) => Image.asset(
                                'assets/images/placeholder_post.png',
                                fit: BoxFit.cover,
                              ),
                            )
                          : Container(
                              color: AppColors.surface,
                              child: const Icon(
                                Icons.text_fields_rounded,
                                color: AppColors.grey,
                              ),
                            ),
                    );
                  },
                  childCount: controller.userPosts.length,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.year}';
  }

  void _shareProfile() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Share Profile',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.qr_code, color: AppColors.primary),
              title: const Text('Show QR Code',
                  style: TextStyle(color: AppColors.white)),
              onTap: () {
                Get.back();
                final user = Get.find<ProfileController>().viewedUser.value;
                Get.toNamed(AppRoutes.profileQr, arguments: user);
              },
            ),
            ListTile(
              leading: const Icon(Icons.link, color: AppColors.primary),
              title: const Text('Copy Profile Link',
                  style: TextStyle(color: AppColors.white)),
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Link Copied',
                  'Profile link copied to clipboard',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.success,
                  colorText: Colors.white,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.share, color: AppColors.primary),
              title: const Text('Share via...',
                  style: TextStyle(color: AppColors.white)),
              onTap: () {
                Get.back();
                final user = Get.find<ProfileController>().viewedUser.value;
                if (user != null) {
                  Share.share(
                      'Check out ${user.displayName}\'s profile on SashLive: https://sashlive.app/u/${user.username}');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showGiftDialog() {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.card_giftcard,
                  size: 64, color: AppColors.giftPink),
              const SizedBox(height: 16),
              const Text(
                'Send Gift',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Send a gift to ${Get.find<ProfileController>().viewedUser.value?.displayName ?? "this user"}',
                style: const TextStyle(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Cancel',
                        style: TextStyle(color: AppColors.grey)),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Get.back();
                      // Navigate to gift catalog so user can pick a gift
                      Get.toNamed(AppRoutes.giftCatalog);
                    },
                    child: const Text('Choose Gift',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _viewPostDetail(dynamic post) {
    if (post is Map<String, dynamic>) {
      // In mock mode, posts are sometimes passed as maps from ProfileController.userPosts
      // We need to convert it back to PostModel if needed, or check how postDetail handles it.
      // Most of our screens expect the Model.
      final model = PostModel.fromMap(post);
      Get.toNamed(AppRoutes.postDetail, arguments: model);
    } else if (post is PostModel) {
      Get.toNamed(AppRoutes.postDetail, arguments: post);
    } else {
      Get.snackbar(
        'Post',
        'Post detail view coming soon',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.surface,
        colorText: AppColors.white,
      );
    }
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  final VoidCallback onTap;
  const _Stat({required this.value, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            child: Column(
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
