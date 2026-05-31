import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/crex_button.dart';
import '../../../../shared/widgets/crex_text_field.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends HookConsumerWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usernameCtrl = useTextEditingController();
    final emailCtrl = useTextEditingController();
    final phoneCtrl = useTextEditingController();
    final passCtrl = useTextEditingController();
    final confirmCtrl = useTextEditingController();
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final selectedRole = useState(AppConstants.playerRoles.first);
    final isLoading = ref.watch(authStateNotifierProvider).isLoading;

    ref.listen(authStateNotifierProvider, (_, next) {
      next.whenOrNull(
        error: (e, __) => _showError(context, e.toString()),
      );
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),

                FadeInDown(
                  duration: const Duration(milliseconds: 500),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Join the game', style: AppTypography.displayMedium),
                      const SizedBox(height: 8),
                      Text(
                        'Create your player profile and start scoring',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                FadeInUp(
                  delay: const Duration(milliseconds: 150),
                  duration: const Duration(milliseconds: 500),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CrexTextField(
                        label: 'Username',
                        hint: 'yourname123',
                        controller: usernameCtrl,
                        prefixIcon: Icons.person_outline_rounded,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Username required';
                          if (v.length < 3) return 'Min 3 characters';
                          if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(v)) {
                            return 'Only letters, numbers, underscores';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CrexTextField(
                        label: 'Email',
                        hint: 'you@example.com',
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icons.email_outlined,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Email required';
                          if (!v.contains('@')) return 'Enter a valid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CrexTextField(
                        label: 'Phone Number (optional)',
                        hint: '+91 98765 43210',
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        prefixIcon: Icons.phone_outlined,
                      ),
                      const SizedBox(height: 16),

                      // Role selector
                      Text(
                        'Player Role',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppConstants.playerRoles.map((role) {
                          final selected = selectedRole.value == role;
                          return GestureDetector(
                            onTap: () => selectedRole.value = role,
                            child: AnimatedContainer(
                              duration: AppConstants.fastAnimation,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primaryAccent.withOpacity(0.15)
                                    : AppColors.cardBackgroundElevated,
                                borderRadius: BorderRadius.circular(AppConstants.chipRadius),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primaryAccent
                                      : AppColors.divider,
                                  width: selected ? 1.5 : 0.5,
                                ),
                              ),
                              child: Text(
                                role,
                                style: AppTypography.labelMedium.copyWith(
                                  color: selected
                                      ? AppColors.primaryAccent
                                      : AppColors.textSecondary,
                                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 16),
                      CrexTextField(
                        label: 'Password',
                        hint: 'Min 8 characters',
                        controller: passCtrl,
                        obscureText: true,
                        prefixIcon: Icons.lock_outline_rounded,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Password required';
                          if (v.length < 8) return 'Minimum 8 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CrexTextField(
                        label: 'Confirm Password',
                        controller: confirmCtrl,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        prefixIcon: Icons.lock_outline_rounded,
                        validator: (v) {
                          if (v != passCtrl.text) return 'Passwords do not match';
                          return null;
                        },
                        onSubmitted: (_) => _submit(
                          context, ref, formKey,
                          usernameCtrl, emailCtrl, passCtrl, phoneCtrl, selectedRole.value,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                FadeInUp(
                  delay: const Duration(milliseconds: 300),
                  child: CrexButton(
                    label: 'Create Account',
                    isLoading: isLoading,
                    onPressed: () => _submit(
                      context, ref, formKey,
                      usernameCtrl, emailCtrl, passCtrl, phoneCtrl, selectedRole.value,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                FadeInUp(
                  delay: const Duration(milliseconds: 350),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.login),
                          child: Text(
                            'Sign In',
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
    TextEditingController usernameCtrl,
    TextEditingController emailCtrl,
    TextEditingController passCtrl,
    TextEditingController phoneCtrl,
    String role,
  ) {
    if (!formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    ref.read(authStateNotifierProvider.notifier).register(
          username: usernameCtrl.text.trim(),
          email: emailCtrl.text.trim(),
          password: passCtrl.text,
          phone: phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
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
