import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Live Translation / Subtitle Screen --------------------------------------
// Real-time translation overlay for live streams
class LiveTranslationScreen extends StatefulWidget {
  const LiveTranslationScreen({super.key});
  @override
  State<LiveTranslationScreen> createState() => _LiveTranslationScreenState();
}

class _LiveTranslationScreenState extends State<LiveTranslationScreen> {
  bool _translationEnabled = false;
  String _sourceLanguage = 'Auto Detect';
  String _targetLanguage = 'English';
  bool _showSubtitles = true;
  double _subtitleSize = 14.0;
  String _subtitlePosition = 'bottom';
  bool _showOriginal = false;

  static const _languages = [
    'Auto Detect',
    'English',
    'Chinese',
    'Spanish',
    'Arabic',
    'Portuguese',
    'French',
    'Japanese',
    'Korean',
    'Indonesian',
    'Thai',
    'Vietnamese',
    'Turkish',
    'Russian',
    'German',
    'Italian',
    'Hindi',
    'Malay',
    'Filipino',
    'Dutch',
  ];

  static const _mockSubtitles = [
    'Hello everyone! Welcome to my stream!',
    'Today we\'re going to have a lot of fun together.',
    'Thank you so much for all the gifts! ??',
    'Let\'s do a PK battle next!',
    'I love all of you so much! ??',
  ];

  int _currentSubtitle = 0;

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
          '?? Live Translation',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Preview
          _SubtitlePreview(
            enabled: _translationEnabled,
            subtitle: _mockSubtitles[_currentSubtitle],
            targetLanguage: _targetLanguage,
            fontSize: _subtitleSize,
            position: _subtitlePosition,
            showOriginal: _showOriginal,
            onNext: () => setState(() => _currentSubtitle =
                (_currentSubtitle + 1) % _mockSubtitles.length,),
          ),
          const SizedBox(height: 16),

          // Master toggle
          _SettingCard(
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.translate_rounded,
                    color: AppColors.primary, size: 22,),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Enable Translation',
                        style: TextStyle(
                            color: AppColors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,),),
                    Text('Auto-translate stream audio to text',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12,),),
                  ],
                ),
              ),
              Switch(
                value: _translationEnabled,
                onChanged: (v) => setState(() => _translationEnabled = v),
                activeThumbColor: AppColors.primary,
              ),
            ],),
          ),
          const SizedBox(height: 12),

          if (_translationEnabled) ...[
            // Source language
            const _SectionTitle('Source Language'),
            const SizedBox(height: 8),
            _LanguagePicker(
              label: 'Detect from',
              selected: _sourceLanguage,
              languages: _languages,
              onSelect: (l) => setState(() => _sourceLanguage = l),
            ),
            const SizedBox(height: 12),

            // Target language
            const _SectionTitle('Translate to'),
            const SizedBox(height: 8),
            _LanguagePicker(
              label: 'Translate to',
              selected: _targetLanguage,
              languages: _languages.where((l) => l != 'Auto Detect').toList(),
              onSelect: (l) => setState(() => _targetLanguage = l),
            ),
            const SizedBox(height: 16),

            // Subtitle settings
            _SettingCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Subtitle Settings',
                      style: TextStyle(
                          color: AppColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,),),
                  const SizedBox(height: 14),
                  // Show subtitles
                  Row(children: [
                    const Expanded(
                      child: Text('Show Subtitles',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13,),),
                    ),
                    Switch(
                      value: _showSubtitles,
                      onChanged: (v) => setState(() => _showSubtitles = v),
                      activeThumbColor: AppColors.primary,
                    ),
                  ],),
                  // Show original
                  Row(children: [
                    const Expanded(
                      child: Text('Show Original Text',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13,),),
                    ),
                    Switch(
                      value: _showOriginal,
                      onChanged: (v) => setState(() => _showOriginal = v),
                      activeThumbColor: AppColors.primary,
                    ),
                  ],),
                  const SizedBox(height: 8),
                  // Font size
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Font Size',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13,),),
                      Text('${_subtitleSize.toInt()}px',
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,),),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.border,
                      thumbColor: AppColors.primary,
                      trackHeight: 3,
                    ),
                    child: Slider(
                      value: _subtitleSize,
                      min: 10,
                      max: 24,
                      divisions: 14,
                      onChanged: (v) => setState(() => _subtitleSize = v),
                    ),
                  ),
                  // Position
                  const Text('Position',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 13,),),
                  const SizedBox(height: 8),
                  Row(children: [
                    _PositionBtn(
                      label: 'Top',
                      icon: Icons.vertical_align_top_rounded,
                      isSelected: _subtitlePosition == 'top',
                      onTap: () => setState(() => _subtitlePosition = 'top'),
                    ),
                    const SizedBox(width: 8),
                    _PositionBtn(
                      label: 'Middle',
                      icon: Icons.vertical_align_center_rounded,
                      isSelected: _subtitlePosition == 'middle',
                      onTap: () => setState(() => _subtitlePosition = 'middle'),
                    ),
                    const SizedBox(width: 8),
                    _PositionBtn(
                      label: 'Bottom',
                      icon: Icons.vertical_align_bottom_rounded,
                      isSelected: _subtitlePosition == 'bottom',
                      onTap: () => setState(() => _subtitlePosition = 'bottom'),
                    ),
                  ],),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Supported languages info
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: AppColors.info.withValues(alpha: 0.3)),
              ),
              child: const Row(children: [
                Icon(Icons.info_rounded, color: AppColors.info, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Translation is powered by AI. Accuracy may vary. Supports 20+ languages.',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,),
                  ),
                ),
              ],),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubtitlePreview extends StatelessWidget {
  final bool enabled;
  final String subtitle;
  final String targetLanguage;
  final double fontSize;
  final String position;
  final bool showOriginal;
  final VoidCallback onNext;

  const _SubtitlePreview({
    required this.enabled,
    required this.subtitle,
    required this.targetLanguage,
    required this.fontSize,
    required this.position,
    required this.showOriginal,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onNext,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A0A2E), Color(0xFF0D0D1A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Stack(
          children: [
            // Mock stream content
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.live_tv_rounded, color: Colors.white24, size: 40),
                  SizedBox(height: 8),
                  Text('Live Stream Preview',
                      style: TextStyle(color: Colors.white38, fontSize: 12),),
                  Text('Tap to cycle subtitles',
                      style: TextStyle(color: Colors.white24, fontSize: 10),),
                ],
              ),
            ),
            // Subtitle overlay
            if (enabled)
              Positioned(
                bottom: position == 'bottom' ? 12 : null,
                top: position == 'top' ? 12 : null,
                left: 12,
                right: 12,
                child: Column(
                  children: [
                    if (showOriginal)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4,),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          subtitle,
                          style: TextStyle(
                              color: Colors.white70, fontSize: fontSize - 2,),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    if (showOriginal) const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6,),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '[$targetLanguage] $subtitle',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w500,),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            // Translation badge
            if (enabled)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.translate_rounded,
                        color: Colors.white, size: 10,),
                    const SizedBox(width: 3),
                    Text(targetLanguage,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,),),
                  ],),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  final String label;
  final String selected;
  final List<String> languages;
  final Function(String) onSelect;

  const _LanguagePicker({
    required this.label,
    required this.selected,
    required this.languages,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showPicker(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          const Icon(Icons.language_rounded,
              color: AppColors.primary, size: 20,),
          const SizedBox(width: 10),
          Expanded(
            child: Text(selected,
                style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,),),
          ),
          const Icon(Icons.keyboard_arrow_down_rounded,
              color: AppColors.grey, size: 20,),
        ],),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(children: [
                Text(label,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,),),
                const Spacer(),
                Semantics(
                  label: 'Close',
                  button: true,
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: const Icon(Icons.close_rounded,
                        color: AppColors.grey, size: 20,),
                  ),
                ),
              ],),
            ),
            const Divider(color: AppColors.border, height: 1),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: languages.length,
                itemBuilder: (_, i) {
                  final lang = languages[i];
                  final isSelected = lang == selected;
                  return ListTile(
                    title: Text(lang,
                        style: TextStyle(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.white,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w400,),),
                    trailing: isSelected
                        ? const Icon(Icons.check_rounded,
                            color: AppColors.primary, size: 18,)
                        : null,
                    onTap: () {
                      onSelect(lang);
                      Get.back();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PositionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  const _PositionBtn({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.primaryGradient : null,
            color: isSelected ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: isSelected ? Colors.transparent : AppColors.border,),
          ),
          child: Column(children: [
            Icon(icon,
                color: isSelected ? Colors.white : AppColors.grey, size: 18,),
            const SizedBox(height: 3),
            Text(label,
                style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,),),
          ],),
        ),
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final Widget child;
  const _SettingCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
            color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w700,),);
  }
}

