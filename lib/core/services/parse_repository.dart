// lib/core/services/parse_repository.dart
// Centralized Parse data layer with retry logic, caching, and offline support.
import "dart:async";
import "dart:io";
import "package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart";
import "package:flutter/foundation.dart";
import "package:get/get.dart";
import "../mock/mock_service.dart";

class ParseRepository extends GetxService {
  static ParseRepository get to => Get.find();

  bool get _isMock => MockService.enabled;

  // In-memory cache: className -> objectId -> data + expiry
  final Map<String, Map<String, _CacheEntry>> _cache = {};
  static const Duration _defaultTtl = Duration(minutes: 5);
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(seconds: 2);

  // ── Read with cache + retry ────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getDoc(
    String className,
    String objectId, {
    Duration ttl = _defaultTtl,
    bool forceRefresh = false,
  }) async {
    if (_isMock) return null;

    if (!forceRefresh) {
      final cached = _getFromCache(className, objectId);
      if (cached != null) return cached;
    }

    return _withRetry(() async {
      final query = QueryBuilder<ParseObject>(ParseObject(className))
        ..whereEqualTo('objectId', objectId);
      final response = await query.first();

      if (response == null) return null;

      final ParseObject obj = response;
      final data = {
        ...obj.toJson(),
        "objectId": obj.objectId,
      };
      _putInCache(className, objectId, data, ttl);
      return data;
    });
  }

  Future<List<Map<String, dynamic>>> getCollection(
    String className, {
    List<List<dynamic>> where = const [],
    Map<String, dynamic>? filters,
    String? orderBy,
    bool descending = false,
    int limit = 20,
    int skip = 0,
    int? offset, // Alias for skip
    Duration ttl = _defaultTtl,
  }) async {
    if (_isMock) return [];

    final int skipValue = offset ?? skip;

    return _withRetry(() async {
      var query = QueryBuilder<ParseObject>(ParseObject(className));

      // Handle Map-based filters
      if (filters != null) {
        filters.forEach((key, value) {
          query.whereEqualTo(key, value);
        });
      }

      // Handle List-based where clauses
      for (final w in where) {
        if (w.length == 3) {
          final field = w[0] as String;
          final operator = w[1] as String?;
          final value = w[2];

          if (operator == null || operator == '==') {
            query.whereEqualTo(field, value);
          } else if (operator == 'arrayContains') {
            query.whereArrayContainsAll(field, [value]);
          } else if (operator == 'contains') {
            query.whereContains(field, value as String);
          } else if (operator == '<') {
            query.whereLessThan(field, value);
          } else if (operator == '<=') {
            query.whereLessThanOrEqualTo(field, value);
          } else if (operator == '>') {
            query.whereGreaterThan(field, value);
          } else if (operator == '>=') {
            query.whereGreaterThanOrEqualsTo(field, value);
          } else if (operator == '!=') {
            query.whereNotEqualTo(field, value);
          }
        }
      }

      if (orderBy != null) {
        if (descending) {
          query.orderByDescending(orderBy);
        } else {
          query.orderByAscending(orderBy);
        }
      }

      query.setLimit(limit);
      query.setAmountToSkip(skipValue);

      final results = await query.find();
      return results.map((obj) {
        final parseObj = obj;
        return {
          ...parseObj.toJson(),
          "objectId": parseObj.objectId,
        };
      }).toList();
    });
  }

  // --- Aliases for compatibility ---
  Future<Map<String, dynamic>?> getById(String className, String objectId) =>
      getDoc(className, objectId);
  Future<void> update(
          String className, String objectId, Map<String, dynamic> data) =>
      updateDoc(className, objectId, data);
  Future<void> delete(String className, String objectId) =>
      deleteDoc(className, objectId);

  // ── Write with retry ──────────────────────────────────────────────────────

  Future<String?> addDoc(
    String className,
    Map<String, dynamic> data,
  ) async {
    if (_isMock) return "mock_${DateTime.now().millisecondsSinceEpoch}";

    return _withRetry(() async {
      final parseObject = ParseObject(className);

      for (final entry in data.entries) {
        parseObject.set(entry.key, entry.value);
      }

      final response = await parseObject.save();

      if (response.success == false || response.result == null) return null;

      return (response.result as ParseObject).objectId;
    });
  }

  Future<String?> uploadFile(dynamic fileSource, {String? name}) async {
    if (_isMock) return "https://picsum.photos/400/700";

    return _withRetry(() async {
      ParseFile parseFile;
      if (fileSource is String) {
        parseFile = ParseFile(File(fileSource), name: name);
      } else if (fileSource is File) {
        parseFile = ParseFile(fileSource, name: name);
      } else {
        throw Exception(
            "Unsupported file source type: ${fileSource.runtimeType}");
      }

      final response = await parseFile.save();
      if (response.success == true && response.result != null) {
        return (response.result as ParseFile).url;
      }
      return null;
    });
  }

  Future<void> setDoc(
    String className,
    String objectId,
    Map<String, dynamic> data, {
    bool merge = true,
  }) async {
    if (_isMock) return;
    _invalidateCache(className, objectId);

    await _withRetry(() async {
      final parseObject = ParseObject(className)..objectId = objectId;

      if (!merge) {
        // For non-merge (replace), we need to delete all existing fields first
        final query = QueryBuilder<ParseObject>(ParseObject(className))
          ..whereEqualTo('objectId', objectId);
        final response = await query.first();

        if (response != null) {
          await response.delete();
        }
      }

      for (final entry in data.entries) {
        parseObject.set(entry.key, entry.value);
      }

      await parseObject.save();
    });
  }

  Future<void> updateDoc(
    String className,
    String objectId,
    Map<String, dynamic> data,
  ) async {
    if (_isMock) return;
    _invalidateCache(className, objectId);

    await _withRetry(() async {
      final parseObject = ParseObject(className)..objectId = objectId;

      for (final entry in data.entries) {
        parseObject.set(entry.key, entry.value);
      }

      await parseObject.save();
    });
  }

  Future<void> deleteDoc(String className, String objectId) async {
    if (_isMock) return;
    _invalidateCache(className, objectId);

    await _withRetry(() async {
      final parseObject = ParseObject(className)..objectId = objectId;
      await parseObject.delete();
    });
  }

  Future<void> increment(
    String className,
    String objectId,
    String field,
    num amount,
  ) async {
    if (_isMock) return;
    _invalidateCache(className, objectId);

    await _withRetry(() async {
      final parseObject = ParseObject(className)..objectId = objectId;
      parseObject.setIncrement(field, amount);
      await parseObject.save();
    });
  }

  Future<ParseUser?> getCurrentUser() async =>
      await ParseUser.currentUser() as ParseUser?;

  /// Call Parse Cloud Code function
  Future<dynamic> callFunction(String name,
      {Map<String, dynamic>? params}) async {
    if (_isMock) return null;
    return _withRetry(() async {
      final response =
          await ParseCloudFunction(name).execute(parameters: params);
      if (response.success && response.result != null) {
        return response.result;
      } else {
        throw Exception(response.error?.message ?? "Cloud Function $name failed");
      }
    });
  }

  Future<String?> create(String className, Map<String, dynamic> data) =>
      addDoc(className, data);

  Future<void> createWithId(
          String className, String objectId, Map<String, dynamic> data) =>
      setDoc(className, objectId, data, merge: false);

  // ── Real-time streams ─────────────────────────────────────────────────────
  // Parse live queries support with subscription

  Stream<Map<String, dynamic>?> docStream(
    String className,
    String objectId,
  ) {
    if (_isMock) return const Stream.empty();

    late StreamController<Map<String, dynamic>?> controller;
    controller = StreamController<Map<String, dynamic>?>(
      onCancel: () {
        if (!controller.isClosed) controller.close();
      },
    );

    () async {
      try {
        final query = QueryBuilder<ParseObject>(ParseObject(className))
          ..whereEqualTo('objectId', objectId);
        final LiveQuery liveQuery = LiveQuery();
        final subscription = await liveQuery.client.subscribe(query);

        subscription.on(LiveQueryEvent.update, (message) {
          if (controller.isClosed) return;
          final result = message as ParseObject;
          controller.add({
            ...result.toJson(),
            "objectId": result.objectId,
          });
        });

        subscription.on(LiveQueryEvent.delete, (message) {
          if (controller.isClosed) return;
          controller.add(null);
        });

        subscription.on(LiveQueryEvent.error, (error) {
          if (controller.isClosed) return;
          controller.addError(error);
        });
      } catch (e) {
        if (!controller.isClosed) controller.addError(e);
      }
    }();

    return controller.stream;
  }

  Stream<List<Map<String, dynamic>>> collectionStream(
    String className, {
    List<List<dynamic>> where = const [],
    Map<String, dynamic>? filters,
    String? orderBy,
    bool descending = false,
    int limit = 50,
  }) {
    if (_isMock) return const Stream.empty();

    late StreamController<List<Map<String, dynamic>>> controller;
    controller = StreamController<List<Map<String, dynamic>>>(
      onCancel: () {
        if (!controller.isClosed) controller.close();
      },
    );

    () async {
      try {
        var query = QueryBuilder<ParseObject>(ParseObject(className));

        // Handle Map-based filters
        if (filters != null) {
          filters.forEach((key, value) {
            query.whereEqualTo(key, value);
          });
        }

        for (final w in where) {
          if (w.length == 3) {
            final field = w[0] as String;
            final operator = w[1] as String?;
            final value = w[2];

            if (operator == null || operator == '==') {
              query.whereEqualTo(field, value);
            } else if (operator == 'arrayContains') {
              query.whereArrayContainsAll(field, [value]);
            } else if (operator == 'contains') {
              query.whereContains(field, value as String);
            } else if (operator == '<') {
              query.whereLessThan(field, value);
            } else if (operator == '<=') {
              query.whereLessThanOrEqualTo(field, value);
            } else if (operator == '>') {
              query.whereGreaterThan(field, value);
            } else if (operator == '>=') {
              query.whereGreaterThanOrEqualsTo(field, value);
            } else if (operator == '!=') {
              query.whereNotEqualTo(field, value);
            }
          }
        }

        if (orderBy != null) {
          if (descending) {
            query.orderByDescending(orderBy);
          } else {
            query.orderByAscending(orderBy);
          }
        }
        query.setLimit(limit);
        final LiveQuery liveQuery = LiveQuery();
        final subscription = await liveQuery.client.subscribe(query);

        subscription.on(LiveQueryEvent.update, (message) {
          if (!controller.isClosed) _emitCollectionSnapshot(query, controller);
        });

        subscription.on(LiveQueryEvent.create, (message) {
          if (!controller.isClosed) _emitCollectionSnapshot(query, controller);
        });

        subscription.on(LiveQueryEvent.delete, (message) {
          if (!controller.isClosed) _emitCollectionSnapshot(query, controller);
        });

        subscription.on(LiveQueryEvent.error, (error) {
          if (!controller.isClosed) controller.addError(error);
        });

        // Emit initial state
        if (!controller.isClosed) _emitCollectionSnapshot(query, controller);
      } catch (e) {
        if (!controller.isClosed) controller.addError(e);
      }
    }();

    return controller.stream;
  }

  Future<void> _emitCollectionSnapshot(
    QueryBuilder<ParseObject> query,
    StreamController<List<Map<String, dynamic>>> controller,
  ) async {
    try {
      final response = await query.find();
      if (response.isEmpty) {
        controller.add([]);
        return;
      }

      final data = response.map((obj) {
        final parseObj = obj;
        return {
          ...parseObj.toJson(),
          "objectId": parseObj.objectId,
        };
      }).toList();
      controller.add(data);
    } catch (e) {
      controller.addError(e);
    }
  }

  // ── Batch operations ──────────────────────────────────────────────────────
  // Parse SDK doesn't have native batch operations, so we do sequential saves

  Future<void> saveAll(
    List<ParseObject> objects,
  ) async {
    if (_isMock || objects.isEmpty) return;

    return _withRetry(() async {
      for (final obj in objects) {
        await obj.save();
      }
    });
  }

  Future<void> deleteAll(
    List<ParseObject> objects,
  ) async {
    if (_isMock || objects.isEmpty) return;

    return _withRetry(() async {
      for (final obj in objects) {
        await obj.delete();
      }
    });
  }

  // Legacy batch API for compatibility
  // Legacy batch API (Simulated)
  Future<void> runBatch(
    void Function(List<ParseObject> batch) operations,
  ) async {
    if (_isMock) return;

    final List<ParseObject> batch = [];
    operations(batch);

    if (batch.isNotEmpty) {
      await saveAll(batch);
    }
  }

  // Transaction simulation (Not natively supported, just sequential)
  Future<T> runTransaction<T>(
    Future<T> Function(ParseRepository repo) operations,
  ) async {
    if (_isMock) return Future.error("Mock mode");
    return await operations(this);
  }

  // ── Cache helpers ─────────────────────────────────────────────────────────

  Map<String, dynamic>? _getFromCache(String className, String objectId) {
    final entry = _cache[className]?[objectId];
    if (entry == null) return null;
    if (DateTime.now().isAfter(entry.expiry)) {
      _cache[className]?.remove(objectId);
      return null;
    }
    return entry.data;
  }

  void _putInCache(
    String className,
    String objectId,
    Map<String, dynamic> data,
    Duration ttl,
  ) {
    _cache[className] ??= {};
    _cache[className]![objectId] = _CacheEntry(
      data: data,
      expiry: DateTime.now().add(ttl),
    );
  }

  void _invalidateCache(String className, String objectId) {
    _cache[className]?.remove(objectId);
  }

  void invalidateCollection(String className) {
    _cache.remove(className);
  }

  void clearAllCache() => _cache.clear();

  // ── Retry logic ───────────────────────────────────────────────────────────

  Future<T> _withRetry<T>(
    Future<T> Function() operation, {
    int maxRetries = _maxRetries,
  }) async {
    int attempt = 0;
    while (true) {
      try {
        return await operation();
      } catch (e) {
        attempt++;
        if (attempt >= maxRetries) {
          debugPrint("[ParseRepository] Error after $attempt attempts: $e");
          rethrow;
        }
        final delay = _retryDelay * attempt;
        final errorCode = (e is ParseError) ? e.code.toString() : e.toString();
        debugPrint(
            "[ParseRepository] Retry $attempt/$maxRetries after ${delay.inSeconds}s: $errorCode");
        await Future.delayed(delay);
      }
    }
  }
}

// Helper classes for batch and transaction operations

class _CacheEntry {
  final Map<String, dynamic> data;
  final DateTime expiry;
  _CacheEntry({required this.data, required this.expiry});
}
