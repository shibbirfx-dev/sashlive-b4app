import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../mock/mock_data.dart';
import '../mock/mock_service.dart';
import '../models/gift_model.dart';
import 'parse_repository.dart';

/// GiftCatalogService — loads the gift catalog from Parse (production)
/// or from MockData (development).
///
/// Parse class: gifts
/// The catalog is cached in memory and refreshed on demand.
class GiftCatalogService extends GetxService {
  static GiftCatalogService get to => Get.find();
  ParseRepository get _parseRepo => ParseRepository.to;

  final RxList<GiftModel> gifts = <GiftModel>[].obs;
  final RxBool isLoading = false.obs;

  StreamSubscription? _catalogSub;

  @override
  void onInit() {
    super.onInit();
    loadCatalog();
  }

  @override
  void onClose() {
    _catalogSub?.cancel();
    super.onClose();
  }

  /// Load the gift catalog. In mock mode returns the static MockData list.
  /// In production, fetches from Parse and starts a real-time listener.
  Future<void> loadCatalog() async {
    if (MockService.enabled) {
      gifts.value = MockData.gifts;
      return;
    }

    isLoading.value = true;
    try {
      // Initial fetch
      final docs = await _parseRepo.getCollection('gifts', orderBy: 'sortOrder');

      if (docs.isEmpty) {
        // Parse catalog not seeded yet — seed it from MockData defaults
        await _seedCatalog();
        gifts.value = MockData.gifts;
      } else {
        gifts.value = docs
            .map((d) => GiftModel.fromMap({...d, 'id': d['objectId']}))
            .toList();
      }

      // Real-time listener for catalog updates (e.g. admin adds new gifts)
      _startRealtimeListener();
    } catch (e) {
      debugPrint('[GiftCatalogService] loadCatalog error: $e');
      // Fallback to static defaults on error
      gifts.value = MockData.gifts;
    } finally {
      isLoading.value = false;
    }
  }

  /// Start a real-time listener so new gifts added by admins appear instantly.
  void _startRealtimeListener() {
    _catalogSub?.cancel();
    _catalogSub =
        _parseRepo.collectionStream('gifts', orderBy: 'sortOrder').listen((docs) {
      gifts.value = docs
          .map((d) => GiftModel.fromMap({...d, 'id': d['objectId']}))
          .toList();
    }, onError: (e) => debugPrint('[GiftCatalogService] stream error: $e'));
  }

  /// Seed the Parse gifts class from the default MockData catalog.
  /// Called once when the class is empty (first-time setup).
  Future<void> _seedCatalog() async {
    try {
      for (final gift in MockData.gifts) {
        await _parseRepo.create('gifts', gift.toMap());
      }
      debugPrint(
          '[GiftCatalogService] Catalog seeded with ${MockData.gifts.length} gifts');
    } catch (e) {
      debugPrint('[GiftCatalogService] _seedCatalog error: $e');
    }
  }

  /// Get gifts filtered by category.
  List<GiftModel> getByCategory(GiftCategory category) =>
      gifts.where((g) => g.category == category).toList();

  /// Get a single gift by ID.
  GiftModel? getById(String id) => gifts.firstWhereOrNull((g) => g.id == id);
}
