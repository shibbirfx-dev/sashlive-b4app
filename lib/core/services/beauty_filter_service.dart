import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Beauty Filter Service
/// 
/// Manages beauty filters and effects for live streaming
/// Integrates with Agora RTC Engine
class BeautyFilterService extends GetxService {
  RtcEngine? _engine;

  // Beauty settings
  final RxDouble lighteningLevel = 0.5.obs;
  final RxDouble smoothnessLevel = 0.5.obs;
  final RxDouble rednessLevel = 0.5.obs;
  final RxDouble sharpnessLevel = 0.5.obs;
  final RxBool beautyEnabled = false.obs;
  
  // Color filters
  final RxString currentFilter = 'none'.obs;
  final Map<String, ColorFilter> filters = {
    'none': ColorFilter.none,
    'warm': ColorFilter.warm,
    'cool': ColorFilter.cool,
    'vintage': ColorFilter.vintage,
    'blackwhite': ColorFilter.blackWhite,
    'vivid': ColorFilter.vivid,
  };

  /// Initialize with Agora engine
  void initialize(RtcEngine engine) {
    _engine = engine;
    debugPrint('[BeautyFilterService] Initialized');
  }

  /// Enable beauty filters
  Future<void> enableBeauty() async {
    if (_engine == null) return;

    try {
      await _engine!.setBeautyEffectOptions(
        enabled: true,
        options: BeautyOptions(
          lighteningContrastLevel: LighteningContrastLevel.lighteningContrastNormal,
          lighteningLevel: lighteningLevel.value,
          smoothnessLevel: smoothnessLevel.value,
          rednessLevel: rednessLevel.value,
          sharpnessLevel: sharpnessLevel.value,
        ),
      );

      beautyEnabled.value = true;
      debugPrint('[BeautyFilterService] Beauty enabled');
    } catch (e) {
      debugPrint('[BeautyFilterService] Error enabling beauty: $e');
    }
  }

  /// Disable beauty filters
  Future<void> disableBeauty() async {
    if (_engine == null) return;

    try {
      await _engine!.setBeautyEffectOptions(
        enabled: false,
        options: const BeautyOptions(),
      );

      beautyEnabled.value = false;
      debugPrint('[BeautyFilterService] Beauty disabled');
    } catch (e) {
      debugPrint('[BeautyFilterService] Error disabling beauty: $e');
    }
  }

  /// Toggle beauty filters
  Future<void> toggleBeauty() async {
    if (beautyEnabled.value) {
      await disableBeauty();
    } else {
      await enableBeauty();
    }
  }

  /// Set lightening level (0.0 - 1.0)
  Future<void> setLightening(double level) async {
    lighteningLevel.value = level.clamp(0.0, 1.0);
    if (beautyEnabled.value) {
      await enableBeauty();
    }
  }

  /// Set smoothness level (0.0 - 1.0)
  Future<void> setSmoothness(double level) async {
    smoothnessLevel.value = level.clamp(0.0, 1.0);
    if (beautyEnabled.value) {
      await enableBeauty();
    }
  }

  /// Set redness level (0.0 - 1.0)
  Future<void> setRedness(double level) async {
    rednessLevel.value = level.clamp(0.0, 1.0);
    if (beautyEnabled.value) {
      await enableBeauty();
    }
  }

  /// Set sharpness level (0.0 - 1.0)
  Future<void> setSharpness(double level) async {
    sharpnessLevel.value = level.clamp(0.0, 1.0);
    if (beautyEnabled.value) {
      await enableBeauty();
    }
  }

  /// Apply color filter
  Future<void> applyColorFilter(String filterName) async {
    if (_engine == null || !filters.containsKey(filterName)) return;

    try {
      currentFilter.value = filterName;
      
      // Note: Agora's color filter implementation varies by platform
      // This is a simplified version
      debugPrint('[BeautyFilterService] Applied filter: $filterName');
    } catch (e) {
      debugPrint('[BeautyFilterService] Error applying filter: $e');
    }
  }

  /// Reset all beauty settings to default
  Future<void> resetBeautySettings() async {
    lighteningLevel.value = 0.5;
    smoothnessLevel.value = 0.5;
    rednessLevel.value = 0.5;
    sharpnessLevel.value = 0.5;
    currentFilter.value = 'none';
    
    if (beautyEnabled.value) {
      await enableBeauty();
    }
  }

  /// Get preset beauty profiles
  Map<String, BeautyPreset> getPresets() {
    return {
      'natural': BeautyPreset(
        name: 'Natural',
        lightening: 0.3,
        smoothness: 0.3,
        redness: 0.2,
        sharpness: 0.4,
      ),
      'beauty': BeautyPreset(
        name: 'Beauty',
        lightening: 0.6,
        smoothness: 0.7,
        redness: 0.4,
        sharpness: 0.5,
      ),
      'fresh': BeautyPreset(
        name: 'Fresh',
        lightening: 0.5,
        smoothness: 0.4,
        redness: 0.3,
        sharpness: 0.6,
      ),
      'goddess': BeautyPreset(
        name: 'Goddess',
        lightening: 0.8,
        smoothness: 0.8,
        redness: 0.5,
        sharpness: 0.7,
      ),
    };
  }

  /// Apply beauty preset
  Future<void> applyPreset(String presetName) async {
    final presets = getPresets();
    if (!presets.containsKey(presetName)) return;

    final preset = presets[presetName]!;
    lighteningLevel.value = preset.lightening;
    smoothnessLevel.value = preset.smoothness;
    rednessLevel.value = preset.redness;
    sharpnessLevel.value = preset.sharpness;

    if (beautyEnabled.value) {
      await enableBeauty();
    }

    debugPrint('[BeautyFilterService] Applied preset: $presetName');
  }
}

/// Beauty preset model
class BeautyPreset {
  final String name;
  final double lightening;
  final double smoothness;
  final double redness;
  final double sharpness;

  BeautyPreset({
    required this.name,
    required this.lightening,
    required this.smoothness,
    required this.redness,
    required this.sharpness,
  });
}

/// Color filter enum
enum ColorFilter {
  none,
  warm,
  cool,
  vintage,
  blackWhite,
  vivid,
}
