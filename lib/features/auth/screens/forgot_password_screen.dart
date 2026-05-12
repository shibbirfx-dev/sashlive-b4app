import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/custom_text_field.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/auth_controller.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final auth = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reset Password'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded), onPressed: () => Get.back()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            const Icon(Icons.lock_reset_rounded, size: 64, color: AppColors.primary),
            const SizedBox(height: 24),
            const Text('Forgot Password?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.white)),
            const SizedBox(height: 8),
            const Text('Enter your email and we\'ll send you a reset link', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            CustomTextField(
              controller: emailController,
              hint: 'Email Address',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 24),
            Obx(() => GradientButton(
                  text: 'Send Reset Link',
                  isLoading: auth.isLoading.value,
                  onPressed: () => auth.forgotPassword(emailController.text.trim()),
                ),),
          ],
        ),
      ),
    );
  }
}

