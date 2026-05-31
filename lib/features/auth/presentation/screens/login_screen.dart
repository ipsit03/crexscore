import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/crex_button.dart';
import '../../../../shared/widgets/crex_text_field.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends HookConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emailCtrl = useTextEditingController();
    final passCtrl = useTextEditingController();
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final isLoading = ref.watch(authStateNotifierProvider).isLoading;

    ref.listen(authStateNotifierProvider, (_, next) {
      next.whenOrNull(
        error: (e, __) => _showError(context, e.toString()),
      );
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),

                // Logo + brand
                FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CrexLogo(),
                      const SizedBox(height: 32),
                      Text('Welcome back', style: AppTypography.displayMedium),
                      const SizedBox(height: 8),
                      Text(
                        'Sign in to your CrexScore account',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Fields
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  duration: const Duration(milliseconds: 500),
                  child: Column(
                    children: [
                      CrexTextField(
                        label: 'Email',
                        hint: 'you@example.com',
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icons.email_outlined,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Email is required';
                          if (!v.contains('@')) return 'Enter a valid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CrexTextField(
                        label: 'Password',
                        hint: 'Your password',
                        controller: passCtrl,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        prefixIcon: Icons.lock_outline_rounded,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Password is required';
                          if (v.length < 6) return 'Minimum 6 characters';
                          return null;
                        },
                        onSubmitted: (_) => _submit(context, ref, formKey, emailCtrl, passCtrl),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Forgot password
                FadeInUp(
                  delay: const Duration(milliseconds: 300),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => context.push(AppRoutes.forgotPassword),
                      child: Text(
                        'Forgot password?',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.secondaryAccent,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Sign in button
                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: CrexButton(
                    label: 'Sign In',
                    isLoading: isLoading,
                    onPressed: () => _submit(context, ref, formKey, emailCtrl, passCtrl),
                  ),
                ),

                const SizedBox(height: 24),

                // Divider
                FadeInUp(
                  delay: const Duration(milliseconds: 450),
                  child: Row(
                    children: [
                      const Expanded(child: Divider(color: AppColors.divider)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'OR',
                          style: AppTypography.labelSmall,
                        ),
                      ),
                      const Expanded(child: Divider(color: AppColors.divider)),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Register link
                FadeInUp(
                  delay: const Duration(milliseconds: 500),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push(AppRoutes.register),
                          child: Text(
                            'Create Account',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.primaryAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit(
    BuildContext context,
    WidgetRef ref,
    GlobalKey<FormState> formKey,
    TextEditingController emailCtrl,
    TextEditingController passCtrl,
  ) {
    if (!formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    ref.read(authStateNotifierProvider.notifier).login(
          emailCtrl.text.trim(),
          passCtrl.text,
        );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _CrexLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryAccent.withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.sports_cricket_rounded,
            color: AppColors.textInverse,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'CrexScore',
          style: AppTypography.displayMedium.copyWith(
            fontSize: 26,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
