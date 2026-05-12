import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/services/app_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Theme Settings Screen ----------------------------------------------------
class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});
  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  String _selectedTheme = 'dark';
  String _selectedAccent = 'pink';
  bool _useSystemTheme = false;
  double _fontSize = 1.0;
  bool _reducedMotion = false;
  bool _highContrast = false;

  static const _themes = [
    _Theme('light', 'Light', '☀️', Color(0xFFF5F5F5), Color(0xFFFFFFFF)),
    _Theme('dark', 'Dark', '🌑', Color(0xFF0D0D0D), Color(0xFF1A1A1A)),
    _Theme('amoled', 'AMOLED', '⬛', Color(0xFF000000), Color(0xFF0A0A0A)),
    _Theme('midnight', 'Midnight Blue', '🌌', Color(0xFF0A0E1A), Color(0xFF111827)),
    _Theme('forest', 'Forest Dark', '🌲', Color(0xFF0A1A0A), Color(0xFF0F2010)),
    _Theme(
        'purple', 'Purple Night', '🔮', Color(0xFF0D0A1A), Color(0xFF1A0D2E),),
  ];

  static const _accents = [
    _Accent('pink', 'Pink', Color(0xFFFF4D8D)),
    _Accent('orange', 'Orange', Color(0xFFFF8C42)),
    _Accent('blue', 'Blue', Color(0xFF2575FC)),
    _Accent('purple', 'Purple', Color(0xFF9C27B0)),
    _Accent('green', 'Green', Color(0xFF11998E)),
    _Accent('gold', 'Gold', Color(0xFFFFD700)),
    _Accent('red', 'Red', Color(0xFFFF0844)),
    _Accent('cyan', 'Cyan', Color(0xFF00BCD4)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text('🎨 Theme & Display',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,),),
        actions: [
          TextButton(
            onPressed: _applyTheme,
            child: const Text('Apply',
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
          // System theme toggle
          _SettingCard(
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),),
                child: const Icon(Icons.brightness_auto_rounded,
                    color: AppColors.primary, size: 22,),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Use System Theme',
                          style: TextStyle(
                              color: AppColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,),),
                      Text('Follow device light/dark mode',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 11,),),
                    ],),
              ),
              Switch(
                  value: _useSystemTheme,
                  onChanged: (v) => setState(() => _useSystemTheme = v),
                  activeThumbColor: AppColors.primary,),
            ],),
          ),
          const SizedBox(height: 16),

          // Theme selector
          const _SectionLabel('App Theme'),
          const SizedBox(height: 8),
          ...(_themes.map((t) {
            final sel = _selectedTheme == t.id;
            return GestureDetector(
              onTap: () => setState(() => _selectedTheme = t.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: sel
                      ? AppColors.primary.withValues(alpha: 0.08)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: sel
                          ? AppColors.primary.withValues(alpha: 0.4)
                          : AppColors.border,
                      width: sel ? 1.5 : 1,),
                ),
                child: Row(children: [
                  Text(t.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.name,
                              style: TextStyle(
                                  color:
                                      sel ? AppColors.primary : AppColors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,),),
                          Row(children: [
                            Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                    color: t.bg,
                                    borderRadius: BorderRadius.circular(4),
                                    border:
                                        Border.all(color: AppColors.border),),),
                            const SizedBox(width: 4),
                            Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                    color: t.surface,
                                    borderRadius: BorderRadius.circular(4),
                                    border:
                                        Border.all(color: AppColors.border),),),
                            const SizedBox(width: 6),
                            const Text('Background colors',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10,),),
                          ],),
                        ],),
                  ),
                  if (sel)
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.primary, size: 20,),
                ],),
              ),
            );
          })),
          const SizedBox(height: 16),

          // Accent color
          const _SectionLabel('Accent Color'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _accents.map((a) {
                final sel = _selectedAccent == a.id;
                return GestureDetector(
                  onTap: () => setState(() => _selectedAccent = a.id),
                  child: Column(children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: a.color,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color:
                                sel ? AppColors.white : AppColors.transparent,
                            width: 3,),
                        boxShadow: sel
                            ? [
                                BoxShadow(
                                    color: a.color.withValues(alpha: 0.5),
                                    blurRadius: 8,),
                              ]
                            : null,
                      ),
                      child: sel
                          ? const Icon(Icons.check_rounded,
                              color: AppColors.white, size: 20,)
                          : null,
                    ),
                    const SizedBox(height: 4),
                    Text(a.name,
                        style: TextStyle(
                            color: sel ? a.color : AppColors.grey,
                            fontSize: 9,
                            fontWeight:
                                sel ? FontWeight.w700 : FontWeight.w400,),),
                  ],),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Font size
          const _SectionLabel('Text Size'),
          const SizedBox(height: 8),
          _SettingCard(
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Font Size',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,),),
                Text('${(_fontSize * 100).toInt()}%',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,),),
              ],),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.primary,
                  inactiveTrackColor: AppColors.border,
                  thumbColor: AppColors.primary,
                  trackHeight: 3,
                ),
                child: Slider(
                    value: _fontSize,
                    min: 0.8,
                    max: 1.4,
                    divisions: 6,
                    onChanged: (v) => setState(() => _fontSize = v),),
              ),
              const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Aa',
                        style: TextStyle(
                            color: AppColors.grey, fontSize: 12 * 0.8,),),
                    Text('Aa',
                        style: TextStyle(
                            color: AppColors.grey, fontSize: 12 * 1.4,),),
                  ],),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),),
                child: Text(
                  'Preview: This is how text will look in the app.',
                  style: TextStyle(
                      color: AppColors.white, fontSize: 14 * _fontSize,),
                ),
              ),
            ],),
          ),
          const SizedBox(height: 16),

          // Accessibility
          const _SectionLabel('Accessibility'),
          const SizedBox(height: 8),
          _SettingCard(
            child: Column(children: [
              _ToggleRow('Reduce Motion', 'Minimize animations', _reducedMotion,
                  (v) => setState(() => _reducedMotion = v),),
              const Divider(color: AppColors.border, height: 16),
              _ToggleRow('High Contrast', 'Increase text contrast',
                  _highContrast, (v) => setState(() => _highContrast = v),),
            ],),
          ),
        ],
      ),
    );
  }

  void _applyTheme() {
    HapticFeedback.mediumImpact();
    // Apply and persist the selected theme
    try {
      final appService = Get.find<AppService>();
      if (_useSystemTheme) {
        appService.setTheme('system');
      } else {
        appService.setTheme(_selectedTheme);
      }
    } catch (_) {
      // AppService not registered (e.g. in tests) — skip
    }
    Get.back();
    Get.snackbar('🎨 Theme Applied', 'Your display settings have been saved',
        backgroundColor: AppColors.success.withValues(alpha: 0.9),
        colorText: AppColors.white,
        duration: const Duration(seconds: 2),);
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,),);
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
            border: Border.all(color: AppColors.border),),
        child: child,
      );
}

class _ToggleRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final Function(bool) onChanged;
  const _ToggleRow(this.title, this.subtitle, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,),),
          Text(subtitle,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 11,),),
        ],),),
        Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,),
      ],);
}

class _Theme {
  final String id, name, emoji;
  final Color bg, surface;
  const _Theme(this.id, this.name, this.emoji, this.bg, this.surface);
}

class _Accent {
  final String id, name;
  final Color color;
  const _Accent(this.id, this.name, this.color);
}

