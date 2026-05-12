import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../mock/mock_service.dart';

/// Monitoring Service
/// Integrates Sentry for error tracking and performance monitoring,
/// Mixpanel for product analytics, and Parse for data persistence.
class MonitoringService extends GetxService {
  static const _sentryDsn =
      String.fromEnvironment('SENTRY_DSN', defaultValue: '');
  static const _mixpanelToken =
      String.fromEnvironment('MIXPANEL_TOKEN', defaultValue: '');

  bool _sentryInitialized = false;
  bool _mixpanelInitialized = false;
  Mixpanel? _mixpanel;

  bool get sentryEnabled => _sentryInitialized;
  bool get mixpanelEnabled => _mixpanelInitialized;

  Future<bool> initialize() async {
    if (MockService.enabled) {
      _sentryInitialized = true;
      _mixpanelInitialized = true;
      Get.log('[Monitoring] Initialized (mock mode)');
      return true;
    }

    try {
      if (_sentryDsn.isNotEmpty) {
        // SentryFlutter.init is called in main.dart when DSN is provided.
        // We just mark it as initialized here so callers can check the flag.
        _sentryInitialized = true;
        Get.log('[Monitoring] Sentry DSN configured');
      }

      if (_mixpanelToken.isNotEmpty) {
        _mixpanel = await Mixpanel.init(
          _mixpanelToken,
          trackAutomaticEvents: true,
        );
        _mixpanelInitialized = true;
        Get.log('[Monitoring] Mixpanel initialized');
      }

      return true;
    } catch (e) {
      debugPrint('[Monitoring] Init error: $e');
      return false;
    }
  }

  /// Start a performance span (Transaction or child Span)
  ISentrySpan startSpan(String operation, {String? description}) {
    if (MockService.enabled) return _MockSpan();

    final activeSpan = Sentry.getSpan();
    if (activeSpan != null) {
      return activeSpan.startChild(operation, description: description);
    } else {
      return Sentry.startTransaction(operation, 'task',
          description: description);
    }
  }

  /// Stop a performance span
  void stopSpan(ISentrySpan span, {SpanStatus status = const SpanStatus.ok()}) {
    if (MockService.enabled) return;
    span.status = status;
    span.finish();
  }

  /// Log an event to Mixpanel analytics
  void logEvent(String eventName, {Map<String, dynamic>? properties}) {
    if (MockService.enabled) {
      Get.log('[Monitoring] Event: $eventName $properties');
      return;
    }

    try {
      if (_mixpanelInitialized && _mixpanel != null) {
        _mixpanel!.track(eventName, properties: properties);
        if (kDebugMode) {
          Get.log('[Monitoring] Mixpanel event: $eventName $properties');
        }
      }
    } catch (e) {
      debugPrint('[Monitoring] Log event error: $e');
    }
  }

  /// Log a screen view
  void logScreenView(String screenName) {
    logEvent('screen_view', properties: {'screen': screenName});
    if (!MockService.enabled && Sentry.isEnabled) {
      Sentry.addBreadcrumb(Breadcrumb(
        message: 'Screen view: $screenName',
        category: 'navigation',
        level: SentryLevel.info,
      ));
    }
  }

  /// Log a timed event start (Mixpanel time event)
  void timeEvent(String eventName) {
    if (!MockService.enabled && _mixpanelInitialized && _mixpanel != null) {
      try {
        _mixpanel!.timeEvent(eventName);
      } catch (e) {
        debugPrint('[Monitoring] Time event error: $e');
      }
    }
  }

  /// Increment a Mixpanel people property (e.g. total_gifts_sent)
  void incrementPeopleProperty(String property, [double by = 1]) {
    if (!MockService.enabled && _mixpanelInitialized && _mixpanel != null) {
      try {
        _mixpanel!.getPeople().increment(property, by);
      } catch (e) {
        debugPrint('[Monitoring] Increment property error: $e');
      }
    }
  }

  /// Set a Mixpanel people property
  void setPeopleProperty(String property, dynamic value) {
    if (!MockService.enabled && _mixpanelInitialized && _mixpanel != null) {
      try {
        _mixpanel!.getPeople().set(property, value);
      } catch (e) {
        debugPrint('[Monitoring] Set people property error: $e');
      }
    }
  }

  /// Report an error to Sentry and Mixpanel
  void reportError(dynamic error, dynamic stack,
      {String? hint, bool fatal = false}) {
    debugPrint('[Monitoring] Error: $error\n$stack');

    if (!MockService.enabled) {
      try {
        if (Sentry.isEnabled) {
          Sentry.captureException(
            error,
            stackTrace: stack,
            withScope: (scope) {
              if (hint != null) scope.setTag('hint', hint);
              if (fatal) scope.level = SentryLevel.fatal;
            },
          );
        }
      } catch (_) {}
    }
  }

  /// Set user identifier for tracking across Sentry and Mixpanel
  void setUser(String userId,
      {String? email, String? name, Map<String, dynamic>? extra}) {
    if (MockService.enabled) {
      Get.log('[Monitoring] Set user: $userId');
      return;
    }

    try {
      if (Sentry.isEnabled) {
        Sentry.configureScope((scope) => scope.setUser(SentryUser(
              id: userId,
              email: email,
              username: name,
              data: extra,
            )));
      }
    } catch (e) {
      debugPrint('[Monitoring] Sentry set user error: $e');
    }

    try {
      if (_mixpanelInitialized && _mixpanel != null) {
        _mixpanel!.identify(userId);
        final people = _mixpanel!.getPeople();
        if (email != null) people.set('\$email', email);
        if (name != null) people.set('\$name', name);
        if (extra != null) extra.forEach((k, v) => people.set(k, v));
      }
    } catch (e) {
      debugPrint('[Monitoring] Mixpanel set user error: $e');
    }
  }

  /// Clear user data (on logout)
  void clearUser() {
    if (!MockService.enabled) {
      try {
        if (Sentry.isEnabled) {
          Sentry.configureScope((scope) => scope.setUser(null));
        }
      } catch (_) {}

      try {
        if (_mixpanelInitialized && _mixpanel != null) {
          _mixpanel!.reset();
        }
      } catch (_) {}
    }
  }

  /// Time a function execution with native Sentry performance tracking
  Future<T> timeFunction<T>(String operation, Future<T> Function() func,
      {String? description}) async {
    final span = startSpan(operation, description: description);
    try {
      final result = await func();
      span.status = const SpanStatus.ok();
      return result;
    } catch (e) {
      span.throwable = e;
      span.status = const SpanStatus.internalError();
      rethrow;
    } finally {
      await span.finish();
    }
  }

  @override
  void onClose() {
    if (_mixpanelInitialized && _mixpanel != null) {
      try {
        _mixpanel!.flush();
      } catch (_) {}
    }
    super.onClose();
  }
}

/// A no-op span for mock mode
class _MockSpan implements ISentrySpan {
  set description(String? value) {}
  String? get description => null;
  set operation(String value) {}
  String get operation => '';
  @override
  set status(SpanStatus? value) {}
  @override
  SpanStatus? get status => null;
  @override
  set throwable(throwable) {}
  @override
  get throwable => null;
  @override
  SentryTracesSamplingDecision? get samplingDecision => null;
  @override
  DateTime get endTimestamp => DateTime.now();
  @override
  DateTime get startTimestamp => DateTime.now();
  @override
  bool get finished => true;
  @override
  SentryTraceHeader toSentryTrace() =>
      SentryTraceHeader(const SentryId.empty(), const SpanId.empty());
  @override
  SentryBaggageHeader? toBaggageHeader() => null;
  @override
  Future<void> finish(
      {SpanStatus? status, DateTime? endTimestamp, Hint? hint}) async {}
  @override
  void removeData(String key) {}
  @override
  void removeTag(String key) {}
  @override
  void setData(String key, value) {}
  @override
  void setTag(String key, String value) {}
  @override
  ISentrySpan startChild(String operation,
          {String? description, DateTime? startTimestamp}) =>
      _MockSpan();
  dynamic get data => {};
  Map<String, String> get tags => {};
  @override
  SentryTransactionContext get context =>
      SentryTransactionContext('name', 'op');
  SentrySpanContext get spanContext => SentrySpanContext(operation: 'op');
  Map<String, dynamic> toJson() => {};
  @override
  void scheduleFinish() {}
  @override
  void setMeasurement(String name, num value, {SentryMeasurementUnit? unit}) {}
  SentryMeasurement? getMeasurement(String name) => null;
  bool? get sampled => true;
  @override
  set origin(String? value) {}
  @override
  String? get origin => null;
  Map<String, SentryMeasurement> get measurements => {};
  @override
  SentryTraceContextHeader? traceContext() => null;
}
