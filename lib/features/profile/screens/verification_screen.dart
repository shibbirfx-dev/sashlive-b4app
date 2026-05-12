import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Verification Screen ------------------------------------------------------
class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});
  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _currentStep = 0;
  bool _isSubmitting = false;
  String _selectedIdType = 'passport';
  final _nameCtrl = TextEditingController();
  final _idCtrl = TextEditingController();

  static const _idTypes = [
    {'id': 'passport', 'label': 'Passport', 'icon': '📘'},
    {'id': 'national_id', 'label': 'National ID', 'icon': '🪪'},
    {'id': 'drivers_license', 'label': "Driver's License", 'icon': '🚗'},
  ];

  static const _verificationBenefits = [
    '✓ Blue verified badge on your profile',
    '✓ Higher trust score from viewers',
    '✓ Access to Creator Fund program',
    '✓ Priority in search results',
    '✓ Increased withdrawal limits',
    '✓ Exclusive verified host events',
    '✓ Agency partnership opportunities',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _nameCtrl.dispose();
    _idCtrl.dispose();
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
          '? Verification',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [
            Tab(text: 'Identity'),
            Tab(text: 'Creator'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _IdentityTab(
            currentStep: _currentStep,
            selectedIdType: _selectedIdType,
            nameCtrl: _nameCtrl,
            idCtrl: _idCtrl,
            idTypes: _idTypes,
            isSubmitting: _isSubmitting,
            onIdTypeChange: (t) => setState(() => _selectedIdType = t),
            onNext: () => setState(() => _currentStep++),
            onBack: () => setState(() => _currentStep--),
            onSubmit: _submitVerification,
          ),
          const _CreatorTab(benefits: _verificationBenefits),
        ],
      ),
    );
  }

  Future<void> _submitVerification() async {
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _currentStep = 3; // success step
    });
  }
}

// --- Identity Tab -------------------------------------------------------------
class _IdentityTab extends StatelessWidget {
  final int currentStep;
  final String selectedIdType;
  final TextEditingController nameCtrl;
  final TextEditingController idCtrl;
  final List<Map<String, String>> idTypes;
  final bool isSubmitting;
  final Function(String) onIdTypeChange;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  const _IdentityTab({
    required this.currentStep,
    required this.selectedIdType,
    required this.nameCtrl,
    required this.idCtrl,
    required this.idTypes,
    required this.isSubmitting,
    required this.onIdTypeChange,
    required this.onNext,
    required this.onBack,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    if (currentStep == 3) {
      return _SuccessView();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress steps
          _StepIndicator(currentStep: currentStep),
          const SizedBox(height: 20),

          if (currentStep == 0) ...[
            const _StepHeader(
              icon: '👤',
              title: 'Personal Information',
              subtitle: 'Enter your legal name as it appears on your ID',
            ),
            const SizedBox(height: 16),
            const _FieldLabel('Full Legal Name'),
            const SizedBox(height: 6),
            _Input(controller: nameCtrl, hint: 'Enter your full name...'),
            const SizedBox(height: 14),
            const _FieldLabel('ID Type'),
            const SizedBox(height: 8),
            ...idTypes.map(
              (t) => GestureDetector(
                onTap: () => onIdTypeChange(t['id']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: selectedIdType == t['id']
                        ? AppColors.primary.withValues(alpha: 0.08)
                        : AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selectedIdType == t['id']
                          ? AppColors.primary.withValues(alpha: 0.4)
                          : AppColors.border,
                      width: selectedIdType == t['id'] ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(t['icon']!, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          t['label']!,
                          style: TextStyle(
                            color: selectedIdType == t['id']
                                ? AppColors.primary
                                : AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (selectedIdType == t['id'])
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ] else if (currentStep == 1) ...[
            const _StepHeader(
              icon: '📸',
              title: 'Upload Documents',
              subtitle: 'Take clear photos of your ID documents',
            ),
            const SizedBox(height: 16),
            const _DocumentUploadBox(
              label: 'Front of ID',
              icon: Icons.credit_card_rounded,
            ),
            const SizedBox(height: 12),
            const _DocumentUploadBox(
              label: 'Back of ID',
              icon: Icons.credit_card_rounded,
            ),
            const SizedBox(height: 12),
            const _DocumentUploadBox(
              label: 'Selfie with ID',
              icon: Icons.face_rounded,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.info.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_rounded, color: AppColors.info, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Documents are encrypted and stored securely. They are only used for verification purposes.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (currentStep == 2) ...[
            const _StepHeader(
              icon: '✓',
              title: 'Review & Submit',
              subtitle: 'Review your information before submitting',
            ),
            const SizedBox(height: 16),
            _ReviewRow(
              'Full Name',
              nameCtrl.text.isEmpty ? 'Not set' : nameCtrl.text,
            ),
            _ReviewRow(
              'ID Type',
              idTypes.firstWhere((t) => t['id'] == selectedIdType)['label']!,
            ),
            const _ReviewRow('Documents', '3 uploaded'),
            const _ReviewRow('Status', 'Ready to submit'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '⏱️ Processing Time',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Verification typically takes 1-3 business days. You\'ll receive a notification when complete.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 24),
          // Navigation buttons
          Row(
            children: [
              if (currentStep > 0) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: onBack,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Center(
                        child: Text(
                          'Back',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: isSubmitting
                      ? null
                      : currentStep < 2
                          ? onNext
                          : onSubmit,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: isSubmitting ? null : AppColors.primaryGradient,
                      color: isSubmitting ? AppColors.border : null,
                      borderRadius: BorderRadius.circular(12),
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
                          : Text(
                              currentStep < 2 ? 'Continue' : 'Submit',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < 3; i++) ...[
          _StepDot(
            step: i + 1,
            label: ['Info', 'Docs', 'Review'][i],
            isActive: i == currentStep,
            isDone: i < currentStep,
          ),
          if (i < 2)
            Expanded(
              child: Container(
                height: 2,
                color: i < currentStep ? AppColors.primary : AppColors.border,
              ),
            ),
        ],
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  final int step;
  final String label;
  final bool isActive;
  final bool isDone;
  const _StepDot({
    required this.step,
    required this.label,
    required this.isActive,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: isActive || isDone ? AppColors.primaryGradient : null,
            color: isActive || isDone ? null : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive || isDone ? Colors.transparent : AppColors.border,
            ),
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                : Text(
                    '$step',
                    style: TextStyle(
                      color: isActive ? Colors.white : AppColors.grey,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? AppColors.primary : AppColors.grey,
            fontSize: 10,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _StepHeader extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  const _StepHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 32)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }
}

class _DocumentUploadBox extends StatelessWidget {
  final String label;
  final IconData icon;
  const _DocumentUploadBox({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Text(
              'Tap to upload',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final String label;
  final String value;
  const _ReviewRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      );
}

class _Input extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const _Input({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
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

class _SuccessView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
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
              'Submitted!',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your verification request has been submitted. We\'ll review it within 1-3 business days.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.coinGold.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.coinGold.withValues(alpha: 0.3),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.notifications_rounded,
                    color: AppColors.coinGold,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'You\'ll receive a notification when your verification is complete.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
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
}

// --- Creator Tab --------------------------------------------------------------
class _CreatorTab extends StatelessWidget {
  final List<String> benefits;
  const _CreatorTab({required this.benefits});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Hero
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1DA1F2), Color(0xFF0080FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            children: [
              Icon(Icons.verified_rounded, color: Colors.white, size: 48),
              SizedBox(height: 12),
              Text(
                'Creator Verification',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Get the blue checkmark and unlock exclusive creator benefits',
                style: TextStyle(color: Colors.white70, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Benefits',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ...benefits.map(
          (b) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                b,
                style: const TextStyle(color: AppColors.white, fontSize: 13),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Requirements',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ...[
          const _Req('Minimum 1,000 followers', true),
          const _Req('Account age 30+ days', true),
          const _Req('Identity verification complete', false),
          const _Req('No community guideline violations', true),
          const _Req('Active streaming history', true),
        ].map(
          (r) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: r.met
                  ? AppColors.success.withValues(alpha: 0.06)
                  : AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: r.met
                    ? AppColors.success.withValues(alpha: 0.3)
                    : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  r.met
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: r.met ? AppColors.success : AppColors.grey,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  r.label,
                  style: TextStyle(
                    color: r.met ? AppColors.white : AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Req {
  final String label;
  final bool met;
  const _Req(this.label, this.met);
}
