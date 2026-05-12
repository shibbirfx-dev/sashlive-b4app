import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/services/app_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Language Settings Screen -------------------------------------------------
class LanguageSettingsScreen extends StatefulWidget {
  const LanguageSettingsScreen({super.key});
  @override
  State<LanguageSettingsScreen> createState() => _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState extends State<LanguageSettingsScreen> {
  String _selected = 'en';
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  // Native names use Unicode escapes to avoid encoding issues
  static const _languages = [
    _Lang('en', 'English', '\uD83C\uDDFA\uD83C\uDDF8', 'English'),
    _Lang('zh', 'Chinese (Simplified)', '\uD83C\uDDE8\uD83C\uDDF3',
        '\u7B80\u4F53\u4E2D\u6587'),
    _Lang('zh_TW', 'Chinese (Traditional)', '\uD83C\uDDF9\uD83C\uDDFC',
        '\u7E41\u9AD4\u4E2D\u6587'),
    _Lang('es', 'Spanish', '\uD83C\uDDEA\uD83C\uDDF8', 'Espa\u00F1ol'),
    _Lang('ar', 'Arabic', '\uD83C\uDDF8\uD83C\uDDE6',
        '\u0627\u0644\u0639\u0631\u0628\u064A\u0629'),
    _Lang('pt', 'Portuguese', '\uD83C\uDDE7\uD83C\uDDF7', 'Portugu\u00EAs'),
    _Lang('fr', 'French', '\uD83C\uDDEB\uD83C\uDDF7', 'Fran\u00E7ais'),
    _Lang('ja', 'Japanese', '\uD83C\uDDEF\uD83C\uDDF5', '\u65E5\u672C\u8A9E'),
    _Lang('ko', 'Korean', '\uD83C\uDDF0\uD83C\uDDF7', '\uD55C\uAD6D\uC5B4'),
    _Lang('id', 'Indonesian', '\uD83C\uDDEE\uD83C\uDDE9', 'Bahasa Indonesia'),
    _Lang('th', 'Thai', '\uD83C\uDDF9\uD83C\uDDED',
        '\u0E20\u0E32\u0E29\u0E32\u0E44\u0E17\u0E22'),
    _Lang(
        'vi', 'Vietnamese', '\uD83C\uDDFB\uD83C\uDDF3', 'Ti\u1EBFng Vi\u1EC7t'),
    _Lang('tr', 'Turkish', '\uD83C\uDDF9\uD83C\uDDF7', 'T\u00FCrk\u00E7e'),
    _Lang('ru', 'Russian', '\uD83C\uDDF7\uD83C\uDDFA',
        '\u0420\u0443\u0441\u0441\u043A\u0438\u0439'),
    _Lang('de', 'German', '\uD83C\uDDE9\uD83C\uDDEA', 'Deutsch'),
    _Lang('it', 'Italian', '\uD83C\uDDEE\uD83C\uDDF9', 'Italiano'),
    _Lang('hi', 'Hindi', '\uD83C\uDDEE\uD83C\uDDF3',
        '\u0939\u093F\u0928\u094D\u0926\u0940'),
    _Lang('ms', 'Malay', '\uD83C\uDDF2\uD83C\uDDFE', 'Bahasa Melayu'),
    _Lang('fil', 'Filipino', '\uD83C\uDDF5\uD83C\uDDED', 'Filipino'),
    _Lang('nl', 'Dutch', '\uD83C\uDDF3\uD83C\uDDF1', 'Nederlands'),
    _Lang('pl', 'Polish', '\uD83C\uDDF5\uD83C\uDDF1', 'Polski'),
    _Lang('uk', 'Ukrainian', '\uD83C\uDDFA\uD83C\uDDE6',
        '\u0423\u043A\u0440\u0430\u0457\u043D\u0441\u044C\u043A\u0430'),
    _Lang('fa', 'Persian', '\uD83C\uDDEE\uD83C\uDDF7',
        '\u0641\u0627\u0631\u0633\u06CC'),
    _Lang('ur', 'Urdu', '\uD83C\uDDF5\uD83C\uDDF0', '\u0627\u0631\u062F\u0648'),
    _Lang('bn', 'Bengali', '\uD83C\uDDE7\uD83C\uDDE9',
        '\u09AC\u09BE\u0982\u09B2\u09BE'),
  ];

  List<_Lang> get _filtered {
    if (_searchQuery.isEmpty) return _languages;
    final q = _searchQuery.toLowerCase();
    return _languages
        .where((l) =>
            l.name.toLowerCase().contains(q) ||
            l.nativeName.toLowerCase().contains(q))
        .toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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
        title: const Text(
          'Language',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          TextButton(
            onPressed: _applyLanguage,
            child: const Text(
              'Apply',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: AppColors.white, fontSize: 14),
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: const InputDecoration(
                  hintText: 'Search language...',
                  hintStyle: TextStyle(color: AppColors.hintText, fontSize: 14),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: AppColors.grey, size: 18),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                ),
              ),
            ),
          ),
          // Current language banner
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.language_rounded,
                    color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Current: ${_languages.firstWhere((l) => l.code == _selected).name}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Language list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 20),
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final lang = _filtered[i];
                final isSelected = lang.code == _selected;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _selected = lang.code);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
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
                    child: Row(
                      children: [
                        Text(lang.flag, style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.name,
                                style: TextStyle(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.white,
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              Text(
                                lang.nativeName,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check_rounded,
                                color: Colors.white, size: 14),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _applyLanguage() {
    final lang = _languages.firstWhere((l) => l.code == _selected);
    HapticFeedback.mediumImpact();
    try {
      final parts = _selected.split('_');
      Get.find<AppService>().setLocale(
        Locale(parts[0], parts.length > 1 ? parts[1] : null),
      );
    } catch (_) {}
    Get.back();
    Get.snackbar(
      'Language Changed',
      'App language set to ${lang.name}',
      backgroundColor: AppColors.success.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }
}

class _Lang {
  final String code;
  final String name;
  final String flag;
  final String nativeName;
  const _Lang(this.code, this.name, this.flag, this.nativeName);
}
