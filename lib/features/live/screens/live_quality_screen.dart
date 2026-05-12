import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Live Stream Quality Settings Screen -------------------------------------
class LiveQualityScreen extends StatefulWidget {
  const LiveQualityScreen({super.key});
  @override
  State<LiveQualityScreen> createState() => _LiveQualityScreenState();
}

class _LiveQualityScreenState extends State<LiveQualityScreen> {
  String _videoQuality = 'hd';
  String _frameRate = '30';
  bool _hardwareAcceleration = true;
  bool _noiseCancellation = true;
  bool _echoCancellation = true;
  bool _autoAdjust = true;
  String _networkMode = 'auto';
  bool _lowLatency = false;

  static const _qualities = [
    _Quality('sd', '480p SD', '480 × 854', '1 Mbps', 'Low data usage'),
    _Quality('hd', '720p HD', '720 × 1280', '2.5 Mbps', 'Recommended'),
    _Quality('fhd', '1080p FHD', '1080 × 1920', '5 Mbps', 'High quality'),
    _Quality('uhd', '4K UHD', '2160 × 3840', '15 Mbps', 'VIP only'),
  ];

  static const _frameRates = ['24', '30', '60'];
  static const _networkModes = [
    {'id': 'auto', 'label': 'Auto', 'desc': 'Adjusts based on connection'},
    {'id': 'wifi', 'label': 'Wi-Fi Only', 'desc': 'Best quality on Wi-Fi'},
    {'id': 'mobile', 'label': 'Mobile Data', 'desc': 'Optimized for mobile'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          tooltip: 'Back',
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          '?? Stream Quality',
          style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',),
        ),
        actions: [
          TextButton(
            onPressed: _saveSettings,
            child: const Text('Save',
                style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,),),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Network status
          _NetworkStatusCard(),
          const SizedBox(height: 16),

          // Auto adjust toggle
          _SettingCard(
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.auto_fix_high_rounded,
                    color: AppColors.primary, size: 22,),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Auto Quality Adjustment',
                        style: TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,),),
                    Text('Automatically adjusts quality based on network',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 11,),),
                  ],
                ),
              ),
              Switch(
                value: _autoAdjust,
                onChanged: (v) => setState(() => _autoAdjust = v),
                activeThumbColor: AppColors.primary,
              ),
            ],),
          ),
          const SizedBox(height: 16),

          // Video quality
          const _SectionTitle('Video Quality'),
          const SizedBox(height: 8),
          ...(_qualities.map((q) {
            final isSelected = _videoQuality == q.id;
            final isLocked = q.id == 'uhd';
            return GestureDetector(
              onTap: isLocked
                  ? () => Get.snackbar(
                      'VIP Required', '4K streaming requires VIP membership',
                      backgroundColor: AppColors.warning,
                      colorText: Colors.white,)
                  : () => setState(() => _videoQuality = q.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.08)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.4)
                        : AppColors.border,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        q.label.split(' ').first,
                        style: TextStyle(
                            color:
                                isSelected ? AppColors.primary : AppColors.grey,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Text(q.label,
                              style: TextStyle(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,),),
                          if (q.desc == 'Recommended') ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2,),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.success.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text('Recommended',
                                  style: TextStyle(
                                      color: AppColors.success,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,),),
                            ),
                          ],
                          if (isLocked) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2,),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.coinGold.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text('VIP',
                                  style: TextStyle(
                                      color: AppColors.coinGold,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,),),
                            ),
                          ],
                        ],),
                        Text('${q.resolution} · ${q.bitrate}',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11,),),
                      ],
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.primary, size: 20,)
                  else if (isLocked)
                    const Icon(Icons.lock_rounded,
                        color: AppColors.grey, size: 18,),
                ],),
              ),
            );
          })),
          const SizedBox(height: 16),

          // Frame rate
          const _SectionTitle('Frame Rate'),
          const SizedBox(height: 8),
          Row(
              children: _frameRates.map((fps) {
            final sel = _frameRate == fps;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _frameRate = fps),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: sel ? AppColors.primaryGradient : null,
                    color: sel ? null : AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: sel ? Colors.transparent : AppColors.border,),
                  ),
                  child: Column(children: [
                    Text(fps,
                        style: TextStyle(
                            color: sel ? Colors.white : AppColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Poppins',),),
                    Text('FPS',
                        style: TextStyle(
                            color:
                                sel ? Colors.white70 : AppColors.textSecondary,
                            fontSize: 11,),),
                  ],),
                ),
              ),
            );
          }).toList(),),
          const SizedBox(height: 16),

          // Audio settings
          const _SectionTitle('Audio Settings'),
          const SizedBox(height: 8),
          _SettingCard(
            child: Column(children: [
              _ToggleRow(
                icon: Icons.noise_control_off_rounded,
                title: 'Noise Cancellation',
                subtitle: 'Remove background noise',
                value: _noiseCancellation,
                onChanged: (v) => setState(() => _noiseCancellation = v),
              ),
              const Divider(color: AppColors.border, height: 16),
              _ToggleRow(
                icon: Icons.hearing_rounded,
                title: 'Echo Cancellation',
                subtitle: 'Prevent audio echo',
                value: _echoCancellation,
                onChanged: (v) => setState(() => _echoCancellation = v),
              ),
            ],),
          ),
          const SizedBox(height: 16),

          // Advanced
          const _SectionTitle('Advanced'),
          const SizedBox(height: 8),
          _SettingCard(
            child: Column(children: [
              _ToggleRow(
                icon: Icons.memory_rounded,
                title: 'Hardware Acceleration',
                subtitle: 'Use GPU for better performance',
                value: _hardwareAcceleration,
                onChanged: (v) => setState(() => _hardwareAcceleration = v),
              ),
              const Divider(color: AppColors.border, height: 16),
              _ToggleRow(
                icon: Icons.speed_rounded,
                title: 'Low Latency Mode',
                subtitle: 'Reduce delay (uses more data)',
                value: _lowLatency,
                onChanged: (v) => setState(() => _lowLatency = v),
              ),
            ],),
          ),
          const SizedBox(height: 16),

          // Network mode
          const _SectionTitle('Network Mode'),
          const SizedBox(height: 8),
          ..._networkModes.map((mode) {
            final sel = _networkMode == mode['id'];
            return GestureDetector(
              onTap: () => setState(() => _networkMode = mode['id']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: sel
                      ? AppColors.primary.withValues(alpha: 0.08)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: sel
                        ? AppColors.primary.withValues(alpha: 0.4)
                        : AppColors.border,
                  ),
                ),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mode['label']!,
                            style: TextStyle(
                                color:
                                    sel ? AppColors.primary : AppColors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,),),
                        Text(mode['desc']!,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11,),),
                      ],
                    ),
                  ),
                  if (sel)
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.primary, size: 20,),
                ],),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _saveSettings() {
    HapticFeedback.mediumImpact();
    Get.back();
    Get.snackbar(
      '? Settings Saved',
      'Stream quality settings have been updated',
      backgroundColor: AppColors.success.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }
}

class _NetworkStatusCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.wifi_rounded, color: AppColors.success, size: 22),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Network: Excellent',
                  style: TextStyle(
                      color: AppColors.success,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,),),
              Text('Wi-Fi · 85 Mbps · Low latency',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 11),),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text('Good',
              style: TextStyle(
                  color: AppColors.success,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,),),
        ),
      ],),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w700,),);
}

class _SettingCard extends StatelessWidget {
  final Widget child;
  const _SettingCard({required this.child});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      );
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Function(bool) onChanged;
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, color: AppColors.grey, size: 20),
      const SizedBox(width: 10),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,),),
          Text(subtitle,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 11,),),
        ],),
      ),
      Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
      ),
    ],);
  }
}

class _Quality {
  final String id;
  final String label;
  final String resolution;
  final String bitrate;
  final String desc;
  const _Quality(this.id, this.label, this.resolution, this.bitrate, this.desc);
}

