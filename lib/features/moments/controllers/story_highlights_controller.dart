import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

class HighlightModel {
  final String id;
  final String title;
  final String coverEmoji;
  final Color coverColor;
  final int stories;
  final DateTime createdAt;

  HighlightModel({
    required this.id,
    required this.title,
    required this.coverEmoji,
    required this.coverColor,
    required this.stories,
    required this.createdAt,
  });
}

class StoryHighlightsController extends GetxController {
  final RxList<HighlightModel> highlights = <HighlightModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadHighlights();
  }

  void _loadHighlights() {
    highlights.assignAll([
      HighlightModel(
        id: 'h1',
        title: 'Best Moments',
        coverEmoji: '⭐',
        coverColor: const Color(0xFFFF4D8D),
        stories: 12,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      HighlightModel(
        id: 'h2',
        title: 'Live Streams',
        coverEmoji: '🎥',
        coverColor: const Color(0xFFFF0844),
        stories: 8,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      HighlightModel(
        id: 'h3',
        title: 'Travel',
        coverEmoji: '✈️',
        coverColor: const Color(0xFF2575FC),
        stories: 24,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
      HighlightModel(
        id: 'h4',
        title: 'Gaming',
        coverEmoji: '🎮',
        coverColor: const Color(0xFF6A11CB),
        stories: 16,
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
    ]);
  }

  void addHighlight(String title, String emoji, Color color) {
    highlights.insert(
      0,
      HighlightModel(
        id: 'h${highlights.length + 1}',
        title: title,
        coverEmoji: emoji,
        coverColor: color,
        stories: 0,
        createdAt: DateTime.now(),
      ),
    );
    Get.snackbar(
      '✨ Highlight Created!',
      'Your new highlight has been created',
      backgroundColor: AppColors.success.withValues(alpha: 0.9),
      colorText: Colors.white,
    );
  }

  void deleteHighlight(String id) {
    highlights.removeWhere((h) => h.id == id);
    Get.snackbar(
      'Deleted',
      'Highlight removed successfully',
      backgroundColor: AppColors.error.withValues(alpha: 0.9),
      colorText: Colors.white,
    );
  }
}
