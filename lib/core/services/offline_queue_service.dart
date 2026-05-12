import 'dart:async';
import 'dart:convert';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../mock/mock_service.dart';

/// Persists failed Parse writes to Hive and replays on reconnect.
class OfflineQueueService extends GetxService {
  static const String _boxName = 'offline_queue';
  // Nullable so that callers can safely check before the async init completes.
  Box<dynamic>? _box;
  final RxInt pendingCount = 0.obs;
  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    if (_isMock) return;
    // Fire-and-forget; callers guard on _box != null before use.
    _openBox();
  }

  Future<void> _openBox() async {
    try {
      _box = Hive.isBoxOpen(_boxName)
          ? Hive.box<dynamic>(_boxName)
          : await Hive.openBox<dynamic>(_boxName);
      pendingCount.value = _box!.length;
    } catch (e) {
      debugPrint('[OfflineQueue] init error: $e');
    }
  }

  Future<void> enqueue({required String operation, required String collection, String? docId, Map<String,dynamic>? data}) async {
    if (_isMock) return;
    final box = _box;
    if (box == null) {
      debugPrint('[OfflineQueue] box not ready, dropping enqueue: $operation $collection');
      return;
    }
    final entry = jsonEncode({'operation':operation,'collection':collection,'docId':docId,'data':data,'enqueuedAt':DateTime.now().millisecondsSinceEpoch});
    try { await box.add(entry); pendingCount.value = box.length; }
    catch (e) { debugPrint('[OfflineQueue] enqueue error: $e'); }
  }

  Future<void> flush() async {
    if (_isMock) return;
    final box = _box;
    if (box == null || !box.isOpen || box.isEmpty) return;
    final keys = box.keys.toList();
    final processed = <dynamic>[];
    for (final key in keys) {
      final dynamic raw = box.get(key);
      if (raw == null || raw is! String) continue;
      try {
        final e = jsonDecode(raw) as Map<String,dynamic>;
        final op = e['operation'] as String;
        final col = e['collection'] as String;
        final docId = e['docId'] as String?;
        final data = e['data'] as Map<String,dynamic>?;
        switch (op) {
          case 'set':
          case 'update':
            if (docId != null && data != null) {
              final obj = ParseObject(col)..objectId = docId;
              data.forEach((k, v) => obj.set(k, v));
              await obj.save();
            }
            break;
          case 'add':
            if (data != null) {
              final obj = ParseObject(col);
              data.forEach((k, v) => obj.set(k, v));
              await obj.save();
            }
            break;
          case 'delete':
            if (docId != null) {
              final obj = ParseObject(col)..objectId = docId;
              await obj.delete();
            }
            break;
        }
        processed.add(key);
      } catch (e) { debugPrint('[OfflineQueue] replay error: $e'); }
    }
    final box = _box;
    if (box == null) return;
    for (final key in processed) {
      await box.delete(key);
    }
    pendingCount.value = box.length;
    if (processed.isNotEmpty) debugPrint('[OfflineQueue] flushed ${processed.length} ops');
  }

  Future<void> clear() async {
    if (_isMock) return;
    await _box?.clear();
    pendingCount.value = 0;
  }
}
