import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';

/// Enhanced Gift Panel Bottom Sheet
class EnhancedGiftPanel extends StatefulWidget {
  final Function(String giftId, int quantity) onSendGift;

  const EnhancedGiftPanel({
    super.key,
    required this.onSendGift,
  });

  @override
  State<EnhancedGiftPanel> createState() => _EnhancedGiftPanelState();
}

class _EnhancedGiftPanelState extends State<EnhancedGiftPanel>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final RxInt selectedQuantity = 1.obs;

  final List<Map<String, dynamic>> gifts = [
    {
      'id': 'rose',
      'name': 'Rose',
      'icon': '🌹',
      'price': 10,
      'category': 'basic',
    },
    {
      'id': 'heart',
      'name': 'Heart',
      'icon': '❤️',
      'price': 20,
      'category': 'basic',
    },
    {
      'id': 'kiss',
      'name': 'Kiss',
      'icon': '💋',
      'price': 30,
      'category': 'basic',
    },
    {
      'id': 'diamond',
      'name': 'Diamond',
      'icon': '💎',
      'price': 100,
      'category': 'premium',
    },
    {
      'id': 'crown',
      'name': 'Crown',
      'icon': '👑',
      'price': 200,
      'category': 'premium',
    },
    {
      'id': 'rocket',
      'name': 'Rocket',
      'icon': '🚀',
      'price': 500,
      'category': 'luxury',
    },
    {
      'id': 'castle',
      'name': 'Castle',
      'icon': '🏰',
      'price': 1000,
      'category': 'luxury',
    },
    {
      'id': 'yacht',
      'name': 'Yacht',
      'icon': '🛥️',
      'price': 5000,
      'category': 'luxury',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _getGiftsByCategory(String category) {
    if (category == 'all') return gifts;
    return gifts.where((g) => g['category'] == category).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Send Gift',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close, color: AppColors.white),
                ),
              ],
            ),
          ),

          // Tabs
          TabBar(
            controller: _tabController,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.white.withValues(alpha: 0.6),
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Basic'),
              Tab(text: 'Premium'),
              Tab(text: 'Luxury'),
            ],
          ),

          // Gift Grid
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildGiftGrid(_getGiftsByCategory('all')),
                _buildGiftGrid(_getGiftsByCategory('basic')),
                _buildGiftGrid(_getGiftsByCategory('premium')),
                _buildGiftGrid(_getGiftsByCategory('luxury')),
              ],
            ),
          ),

          // Quantity Selector
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.overlay.withValues(alpha: 0.3),
              border: Border(
                top: BorderSide(color: AppColors.white.withValues(alpha: 0.1)),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  'Quantity:',
                  style: TextStyle(color: AppColors.white, fontSize: 16),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Obx(() => Wrap(
                        spacing: 12,
                        children: [1, 10, 66, 188, 520, 1314].map((qty) {
                          return ChoiceChip(
                            label: Text('$qty'),
                            selected: selectedQuantity.value == qty,
                            onSelected: (selected) {
                              if (selected) selectedQuantity.value = qty;
                            },
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: selectedQuantity.value == qty
                                  ? AppColors.white
                                  : AppColors.white.withValues(alpha: 0.6),
                            ),
                          );
                        }).toList(),
                      ),),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGiftGrid(List<Map<String, dynamic>> giftList) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: giftList.length,
      itemBuilder: (context, index) {
        final gift = giftList[index];
        return GestureDetector(
          onTap: () {
            widget.onSendGift(gift['id'] as String, selectedQuantity.value);
            Get.back();
            Get.snackbar(
              'Gift Sent!',
              '${gift['name'] as String} x${selectedQuantity.value}',
              backgroundColor: AppColors.success,
              colorText: AppColors.white,
              duration: const Duration(seconds: 2),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary.withValues(alpha: 0.3),
                  AppColors.primary.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  gift['icon'] as String,
                  style: const TextStyle(fontSize: 40),
                ),
                const SizedBox(height: 8),
                Text(
                  gift['name'] as String,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: AppColors.coinGold,
                      size: 14,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${gift['price']}',
                      style: const TextStyle(
                        color: AppColors.coinGold,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// More Options Bottom Sheet
class MoreOptionsPanel extends StatelessWidget {
  const MoreOptionsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Options
          _buildOption(
            icon: Icons.share,
            title: 'Share',
            onTap: () {
              Get.back();
              Get.snackbar('Share', 'Share functionality');
            },
          ),
          _buildOption(
            icon: Icons.report,
            title: 'Report',
            color: AppColors.error,
            onTap: () {
              Get.back();
              Get.snackbar('Report', 'Report functionality');
            },
          ),
          _buildOption(
            icon: Icons.block,
            title: 'Block User',
            color: AppColors.error,
            onTap: () {
              Get.back();
              Get.snackbar('Block', 'Block functionality');
            },
          ),
          _buildOption(
            icon: Icons.copy,
            title: 'Copy Link',
            onTap: () {
              Get.back();
              Get.snackbar('Copied', 'Link copied to clipboard');
            },
          ),
          _buildOption(
            icon: Icons.bookmark,
            title: 'Save',
            onTap: () {
              Get.back();
              Get.snackbar('Saved', 'Saved to bookmarks');
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildOption({
    required IconData icon,
    required String title,
    Color? color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.white),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? AppColors.white,
          fontSize: 16,
        ),
      ),
      onTap: onTap,
    );
  }
}

/// Filter Panel
class FilterPanel extends StatefulWidget {
  const FilterPanel({super.key});

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  final RxString selectedGender = 'All'.obs;
  final RxString selectedAge = 'All'.obs;
  final RxString selectedLocation = 'All'.obs;
  final RxBool onlineOnly = false.obs;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filters',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    selectedGender.value = 'All';
                    selectedAge.value = 'All';
                    selectedLocation.value = 'All';
                    onlineOnly.value = false;
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildFilterSection(
                  'Gender',
                  ['All', 'Male', 'Female'],
                  selectedGender,
                ),
                const SizedBox(height: 24),
                _buildFilterSection(
                  'Age',
                  ['All', '18-25', '26-35', '36-45', '46+'],
                  selectedAge,
                ),
                const SizedBox(height: 24),
                _buildFilterSection(
                  'Location',
                  ['All', 'Nearby', 'Same Country', 'International'],
                  selectedLocation,
                ),
                const SizedBox(height: 24),
                Obx(() => SwitchListTile(
                      title: const Text(
                        'Online Only',
                        style: TextStyle(color: AppColors.white),
                      ),
                      value: onlineOnly.value,
                      onChanged: (value) => onlineOnly.value = value,
                      activeThumbColor: AppColors.primary,
                    ),),
              ],
            ),
          ),

          // Apply Button
          Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Get.back(result: {
                    'gender': selectedGender.value,
                    'age': selectedAge.value,
                    'location': selectedLocation.value,
                    'onlineOnly': onlineOnly.value,
                  },);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(
    String title,
    List<String> options,
    RxString selectedValue,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Obx(() => Wrap(
              spacing: 12,
              runSpacing: 12,
              children: options.map((option) {
                return ChoiceChip(
                  label: Text(option),
                  selected: selectedValue.value == option,
                  onSelected: (selected) {
                    if (selected) selectedValue.value = option;
                  },
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selectedValue.value == option
                        ? AppColors.white
                        : AppColors.white.withValues(alpha: 0.6),
                  ),
                );
              }).toList(),
            ),),
      ],
    );
  }
}

/// Helper functions to show bottom sheets
void showEnhancedGiftPanel({
  required Function(String giftId, int quantity) onSendGift,
}) {
  Get.bottomSheet(
    EnhancedGiftPanel(onSendGift: onSendGift),
    isScrollControlled: true,
  );
}

void showMoreOptionsPanel() {
  Get.bottomSheet(
    const MoreOptionsPanel(),
  );
}

void showFilterPanel() async {
  final result = await Get.bottomSheet(
    const FilterPanel(),
    isScrollControlled: true,
  );
  if (result != null) {
    Get.snackbar('Filters Applied', 'Filters have been applied');
  }
}
