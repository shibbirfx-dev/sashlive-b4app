import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Two Factor Auth Screen ---------------------------------------------------
class TwoFactorAuthScreen extends StatefulWidget {
  const TwoFactorAuthScreen({super.key});
  @override
  State<TwoFactorAuthScreen> createState() => _TwoFactorAuthScreenState();
}

class _TwoFactorAuthScreenState extends State<TwoFactorAuthScreen> {
  bool _smsEnabled = false;
  bool _emailEnabled = false;
  bool _authenticatorEnabled = false;
  int _step = 0; // 0=overview, 1=setup, 2=verify, 3=success
  String _setupMethod = '';
  final List<TextEditingController> _codeCtrl =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _codeCtrl) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_step == 3) {
      return _SuccessView(
        method: _setupMethod,
        onDone: () => setState(() => _step = 0),
      );
    }
    if (_step == 2) {
      return _VerifyView(
        codeCtrl: _codeCtrl,
        focusNodes: _focusNodes,
        method: _setupMethod,
        onVerify: _verify,
        onResend: _resendCode,
        onBack: () => setState(() => _step = 1),
      );
    }
    if (_step == 1) {
      return _SetupView(
        method: _setupMethod,
        onNext: () => setState(() => _step = 2),
        onBack: () => setState(() => _step = 0),
      );
    }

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
          'Two-Factor Auth',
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
          // Security status banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (_smsEnabled || _emailEnabled || _authenticatorEnabled)
                  ? AppColors.success.withValues(alpha: 0.08)
                  : AppColors.warning.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (_smsEnabled || _emailEnabled || _authenticatorEnabled)
                    ? AppColors.success.withValues(alpha: 0.3)
                    : AppColors.warning.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  (_smsEnabled || _emailEnabled || _authenticatorEnabled)
                      ? Icons.verified_user_rounded
                      : Icons.warning_rounded,
                  color: (_smsEnabled || _emailEnabled || _authenticatorEnabled)
                      ? AppColors.success
                      : AppColors.warning,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (_smsEnabled || _emailEnabled || _authenticatorEnabled)
                            ? '2FA is Active'
                            : '2FA is Not Enabled',
                        style: TextStyle(
                          color: (_smsEnabled ||
                                  _emailEnabled ||
                                  _authenticatorEnabled)
                              ? AppColors.success
                              : AppColors.warning,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        (_smsEnabled || _emailEnabled || _authenticatorEnabled)
                            ? 'Your account is protected with 2FA'
                            : 'Enable 2FA to secure your account',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Authentication Methods',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _MethodCard(
            icon: Icons.sms_rounded,
            title: 'SMS Authentication',
            subtitle: 'Receive a code via text message',
            isEnabled: _smsEnabled,
            onToggle: (v) {
              if (v) {
                setState(() {
                  _setupMethod = 'SMS';
                  _step = 1;
                });
              } else {
                setState(() => _smsEnabled = false);
              }
            },
          ),
          const SizedBox(height: 8),
          _MethodCard(
            icon: Icons.email_rounded,
            title: 'Email Authentication',
            subtitle: 'Receive a code via email',
            isEnabled: _emailEnabled,
            onToggle: (v) {
              if (v) {
                setState(() {
                  _setupMethod = 'Email';
                  _step = 1;
                });
              } else {
                setState(() => _emailEnabled = false);
              }
            },
          ),
          const SizedBox(height: 8),
          _MethodCard(
            icon: Icons.qr_code_rounded,
            title: 'Authenticator App',
            subtitle: 'Use Google Authenticator or similar',
            isEnabled: _authenticatorEnabled,
            onToggle: (v) {
              if (v) {
                setState(() {
                  _setupMethod = 'Authenticator';
                  _step = 1;
                });
              } else {
                setState(() => _authenticatorEnabled = false);
              }
            },
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '\uD83D\uDEE1\uFE0F Why use 2FA?',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Two-factor authentication adds an extra layer of security to your account. '
                  "Even if someone knows your password, they can't access your account without the second factor.",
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
      ),
    );
  }

  void _verify() {
    final code = _codeCtrl.map((c) => c.text).join();
    if (code.length == 6) {
      if (_setupMethod == 'SMS') {
        setState(() => _smsEnabled = true);
      } else if (_setupMethod == 'Email') {
        setState(() => _emailEnabled = true);
      } else {
        setState(() => _authenticatorEnabled = true);
      }
      setState(() => _step = 3);
    } else {
      Get.snackbar(
        'Invalid Code',
        'Please enter all 6 digits',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    }
  }

  void _resendCode() {
    // Clear existing code fields
    for (final c in _codeCtrl) {
      c.clear();
    }
    _focusNodes.first.requestFocus();
    Get.snackbar(
      'Code Resent',
      'A new verification code has been sent to your $_setupMethod',
      backgroundColor: AppColors.success.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
}

// --- Method Card --------------------------------------------------------------
class _MethodCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool isEnabled;
  final Function(bool) onToggle;

  const _MethodCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isEnabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isEnabled
              ? AppColors.success.withValues(alpha: 0.06)
              : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isEnabled
                ? AppColors.success.withValues(alpha: 0.3)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isEnabled
                    ? AppColors.success.withValues(alpha: 0.15)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isEnabled ? AppColors.success : AppColors.grey,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: isEnabled,
              onChanged: onToggle,
              activeThumbColor: AppColors.success,
            ),
          ],
        ),
      );
}

// --- Setup View ---------------------------------------------------------------
class _SetupView extends StatelessWidget {
  final String method;
  final VoidCallback onNext, onBack;

  const _SetupView({
    required this.method,
    required this.onNext,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded,
                color: AppColors.white),
            onPressed: onBack,
          ),
          title: Text(
            'Setup $method 2FA',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  method == 'SMS'
                      ? Icons.sms_rounded
                      : method == 'Email'
                          ? Icons.email_rounded
                          : Icons.qr_code_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Setup $method Authentication',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Poppins',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                method == 'SMS'
                    ? "We'll send a 6-digit code to your phone number +1 (***) ***-7890 whenever you sign in."
                    : method == 'Email'
                        ? "We'll send a 6-digit code to your email d***@sashlive.com whenever you sign in."
                        : 'Scan the QR code below with your authenticator app to set up 2FA.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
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
                      'Send Code',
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
        ),
      );
}

// --- Verify View --------------------------------------------------------------
class _VerifyView extends StatelessWidget {
  final List<TextEditingController> codeCtrl;
  final List<FocusNode> focusNodes;
  final String method;
  final VoidCallback onVerify, onResend, onBack;

  const _VerifyView({
    required this.codeCtrl,
    required this.focusNodes,
    required this.method,
    required this.onVerify,
    required this.onResend,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded,
                color: AppColors.white),
            onPressed: onBack,
          ),
          title: const Text(
            'Enter Code',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Enter the 6-digit code sent to your $method',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  6,
                  (i) => SizedBox(
                    width: 44,
                    height: 52,
                    child: TextField(
                      controller: codeCtrl[i],
                      focusNode: focusNodes[i],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (v) {
                        if (v.isNotEmpty && i < 5) {
                          focusNodes[i + 1].requestFocus();
                        } else if (v.isEmpty && i > 0) {
                          focusNodes[i - 1].requestFocus();
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: onVerify,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text(
                      'Verify',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Fixed: was onPressed: () {} — now calls onResend
              TextButton(
                onPressed: onResend,
                child: const Text(
                  'Resend Code',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

// --- Success View -------------------------------------------------------------
class _SuccessView extends StatelessWidget {
  final String method;
  final VoidCallback onDone;

  const _SuccessView({required this.method, required this.onDone});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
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
                    Icons.verified_user_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  '2FA Enabled!',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$method authentication has been successfully enabled. Your account is now more secure!',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: onDone,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      'Done',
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
        ),
      );
}
