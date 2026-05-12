import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Content Filter Screen ----------------------------------------------------
class ContentFilterScreen extends StatefulWidget {
  const ContentFilterScreen({super.key});
  @override
  State<ContentFilterScreen> createState() => _ContentFilterScreenState();
}

class _ContentFilterScreenState extends State<ContentFilterScreen> {
  bool _filterMature = true;
  bool _filterViolence = true;
  bool _filterSpam = true;
  bool _filterHateSpeech = true;
  bool _safeMode = false;
  String _ageRestriction = '18+';
  bool _filterKeywords = false;
  final _keywordCtrl = TextEditingController();
  final List<String> _blockedKeywords = ['spam', 'scam'];

  static const _ageOptions = ['All Ages', '13+', '16+', '18+'];

  @override
  void dispose() {
    _keywordCtrl.dispose();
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
        title: const Text('?? Content Filter',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',),),
        actions: [
          TextButton(
            onPressed: () {
              Get.snackbar('? Saved', 'Content filter settings saved',
                  backgroundColor: AppColors.success.withValues(alpha: 0.9),
                  colorText: Colors.white,
                  duration: const Duration(seconds: 2),);
            },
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
          // Safe mode
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _safeMode
                  ? AppColors.success.withValues(alpha: 0.08)
                  : AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: _safeMode
                      ? AppColors.success.withValues(alpha: 0.3)
                      : AppColors.border,
                  width: _safeMode ? 1.5 : 1,),
            ),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: _safeMode
                      ? const LinearGradient(
                          colors: [Color(0xFF11998E), Color(0xFF38EF7D)],)
                      : null,
                  color: _safeMode ? null : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.shield_rounded,
                    color: _safeMode ? Colors.white : AppColors.grey, size: 22,),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Safe Mode',
                        style: TextStyle(
                            color:
                                _safeMode ? AppColors.success : AppColors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,),),
                    const Text('Enable all filters at once for maximum safety',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 11,),),
                  ],),),
              Switch(
                  value: _safeMode,
                  onChanged: (v) => setState(() {
                        _safeMode = v;
                        if (v) {
                          _filterMature = true;
                          _filterViolence = true;
                          _filterSpam = true;
                          _filterHateSpeech = true;
                        }
                      }),
                  activeThumbColor: AppColors.success,),
            ],),
          ),
          const SizedBox(height: 16),

          // Content filters
          const _SectionLabel('Content Filters'),
          const SizedBox(height: 8),
          _FilterCard(
            icon: Icons.no_adult_content_rounded,
            title: 'Mature Content',
            subtitle: 'Filter sexually explicit or suggestive content',
            value: _filterMature,
            color: AppColors.error,
            onChanged: (v) => setState(() => _filterMature = v),
          ),
          const SizedBox(height: 8),
          _FilterCard(
            icon: Icons.sports_kabaddi_rounded,
            title: 'Violence & Gore',
            subtitle: 'Filter violent or disturbing content',
            value: _filterViolence,
            color: AppColors.warning,
            onChanged: (v) => setState(() => _filterViolence = v),
          ),
          const SizedBox(height: 8),
          _FilterCard(
            icon: Icons.block_rounded,
            title: 'Spam & Scams',
            subtitle: 'Filter spam messages and scam content',
            value: _filterSpam,
            color: AppColors.info,
            onChanged: (v) => setState(() => _filterSpam = v),
          ),
          const SizedBox(height: 8),
          _FilterCard(
            icon: Icons.sentiment_very_dissatisfied_rounded,
            title: 'Hate Speech',
            subtitle: 'Filter discriminatory or hateful content',
            value: _filterHateSpeech,
            color: AppColors.secondary,
            onChanged: (v) => setState(() => _filterHateSpeech = v),
          ),
          const SizedBox(height: 16),

          // Age restriction
          const _SectionLabel('Age Restriction'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Show content rated for:',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 12),),
              const SizedBox(height: 10),
              Row(
                  children: _ageOptions.map((age) {
                final sel = _ageRestriction == age;
                return Expanded(
                    child: GestureDetector(
                  onTap: () => setState(() => _ageRestriction = age),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.primaryGradient : null,
                      color: sel ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: sel ? Colors.transparent : AppColors.border,),
                    ),
                    child: Center(
                        child: Text(age,
                            style: TextStyle(
                                color: sel ? Colors.white : AppColors.grey,
                                fontSize: 11,
                                fontWeight:
                                    sel ? FontWeight.w700 : FontWeight.w400,),),),
                  ),
                ),);
              }).toList(),),
            ],),
          ),
          const SizedBox(height: 16),

          // Keyword filter
          const _SectionLabel('Keyword Filter'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Block Keywords',
                          style: TextStyle(
                              color: AppColors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,),),
                      Text('Hide content containing specific words',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 11,),),
                    ],),),
                Switch(
                    value: _filterKeywords,
                    onChanged: (v) => setState(() => _filterKeywords = v),
                    activeThumbColor: AppColors.primary,),
              ],),
              if (_filterKeywords) ...[
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _keywordCtrl,
                      style:
                          const TextStyle(color: AppColors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Add keyword...',
                        hintStyle: const TextStyle(color: AppColors.hintText),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: AppColors.border),),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: AppColors.border),),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10,),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      if (_keywordCtrl.text.trim().isNotEmpty) {
                        setState(() {
                          _blockedKeywords.add(_keywordCtrl.text.trim());
                          _keywordCtrl.clear();
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,),
                      child: const Icon(Icons.add_rounded,
                          color: Colors.white, size: 18,),
                    ),
                  ),
                ],),
                const SizedBox(height: 8),
                Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _blockedKeywords
                        .map((kw) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5,),
                              decoration: BoxDecoration(
                                  color:
                                      AppColors.error.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: AppColors.error
                                          .withValues(alpha: 0.3),),),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(kw,
                                        style: const TextStyle(
                                            color: AppColors.error,
                                            fontSize: 12,),),
                                    const SizedBox(width: 4),
                                    GestureDetector(
                                      onTap: () => setState(
                                          () => _blockedKeywords.remove(kw),),
                                      child: const Icon(Icons.close_rounded,
                                          color: AppColors.error, size: 14,),
                                    ),
                                  ],),
                            ),)
                        .toList(),),
              ],
            ],),
          ),
        ],
      ),
    );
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

class _FilterCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final Color color;
  final Function(bool) onChanged;
  const _FilterCard(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.value,
      required this.color,
      required this.onChanged,});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: value ? color.withValues(alpha: 0.06) : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: value ? color.withValues(alpha: 0.3) : AppColors.border,),
        ),
        child: Row(children: [
          Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color:
                      value ? color.withValues(alpha: 0.15) : AppColors.surface,
                  borderRadius: BorderRadius.circular(10),),
              child:
                  Icon(icon, color: value ? color : AppColors.grey, size: 20),),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: TextStyle(
                        color: value ? color : AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,),),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 11,),),
              ],),),
          Switch(value: value, onChanged: onChanged, activeThumbColor: color),
        ],),
      );
}

