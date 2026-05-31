import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/crex_button.dart';
import '../../../../shared/widgets/crex_text_field.dart';
import '../providers/auth_provider.dart';

class ForgotPasswordScreen extends HookConsumerWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emailCtrl = useTextEditingController();
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final isLoading = useState(false);
    final emailSent = useState(false);

    Future<void> submit() async {
      if (!formKey.currentState!.validate()) return;
      FocusScope.of(context).unfocus();
      isLoading.value = true;
      try {
        await ref
            .read(authStateNotifierProvider.notifier)
            .forgotPassword(emailCtrl.text.trim());
        emailSent.value = true;
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        isLoading.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: emailSent.value
              ? _SuccessView(email: emailCtrl.text.trim())
              : Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),

                      FadeInDown(
                        duration: const Duration(milliseconds: 500),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: AppColors.secondaryAccent.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.secondaryAccent.withOpacity(0.3),
                                ),
                              ),
                              child: const Icon(
                                Icons.lock_reset_rounded,
                                color: AppColors.secondaryAccent,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text('Reset Password', style: AppTypography.displayMedium),
                            const SizedBox(height: 8),
                            Text(
                              'Enter the email linked to your account and we\'ll send reset instructions.',
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      FadeInUp(
                        delay: const Duration(milliseconds: 200),
                        child: CrexTextField(
                          label: 'Email Address',
                          hint: 'you@example.com',
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.email_outlined,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => submit(),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Email required';
                            if (!v.contains('@')) return 'Enter a valid email';
                            return null;
                          },
                        ),
                      ),

                      const SizedBox(height: 32),

                      FadeInUp(
                        delay: const Duration(milliseconds: 300),
                        child: CrexButton(
                          label: 'Send Reset Link',
                          isLoading: isLoading.value,
                          variant: CrexButtonVariant.secondary,
                          onPressed: submit,
                          leadingIcon: Icons.send_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final String email;
  const _SuccessView({required this.email});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FadeIn(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primaryAccent.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryAccent.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.mark_email_read_rounded,
                color: AppColors.primaryAccent,
                size: 40,
              ),
            ),
            const SizedBox(height: 24),
            Text('Check your inbox', style: AppTypography.headingLarge),
            const SizedBox(height: 12),
            Text(
              'We sent password reset instructions to\n$email',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            CrexButton(
              label: 'Back to Sign In',
              isFullWidth: false,
              variant: CrexButtonVariant.outlined,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
