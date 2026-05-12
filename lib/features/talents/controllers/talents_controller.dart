import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';

class TalentsController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;

  final RxList<Map<String, dynamic>> talents = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt selectedCategory = 0.obs;

  final List<Map<String, dynamic>> categories = [
    {'id': 'all', 'label': 'All', 'icon': '⭐'},
    {'id': 'singing', 'label': 'Singing', 'icon': '🎤'},
    {'id': 'dancing', 'label': 'Dancing', 'icon': '💃'},
    {'id': 'comedy', 'label': 'Comedy', 'icon': '😂'},
    {'id': 'gaming', 'label': 'Gaming', 'icon': '🎮'},
    {'id': 'art', 'label': 'Art', 'icon': '🎨'},
    {'id': 'music', 'label': 'Music', 'icon': '🎵'},
    {'id': 'sports', 'label': 'Sports', 'icon': '⚽'},
  ];

  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    fetchTalents();
  }

  /// Fetch talents from backend
  Future<void> fetchTalents() async {
    isLoading.value = true;

    try {
      if (_isMock) {
        // Generate mock talent data
        final mockTalents = List.generate(
          12,
          (i) => {
            'id': 'talent_$i',
            'user': MockData.users[i % MockData.users.length],
            'category': [
              'singing',
              'dancing',
              'comedy',
              'gaming',
              'art',
              'music',
            ][i % 6],
            'title': [
              'Amazing Singer 🎤',
              'Pro Dancer 💃',
              'Funny Comedian 😂',
              'Gaming Pro 🎮',
              'Digital Artist 🎨',
              'Music Producer 🎵',
            ][i % 6],
            'description': 'Showcasing my talent to the world!',
            'likes': (i + 1) * 234,
            'views': (i + 1) * 1200,
            'thumbnail': 'https://picsum.photos/seed/talent$i/300/400',
            'mediaUrl': 'https://picsum.photos/seed/talent$i/300/400',
            'createdAt': DateTime.now().subtract(Duration(days: i)),
            'isApproved': true,
          },
        );
        talents.value = mockTalents;
      } else {
        await _fetchTalentsFromParse();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchTalentsFromParse() async {
    try {
      final docs = await _parseRepo.getCollection(
        'talents',
        filters: {'isApproved': true},
        orderBy: 'createdAt',
        descending: true,
        limit: 50,
      );

      final fetchedTalents = docs
          .map((d) {
            return {...d, 'id': d['objectId']};
          })
          .toList();

      talents.value = fetchedTalents;
    } catch (e) {
      Get.log('TalentsController Parse error: $e');
    }
  }



  /// Filter talents by category
  void filterByCategory(int categoryIndex) {
    selectedCategory.value = categoryIndex;
  }

  /// Get filtered talents based on selected category
  List<Map<String, dynamic>> get filteredTalents {
    if (selectedCategory.value == 0) {
      return talents; // All
    }
    final categoryId = categories[selectedCategory.value]['id'];
    return talents.where((t) => t['category'] == categoryId).toList();
  }

  /// Submit talent showcase
  Future<void> submitTalent({
    required String title,
    required String description,
    required String category,
    required String mediaUrl,
  }) async {
    isLoading.value = true;

    try {
      if (_isMock) {
        // Mock submission
        await Future.delayed(const Duration(seconds: 2));

        final newTalent = {
          'id': 'talent_${DateTime.now().millisecondsSinceEpoch}',
          'user': MockData.users.first,
          'category': category,
          'title': title,
          'description': description,
          'likes': 0,
          'views': 0,
          'thumbnail': mediaUrl,
          'mediaUrl': mediaUrl,
          'createdAt': DateTime.now(),
          'isApproved': false, // Pending approval
        };

        talents.insert(0, newTalent);
        Get.snackbar(
          'Success',
          'Your talent showcase has been submitted for review!',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        await _submitTalentToParse(
          title: title,
          description: description,
          category: category,
          mediaUrl: mediaUrl,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _submitTalentToParse({
    required String title,
    required String description,
    required String category,
    required String mediaUrl,
  }) async {
    try {
      final userId = Get.find<AuthController>().currentUser.value?.uid;
      if (userId == null) return;

      await _parseRepo.create('talents', {
        'title': title,
        'description': description,
        'category': category,
        'mediaUrl': mediaUrl,
        'userId': userId,
        'likes': 0,
        'views': 0,
        'createdAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        'isApproved': false,
      });

      Get.snackbar(
        'Success',
        'Your talent showcase has been submitted for review!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primary,
        colorText: AppColors.white,
      );
    } catch (e) {
      Get.log('TalentsController Parse error: $e');
      Get.snackbar(
        'Error',
        'Failed to submit talent showcase',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
    }
  }

  /// Like talent
  void likeTalent(String talentId) {
    final index = talents.indexWhere((t) => t['id'] == talentId);
    if (index != -1) {
      final talent = Map<String, dynamic>.from(talents[index]);
      talent['likes'] = (talent['likes'] as int) + 1;
      talents[index] = talent;
      
      if (!_isMock) {
        _parseRepo.update('talents', talentId, {'likes': talent['likes']});
      }
    }
  }

  /// Increment view count
  void incrementView(String talentId) {
    final index = talents.indexWhere((t) => t['id'] == talentId);
    if (index != -1) {
      final talent = Map<String, dynamic>.from(talents[index]);
      talent['views'] = (talent['views'] as int) + 1;
      talents[index] = talent;
      
      if (!_isMock) {
        _parseRepo.update('talents', talentId, {'views': talent['views']});
      }
    }
  }

  /// Pull to refresh
  @override
  Future<void> refresh() async {
    await fetchTalents();
  }
}

