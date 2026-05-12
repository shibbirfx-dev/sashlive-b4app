import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../wallet/controllers/wallet_controller.dart';

// ─── Item Models ─────────────────────────────────────────────────────────────

enum ShopCategory {
  frames,
  entryAnimations,
  badges,
  chatBubbles,
  roomThemes,
  stickers
}

class ShopItem {
  final String id;
  final String name;
  final String description;
  final String previewUrl;
  final int price;
  final ShopCategory category;
  final bool isPremium;
  final bool isNew;
  final bool isLimited;
  final int? limitedStock;
  final String? vipRequired; // e.g. 'VIP3'
  bool isOwned;
  bool isEquipped;

  ShopItem({
    required this.id,
    required this.name,
    required this.description,
    required this.previewUrl,
    required this.price,
    required this.category,
    this.isPremium = false,
    this.isNew = false,
    this.isLimited = false,
    this.limitedStock,
    this.vipRequired,
    this.isOwned = false,
    this.isEquipped = false,
  });

  factory ShopItem.fromMap(Map<String, dynamic> m) => ShopItem(
        id: m['id'] as String,
        name: m['name'] as String,
        description: (m['description'] as String?) ?? '',
        previewUrl: (m['previewUrl'] as String?) ?? '',
        price: (m['price'] as num?)?.toInt() ?? 0,
        category: ShopCategory.values.firstWhere(
          (c) => c.name == (m['category'] as String?),
          orElse: () => ShopCategory.frames,
        ),
        isPremium: (m['isPremium'] as bool?) ?? false,
        isNew: (m['isNew'] as bool?) ?? false,
        isLimited: (m['isLimited'] as bool?) ?? false,
        limitedStock: (m['limitedStock'] as num?)?.toInt(),
        vipRequired: m['vipRequired'] as String?,
        isOwned: (m['isOwned'] as bool?) ?? false,
        isEquipped: (m['isEquipped'] as bool?) ?? false,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'previewUrl': previewUrl,
        'price': price,
        'category': category.name,
        'isPremium': isPremium,
        'isNew': isNew,
        'isLimited': isLimited,
        'limitedStock': limitedStock,
        'vipRequired': vipRequired,
        'isOwned': isOwned,
        'isEquipped': isEquipped,
      };
}

// ─── Controller ──────────────────────────────────────────────────────────────

class ShopController extends GetxController {
  final _db = ParseRepository.to;
  final _authController = Get.find<AuthController>();

  bool get _isMock => MockService.enabled;

  // State
  final RxList<ShopItem> allItems = <ShopItem>[].obs;
  final RxList<ShopItem> ownedItems = <ShopItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isPurchasing = false.obs;
  final Rx<ShopCategory> selectedCategory = ShopCategory.frames.obs;
  final RxString searchQuery = ''.obs;

  // Equipped items
  final RxString equippedFrame = ''.obs;
  final RxString equippedEntryAnimation = ''.obs;
  final RxString equippedBadge = ''.obs;
  final RxString equippedChatBubble = ''.obs;
  final RxString equippedRoomTheme = ''.obs;

  List<ShopItem> get filteredItems {
    var items =
        allItems.where((i) => i.category == selectedCategory.value).toList();
    if (searchQuery.value.isNotEmpty) {
      items = items
          .where((i) =>
              i.name.toLowerCase().contains(searchQuery.value.toLowerCase()))
          .toList();
    }
    return items;
  }

  List<ShopItem> get categoryOwnedItems =>
      ownedItems.where((i) => i.category == selectedCategory.value).toList();

  @override
  void onInit() {
    super.onInit();
    loadShopData();
  }

  // ─── Load ──────────────────────────────────────────────────────────────────

  Future<void> loadShopData() async {
    isLoading.value = true;
    try {
      if (_isMock) {
        allItems.value = _buildMockItems();
        await _loadOwnedItems();
        _applyOwnership();
      } else {
        await _loadFromParse();
      }
    } catch (e) {
      debugPrint('[ShopController] loadShopData error: $e');
      allItems.value = _buildMockItems();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadFromParse() async {
    final results = await _db.getCollection('ShopItem');
    allItems.value = results
        .map((d) => ShopItem.fromMap({...d, 'id': d['objectId']}))
        .toList();
    await _loadOwnedItems();
    _applyOwnership();
  }

  Future<void> _loadOwnedItems() async {
    final uid = _authController.currentUser.value?.uid;
    if (uid == null) return;

    if (_isMock) {
      // Give user a few starter items
      ownedItems.value = allItems
          .where((i) => i.price == 0 || i.id.endsWith('_starter'))
          .toList();
      return;
    }

    final inventory = await _db.getCollection('Inventory', where: [['userId', '==', uid]]);
    final ownedIds = inventory.map((d) => d['itemId'] as String).toSet();
    
    final userData = await _db.getDoc('User', uid);
    final equipped = userData?['equipped'] as Map<String, dynamic>? ?? {};

    equippedFrame.value = (equipped['frame'] as String?) ?? '';
    equippedEntryAnimation.value =
        (equipped['entryAnimation'] as String?) ?? '';
    equippedBadge.value = (equipped['badge'] as String?) ?? '';
    equippedChatBubble.value = (equipped['chatBubble'] as String?) ?? '';
    equippedRoomTheme.value = (equipped['roomTheme'] as String?) ?? '';

    ownedItems.value = allItems.where((i) => ownedIds.contains(i.id)).toList();
  }

  void _applyOwnership() {
    for (final item in allItems) {
      item.isOwned = ownedItems.any((o) => o.id == item.id);
      item.isEquipped = _isEquipped(item);
    }
    allItems.refresh();
  }

  bool _isEquipped(ShopItem item) {
    switch (item.category) {
      case ShopCategory.frames:
        return equippedFrame.value == item.id;
      case ShopCategory.entryAnimations:
        return equippedEntryAnimation.value == item.id;
      case ShopCategory.badges:
        return equippedBadge.value == item.id;
      case ShopCategory.chatBubbles:
        return equippedChatBubble.value == item.id;
      case ShopCategory.roomThemes:
        return equippedRoomTheme.value == item.id;
      case ShopCategory.stickers:
        return false;
    }
  }

  // ─── Purchase ──────────────────────────────────────────────────────────────

  Future<bool> purchaseItem(ShopItem item) async {
    if (isPurchasing.value) return false;
    if (item.isOwned) {
      Get.snackbar('Already Owned', 'You already own ${item.name}');
      return false;
    }

    isPurchasing.value = true;
    try {
      // Deduct coins via WalletController
      final wallet = Get.find<WalletController>();
      final success = await wallet.purchaseShopItem(item.name, item.price);
      if (!success) return false;

      // Add to inventory
      if (!_isMock) {
        final uid = _authController.currentUser.value?.uid;
        if (uid != null) {
          await _db.addDoc('Inventory', {
            'userId': uid,
            'itemId': item.id,
            'category': item.category.name,
            'purchasedAt': DateTime.now().toIso8601String(),
          });
        }
      }

      item.isOwned = true;
      ownedItems.add(item);
      allItems.refresh();

      Get.snackbar(
        '🎉 Purchased!',
        '${item.name} added to your inventory',
        backgroundColor: AppColors.success,
        colorText: AppColors.white,
      );
      return true;
    } catch (e) {
      debugPrint('[ShopController] purchaseItem error: $e');
      Get.snackbar('Error', 'Purchase failed: $e',
          backgroundColor: AppColors.error);
      return false;
    } finally {
      isPurchasing.value = false;
    }
  }

  // ─── Equip ─────────────────────────────────────────────────────────────────

  Future<void> equipItem(ShopItem item) async {
    if (!item.isOwned) {
      Get.snackbar('Not Owned', 'Purchase this item first');
      return;
    }

    // Unequip previous item in same category
    for (final i in allItems) {
      if (i.category == item.category && i.isEquipped) {
        i.isEquipped = false;
      }
    }

    item.isEquipped = true;
    _updateEquippedState(item);
    allItems.refresh();

    if (!_isMock) {
      final uid = _authController.currentUser.value?.uid;
      if (uid != null) {
        final fieldName = _categoryFieldName(item.category);
        final userData = await _db.getDoc('User', uid);
        final equipped = Map<String, dynamic>.from(userData?['equipped'] as Map? ?? {});
        equipped[fieldName] = item.id;
        await _db.updateDoc('User', uid, {'equipped': equipped});
      }
    }

    Get.snackbar(
      '✅ Equipped',
      '${item.name} is now active',
      backgroundColor: AppColors.primary,
      colorText: AppColors.white,
    );
  }

  Future<void> unequipItem(ShopItem item) async {
    item.isEquipped = false;
    _updateEquippedState(item, unequip: true);
    allItems.refresh();

    if (!_isMock) {
      final uid = _authController.currentUser.value?.uid;
      if (uid != null) {
        final fieldName = _categoryFieldName(item.category);
        final userData = await _db.getDoc('User', uid);
        final equipped = Map<String, dynamic>.from(userData?['equipped'] as Map? ?? {});
        equipped.remove(fieldName);
        await _db.updateDoc('User', uid, {'equipped': equipped});
      }
    }
  }

  void _updateEquippedState(ShopItem item, {bool unequip = false}) {
    final val = unequip ? '' : item.id;
    switch (item.category) {
      case ShopCategory.frames:
        equippedFrame.value = val;
        break;
      case ShopCategory.entryAnimations:
        equippedEntryAnimation.value = val;
        break;
      case ShopCategory.badges:
        equippedBadge.value = val;
        break;
      case ShopCategory.chatBubbles:
        equippedChatBubble.value = val;
        break;
      case ShopCategory.roomThemes:
        equippedRoomTheme.value = val;
        break;
      case ShopCategory.stickers:
        break;
    }
  }

  String _categoryFieldName(ShopCategory cat) {
    switch (cat) {
      case ShopCategory.frames:
        return 'frame';
      case ShopCategory.entryAnimations:
        return 'entryAnimation';
      case ShopCategory.badges:
        return 'badge';
      case ShopCategory.chatBubbles:
        return 'chatBubble';
      case ShopCategory.roomThemes:
        return 'roomTheme';
      case ShopCategory.stickers:
        return 'stickers';
    }
  }

  // ─── Mock Data ─────────────────────────────────────────────────────────────

  List<ShopItem> _buildMockItems() {
    return [
      // ── Frames ──────────────────────────────────────────────────────────
      ShopItem(
        id: 'frame_starter',
        name: 'Classic Frame',
        description: 'A clean classic profile frame',
        previewUrl: '',
        price: 0,
        category: ShopCategory.frames,
        isOwned: true,
      ),
      ShopItem(
        id: 'frame_gold',
        name: 'Gold Crown Frame',
        description: 'Shimmering gold crown border',
        previewUrl: '',
        price: 500,
        category: ShopCategory.frames,
        isNew: true,
      ),
      ShopItem(
        id: 'frame_galaxy',
        name: 'Galaxy Frame',
        description: 'Cosmic galaxy animated border',
        previewUrl: '',
        price: 1200,
        category: ShopCategory.frames,
        isPremium: true,
      ),
      ShopItem(
        id: 'frame_fire',
        name: 'Fire Frame',
        description: 'Blazing fire animated border',
        previewUrl: '',
        price: 800,
        category: ShopCategory.frames,
      ),
      ShopItem(
        id: 'frame_diamond',
        name: 'Diamond Frame',
        description: 'Sparkling diamond border',
        previewUrl: '',
        price: 2000,
        category: ShopCategory.frames,
        isPremium: true,
        vipRequired: 'VIP3',
      ),
      ShopItem(
        id: 'frame_rainbow',
        name: 'Rainbow Frame',
        description: 'Colorful rainbow animated border',
        previewUrl: '',
        price: 600,
        category: ShopCategory.frames,
      ),

      // ── Entry Animations ────────────────────────────────────────────────
      ShopItem(
        id: 'entry_basic',
        name: 'Basic Entry',
        description: 'Simple entrance animation',
        previewUrl: '',
        price: 0,
        category: ShopCategory.entryAnimations,
        isOwned: true,
      ),
      ShopItem(
        id: 'entry_fireworks',
        name: 'Fireworks Entry',
        description: 'Explosive fireworks entrance',
        previewUrl: '',
        price: 1000,
        category: ShopCategory.entryAnimations,
        isNew: true,
      ),
      ShopItem(
        id: 'entry_royal',
        name: 'Royal Entry',
        description: 'Grand royal entrance with fanfare',
        previewUrl: '',
        price: 2500,
        category: ShopCategory.entryAnimations,
        isPremium: true,
      ),
      ShopItem(
        id: 'entry_dragon',
        name: 'Dragon Entry',
        description: 'Fierce dragon entrance animation',
        previewUrl: '',
        price: 3000,
        category: ShopCategory.entryAnimations,
        isPremium: true,
        isLimited: true,
        limitedStock: 100,
      ),
      ShopItem(
        id: 'entry_angel',
        name: 'Angel Entry',
        description: 'Heavenly angel entrance',
        previewUrl: '',
        price: 1500,
        category: ShopCategory.entryAnimations,
      ),

      // ── Badges ──────────────────────────────────────────────────────────
      ShopItem(
        id: 'badge_star',
        name: 'Star Badge',
        description: 'Shining star badge',
        previewUrl: '',
        price: 300,
        category: ShopCategory.badges,
      ),
      ShopItem(
        id: 'badge_crown',
        name: 'Crown Badge',
        description: 'Royal crown badge',
        previewUrl: '',
        price: 800,
        category: ShopCategory.badges,
        isPremium: true,
      ),
      ShopItem(
        id: 'badge_verified',
        name: 'Verified Badge',
        description: 'Blue verified checkmark',
        previewUrl: '',
        price: 5000,
        category: ShopCategory.badges,
        isPremium: true,
        vipRequired: 'VIP5',
      ),
      ShopItem(
        id: 'badge_fire',
        name: 'Fire Badge',
        description: 'Hot fire badge',
        previewUrl: '',
        price: 500,
        category: ShopCategory.badges,
      ),
      ShopItem(
        id: 'badge_diamond',
        name: 'Diamond Badge',
        description: 'Rare diamond badge',
        previewUrl: '',
        price: 1500,
        category: ShopCategory.badges,
        isLimited: true,
        limitedStock: 500,
      ),

      // ── Chat Bubbles ─────────────────────────────────────────────────────
      ShopItem(
        id: 'bubble_default',
        name: 'Default Bubble',
        description: 'Standard chat bubble',
        previewUrl: '',
        price: 0,
        category: ShopCategory.chatBubbles,
        isOwned: true,
      ),
      ShopItem(
        id: 'bubble_neon',
        name: 'Neon Bubble',
        description: 'Glowing neon chat bubble',
        previewUrl: '',
        price: 400,
        category: ShopCategory.chatBubbles,
      ),
      ShopItem(
        id: 'bubble_gradient',
        name: 'Gradient Bubble',
        description: 'Beautiful gradient chat bubble',
        previewUrl: '',
        price: 600,
        category: ShopCategory.chatBubbles,
        isNew: true,
      ),
      ShopItem(
        id: 'bubble_gold',
        name: 'Gold Bubble',
        description: 'Luxurious gold chat bubble',
        previewUrl: '',
        price: 1000,
        category: ShopCategory.chatBubbles,
        isPremium: true,
      ),

      // ── Room Themes ──────────────────────────────────────────────────────
      ShopItem(
        id: 'theme_default',
        name: 'Default Theme',
        description: 'Standard room theme',
        previewUrl: '',
        price: 0,
        category: ShopCategory.roomThemes,
        isOwned: true,
      ),
      ShopItem(
        id: 'theme_galaxy',
        name: 'Galaxy Theme',
        description: 'Cosmic galaxy room theme',
        previewUrl: '',
        price: 2000,
        category: ShopCategory.roomThemes,
        isPremium: true,
      ),
      ShopItem(
        id: 'theme_ocean',
        name: 'Ocean Theme',
        description: 'Deep ocean room theme',
        previewUrl: '',
        price: 1500,
        category: ShopCategory.roomThemes,
      ),
      ShopItem(
        id: 'theme_forest',
        name: 'Forest Theme',
        description: 'Enchanted forest room theme',
        previewUrl: '',
        price: 1200,
        category: ShopCategory.roomThemes,
      ),
      ShopItem(
        id: 'theme_neon',
        name: 'Neon City Theme',
        description: 'Cyberpunk neon city theme',
        previewUrl: '',
        price: 2500,
        category: ShopCategory.roomThemes,
        isPremium: true,
        isNew: true,
      ),

      // ── Stickers ─────────────────────────────────────────────────────────
      ShopItem(
        id: 'sticker_pack_basic',
        name: 'Basic Sticker Pack',
        description: '20 basic emoji stickers',
        previewUrl: '',
        price: 0,
        category: ShopCategory.stickers,
        isOwned: true,
      ),
      ShopItem(
        id: 'sticker_pack_love',
        name: 'Love Sticker Pack',
        description: '30 romantic love stickers',
        previewUrl: '',
        price: 300,
        category: ShopCategory.stickers,
      ),
      ShopItem(
        id: 'sticker_pack_gaming',
        name: 'Gaming Sticker Pack',
        description: '25 gaming-themed stickers',
        previewUrl: '',
        price: 400,
        category: ShopCategory.stickers,
      ),
      ShopItem(
        id: 'sticker_pack_premium',
        name: 'Premium Animated Pack',
        description: '15 premium animated stickers',
        previewUrl: '',
        price: 1000,
        category: ShopCategory.stickers,
        isPremium: true,
        isNew: true,
      ),
    ];
  }
}
