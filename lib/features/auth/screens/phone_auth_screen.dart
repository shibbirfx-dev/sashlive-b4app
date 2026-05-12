import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/auth_controller.dart';

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  String _countryCode = '+1';
  bool _codeSent = false;
  String _verificationId = '';

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Phone Login'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Text(
              _codeSent ? 'Enter OTP' : 'Enter Phone Number',
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white),
            ),
            const SizedBox(height: 8),
            Text(
              _codeSent
                  ? 'We sent a 6-digit code to $_countryCode ${_phoneController.text}'
                  : 'We\'ll send you a verification code',
              style:
                  const TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            if (!_codeSent) ...[
              // Country code + phone input
              Container(
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _showCountryPicker(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Text(_countryCode,
                                style: const TextStyle(
                                    color: AppColors.white, fontSize: 16)),
                            const Icon(Icons.arrow_drop_down,
                                color: AppColors.grey),
                          ],
                        ),
                      ),
                    ),
                    Container(width: 1, height: 24, color: AppColors.border),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(color: AppColors.white),
                        decoration: const InputDecoration(
                          hintText: 'Phone number',
                          hintStyle: TextStyle(color: AppColors.hintText),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // OTP input using Pinput
              Center(
                child: Pinput(
                  controller: _otpController,
                  length: 6,
                  autofocus: true,
                  defaultPinTheme: PinTheme(
                    width: 48,
                    height: 56,
                    textStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inputFill,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                  ),
                  focusedPinTheme: PinTheme(
                    width: 48,
                    height: 56,
                    textStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inputFill,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary, width: 2),
                    ),
                  ),
                  submittedPinTheme: PinTheme(
                    width: 48,
                    height: 56,
                    textStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary),
                    ),
                  ),
                  onCompleted: (pin) {
                    auth.verifyOtp(_verificationId, pin);
                  },
                ),
              ),
              const SizedBox(height: 16),

              // OTP expiry countdown
              Obx(() {
                final seconds = auth.otpExpirySeconds.value;
                final minutes = seconds ~/ 60;
                final secs = seconds % 60;
                return Center(
                  child: Text(
                    'Code expires in ${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      color: seconds < 60
                          ? AppColors.error
                          : AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),

              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => setState(() {
                        _codeSent = false;
                        _otpController.clear();
                      }),
                      child: const Text('Change number',
                          style: TextStyle(color: AppColors.primary)),
                    ),
                    const Text('|', style: TextStyle(color: AppColors.grey)),
                    Obx(() => TextButton(
                          onPressed: auth.canResendOtp.value
                              ? () {
                                  final phone =
                                      '$_countryCode${_phoneController.text}';
                                  auth.resendOtp(phone, (id) {
                                    setState(() => _verificationId = id);
                                  });
                                }
                              : null,
                          child: Text(
                            'Resend OTP',
                            style: TextStyle(
                              color: auth.canResendOtp.value
                                  ? AppColors.primary
                                  : AppColors.grey,
                            ),
                          ),
                        )),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
            Obx(() => GradientButton(
                  text: _codeSent ? 'Verify OTP' : 'Send Code',
                  isLoading: auth.isLoading.value,
                  onPressed: () {
                    if (_codeSent) {
                      auth.verifyOtp(_verificationId, _otpController.text);
                    } else {
                      final phone = '$_countryCode${_phoneController.text}';
                      auth.loginWithPhone(phone, (id) {
                        setState(() {
                          _verificationId = id;
                          _codeSent = true;
                        });
                      });
                    }
                  },
                )),
          ],
        ),
      ),
    );
  }

  void _showCountryPicker(BuildContext context) {
    final codes = [
      {'+1': 'US/Canada'},
      {'+44': 'UK'},
      {'+91': 'India'},
      {'+55': 'Brazil'},
      {'+81': 'Japan'},
      {'+86': 'China'},
      {'+88': 'Bangladesh'},
      {'+49': 'Germany'},
      {'+33': 'France'},
      {'+62': 'Indonesia'},
      {'+63': 'Philippines'},
      {'+66': 'Thailand'},
      {'+84': 'Vietnam'},
      {'+60': 'Malaysia'},
      {'+65': 'Singapore'},
      {'+971': 'UAE'},
      {'+966': 'Saudi Arabia'},
      {'+234': 'Nigeria'},
      {'+27': 'South Africa'},
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Select Country Code',
              style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16),
            ),
          ),
          ...codes.map((c) {
            final code = c.keys.first;
            final country = c.values.first;
            return ListTile(
              leading: Text(code,
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15)),
              title:
                  Text(country, style: const TextStyle(color: AppColors.white)),
              onTap: () {
                setState(() => _countryCode = code);
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }
}
