import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import '../controllers/talents_controller.dart';

class TalentsScreen extends GetView<TalentsController> {
  const TalentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Talents'),
        actions: [
          TextButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.showcaseTalent),
            icon: const Icon(Icons.add_rounded, color: AppColors.primary),
            label: const Text('Showcase',
                style: TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w600,),),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category tabs
          Obx(() => SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: controller.categories.length,
                  itemBuilder: (context, i) {
                    final sel = i == controller.selectedCategory.value;
                    return GestureDetector(
                      onTap: () => controller.filterByCategory(i),
                      child: Container(
                        margin:
                            const EdgeInsets.only(right: 8, top: 6, bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          gradient: sel ? AppColors.primaryGradient : null,
                          color: sel ? null : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color:
                                  sel ? Colors.transparent : AppColors.border,),
                        ),
                        child: Row(children: [
                          Text(controller.categories[i]['icon'] as String,
                              style: const TextStyle(fontSize: 14),),
                          const SizedBox(width: 6),
                          Text(controller.categories[i]['label'] as String,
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
                  },
                ),
              ),),

          // Talents grid
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.talents.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              final filteredTalents = controller.filteredTalents;

              if (filteredTalents.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('?', style: TextStyle(fontSize: 48)),
                      SizedBox(height: 12),
                      Text('No talents yet',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 15,),),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.primary,
                backgroundColor: AppColors.surface,
                onRefresh: controller.refresh,
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: filteredTalents.length,
                  itemBuilder: (context, index) =>
                      _TalentCard(talent: filteredTalents[index]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _TalentCard extends StatelessWidget {
  final Map<String, dynamic> talent;
  const _TalentCard({required this.talent});

  @override
  Widget build(BuildContext context) {
    final user = talent['user'];
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.showcaseTalent, arguments: talent),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Thumbnail
            Image.network(
              talent['thumbnail'] as String,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.3),
                      AppColors.surface,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: const Center(
                    child: Icon(Icons.star_rounded,
                        color: AppColors.primary, size: 40,),),
              ),
            ),
            // Gradient overlay
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Color(0xDD000000)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            // Category badge
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                 child: Text(talent['category'] as String,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,),),
              ),
            ),
            // Bottom info
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(talent['title'] as String,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        UserAvatar(url: (user as UserModel).avatar, size: 20),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text((user).displayName,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 10,),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.favorite_rounded,
                            color: AppColors.error, size: 12,),
                        const SizedBox(width: 3),
                        Text(_fmt(talent['likes'] as int),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 10,),),
                        const SizedBox(width: 8),
                        const Icon(Icons.remove_red_eye_rounded,
                            color: Colors.white54, size: 12,),
                        const SizedBox(width: 3),
                        Text(_fmt(talent['views'] as int),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 10,),),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

