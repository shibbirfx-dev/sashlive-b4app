import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Host Application Screen --------------------------------------------------
class HostApplicationScreen extends StatefulWidget {
  const HostApplicationScreen({super.key});
  @override
  State<HostApplicationScreen> createState() => _HostApplicationScreenState();
}

class _HostApplicationScreenState extends State<HostApplicationScreen> {
  int _step = 0;
  bool _isSubmitting = false;
  String _selectedCategory = 'music';
  String _selectedExperience = 'beginner';
  final _nameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _socialCtrl = TextEditingController();
  bool _agreeTerms = false;
  bool _agreeGuidelines = false;

  // FIX: explicit type annotation so the List<Map<String,String>> parameter
  // in _ProfileStep is satisfied without a runtime cast error.
  static const List<Map<String, String>> _categories = [
    {'id': 'music', 'label': 'Music', 'emoji': '🎵'},
    {'id': 'gaming', 'label': 'Gaming', 'emoji': '🎮'},
    {'id': 'dance', 'label': 'Dance', 'emoji': '💃'},
    {'id': 'comedy', 'label': 'Comedy', 'emoji': '😂'},
    {'id': 'education', 'label': 'Education', 'emoji': '📚'},
    {'id': 'fitness', 'label': 'Fitness', 'emoji': '💪'},
    {'id': 'cooking', 'label': 'Cooking', 'emoji': '🍳'},
    {'id': 'art', 'label': 'Art', 'emoji': '🎨'},
    {'id': 'travel', 'label': 'Travel', 'emoji': '✈️'},
    {'id': 'other', 'label': 'Other', 'emoji': '⭐'},
  ];

  static const List<Map<String, String>> _experiences = [
    {'id': 'beginner', 'label': 'Beginner', 'desc': 'New to live streaming'},
    {
      'id': 'intermediate',
      'label': 'Intermediate',
      'desc': '1-2 years experience',
    },
    {
      'id': 'experienced',
      'label': 'Experienced',
      'desc': '3+ years experience',
    },
    {
      'id': 'professional',
      'label': 'Professional',
      'desc': 'Full-time content creator',
    },
  ];

  static const _benefits = [
    '🎙️ Go live and earn from gifts',
    '💰 70% revenue share on all gifts',
    '🎉 Access to host-only events',
    '📊 Detailed analytics dashboard',
    '🔍 Featured in host discovery',
    '🏅 Exclusive host badges & frames',
    '🤝 Agency partnership opportunities',
    '🎧 Priority customer support',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    _socialCtrl.dispose();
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
          onPressed: () => _step > 0 ? setState(() => _step--) : Get.back(),
        ),
        title: const Text(
          '🎙️ Become a Host',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: Column(
        children: [
          // Step indicator
          if (_step < 3) _StepBar(currentStep: _step, totalSteps: 3),
          Expanded(
            child: _step == 0
                ? _BenefitsStep(
                    benefits: _benefits,
                    onNext: () => setState(() => _step = 1),
                  )
                : _step == 1
                    ? _ProfileStep(
                        nameCtrl: _nameCtrl,
                        bioCtrl: _bioCtrl,
                        socialCtrl: _socialCtrl,
                        selectedCategory: _selectedCategory,
                        selectedExperience: _selectedExperience,
                        categories: _categories,
                        experiences: _experiences,
                        onCategoryChange: (c) =>
                            setState(() => _selectedCategory = c),
                        onExperienceChange: (e) =>
                            setState(() => _selectedExperience = e),
                        onNext: () {
                          // FIX: validate name before proceeding
                          if (_nameCtrl.text.trim().isEmpty) {
                            Get.snackbar(
                              'Required',
                              'Please enter your display name.',
                              backgroundColor: AppColors.error,
                              colorText: Colors.white,
                              snackPosition: SnackPosition.BOTTOM,
                            );
                            return;
                          }
                          setState(() => _step = 2);
                        },
                      )
                    : _step == 2
                        ? _AgreementStep(
                            agreeTerms: _agreeTerms,
                            agreeGuidelines: _agreeGuidelines,
                            onTermsChange: (v) =>
                                setState(() => _agreeTerms = v),
                            onGuidelinesChange: (v) =>
                                setState(() => _agreeGuidelines = v),
                            isSubmitting: _isSubmitting,
                            onSubmit: _submit,
                          )
                        : const _SuccessStep(),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_agreeTerms || !_agreeGuidelines) {
      Get.snackbar(
        'Required',
        'Please agree to all terms before submitting.',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _step = 3;
    });
  }
}

class _StepBar extends StatelessWidget {
  final int currentStep, totalSteps;
  const _StepBar({required this.currentStep, required this.totalSteps});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: List.generate(totalSteps, (i) {
          final done = i < currentStep;
          final active = i == currentStep;
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: done || active ? AppColors.primaryGradient : null,
                    color: done || active ? null : AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done || active
                          ? Colors.transparent
                          : AppColors.border,
                    ),
                  ),
                  child: Center(
                    child: done
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 14,
                          )
                        : Text(
                            '${i + 1}',
                            style: TextStyle(
                              color: active ? Colors.white : AppColors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                if (i < totalSteps - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: done ? AppColors.primary : AppColors.border,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _BenefitsStep extends StatelessWidget {
  final List<String> benefits;
  final VoidCallback onNext;
  const _BenefitsStep({required this.benefits, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.liveGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Text('🎙️', style: TextStyle(fontSize: 48)),
                SizedBox(height: 12),
                Text(
                  'Join as a Host',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Poppins',
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Start streaming, build your audience, and earn real money',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Host Benefits',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ...benefits.map(
            (b) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Text(b.split(' ').first,
                      style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      b.substring(b.indexOf(' ') + 1),
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: onNext,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Text(
                  'Apply Now →',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStep extends StatelessWidget {
  final TextEditingController nameCtrl, bioCtrl, socialCtrl;
  final String selectedCategory, selectedExperience;
  final List<Map<String, String>> categories, experiences;
  final Function(String) onCategoryChange, onExperienceChange;
  final VoidCallback onNext;

  const _ProfileStep({
    required this.nameCtrl,
    required this.bioCtrl,
    required this.socialCtrl,
    required this.selectedCategory,
    required this.selectedExperience,
    required this.categories,
    required this.experiences,
    required this.onCategoryChange,
    required this.onExperienceChange,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tell us about yourself',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Display Name'),
          const SizedBox(height: 6),
          _Input(controller: nameCtrl, hint: 'Your streaming name...'),
          const SizedBox(height: 12),
          const _FieldLabel('Bio / Introduction'),
          const SizedBox(height: 6),
          _Input(
            controller: bioCtrl,
            hint: 'Tell viewers about yourself...',
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          const _FieldLabel('Social Media (Optional)'),
          const SizedBox(height: 6),
          _Input(
            controller: socialCtrl,
            hint: 'Instagram, TikTok, YouTube link...',
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Primary Content Category'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((c) {
              final sel = selectedCategory == c['id'];
              return GestureDetector(
                onTap: () => onCategoryChange(c['id']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: sel ? AppColors.primaryGradient : null,
                    color: sel ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: sel ? Colors.transparent : AppColors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(c['emoji']!, style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 5),
                      Text(
                        c['label']!,
                        style: TextStyle(
                          color: sel ? Colors.white : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Streaming Experience'),
          const SizedBox(height: 8),
          ...experiences.map((e) {
            final sel = selectedExperience == e['id'];
            return GestureDetector(
              onTap: () => onExperienceChange(e['id']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: sel
                      ? AppColors.primary.withValues(alpha: 0.08)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: sel
                        ? AppColors.primary.withValues(alpha: 0.4)
                        : AppColors.border,
                    width: sel ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e['label']!,
                            style: TextStyle(
                              color: sel ? AppColors.primary : AppColors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            e['desc']!,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (sel)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: onNext,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Text(
                  'Continue →',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgreementStep extends StatelessWidget {
  final bool agreeTerms, agreeGuidelines, isSubmitting;
  final Function(bool) onTermsChange, onGuidelinesChange;
  final VoidCallback onSubmit;

  const _AgreementStep({
    required this.agreeTerms,
    required this.agreeGuidelines,
    required this.isSubmitting,
    required this.onTermsChange,
    required this.onGuidelinesChange,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Almost there!',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Please review and agree to our terms before submitting.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 20),
          _AgreementCard(
            icon: Icons.description_rounded,
            title: 'Terms of Service',
            desc:
                'I agree to SashLive\'s Terms of Service and understand my responsibilities as a host.',
            value: agreeTerms,
            onChanged: onTermsChange,
          ),
          const SizedBox(height: 10),
          _AgreementCard(
            icon: Icons.shield_rounded,
            title: 'Community Guidelines',
            desc:
                'I agree to follow SashLive\'s Community Guidelines and maintain a safe, respectful environment.',
            value: agreeGuidelines,
            onChanged: onGuidelinesChange,
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: isSubmitting ? null : onSubmit,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: agreeTerms && agreeGuidelines && !isSubmitting
                    ? AppColors.primaryGradient
                    : null,
                color: agreeTerms && agreeGuidelines && !isSubmitting
                    ? null
                    : AppColors.border,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Submit Application',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgreementCard extends StatelessWidget {
  final IconData icon;
  final String title, desc;
  final bool value;
  final Function(bool) onChanged;
  const _AgreementCard({
    required this.icon,
    required this.title,
    required this.desc,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: value
                ? AppColors.success.withValues(alpha: 0.06)
                : AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: value
                  ? AppColors.success.withValues(alpha: 0.3)
                  : AppColors.border,
              width: value ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: value ? AppColors.success : AppColors.grey,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: value ? AppColors.success : AppColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      desc,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: value ? AppColors.success : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: value ? AppColors.success : AppColors.border,
                    width: 2,
                  ),
                ),
                child: value
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 14,
                      )
                    : null,
              ),
            ],
          ),
        ),
      );
}

class _SuccessStep extends StatelessWidget {
  const _SuccessStep();

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 52,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Application Submitted!',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'We\'ll review your application within 1-3 business days. You\'ll receive a notification when approved!',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Text(
                    'Back to Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      );
}

class _Input extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  const _Input({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: AppColors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.hintText),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      );
}
