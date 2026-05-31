import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/crex_button.dart';
import '../../../../shared/widgets/crex_text_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class EditProfileScreen extends HookConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final usernameCtrl = useTextEditingController(text: user?.username);
    final bioCtrl = useTextEditingController(text: user?.bio);
    final phoneCtrl = useTextEditingController(text: user?.phone);
    final selectedRole = useState(user?.role ?? AppConstants.playerRoles.first);
    final isLoading = useState(false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: isLoading.value ? null : () => _save(context, ref, isLoading, usernameCtrl, bioCtrl, phoneCtrl, selectedRole.value),
              child: const Text('Save'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar picker
            GestureDetector(
              onTap: () => _pickImage(context),
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.primaryGradient,
                      border: Border.all(
                        color: AppColors.primaryAccent.withOpacity(0.4),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        user?.username.isNotEmpty == true
                            ? user!.username[0].toUpperCase()
                            : 'C',
                        style: AppTypography.displayLarge.copyWith(color: AppColors.textInverse),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryAccent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_rounded, color: AppColors.textInverse, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text('Tap to change photo', style: AppTypography.caption),
            const SizedBox(height: 32),

            CrexTextField(
              label: 'Username',
              controller: usernameCtrl,
              prefixIcon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 16),
            CrexTextField(
              label: 'Bio',
              hint: 'Tell the world about your cricket journey...',
              controller: bioCtrl,
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            CrexTextField(
              label: 'Phone',
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              prefixIcon: Icons.phone_outlined,
            ),
            const SizedBox(height: 20),

            // Role selector
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Player Role', style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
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
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primaryAccent.withOpacity(0.15)
                          : AppColors.cardBackgroundElevated,
                      borderRadius: BorderRadius.circular(AppConstants.chipRadius),
                      border: Border.all(
                        color: selected ? AppColors.primaryAccent : AppColors.divider,
                        width: selected ? 1.5 : 0.5,
                      ),
                    ),
                    child: Text(
                      role,
                      style: AppTypography.labelMedium.copyWith(
                        color: selected ? AppColors.primaryAccent : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 40),
            CrexButton(
              label: 'Save Changes',
              isLoading: isLoading.value,
              onPressed: () => _save(context, ref, isLoading, usernameCtrl, bioCtrl, phoneCtrl, selectedRole.value),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();
    await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    // TODO: upload to Cloudinary and update user
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    ValueNotifier<bool> isLoading,
    TextEditingController usernameCtrl,
    TextEditingController bioCtrl,
    TextEditingController phoneCtrl,
    String role,
  ) async {
    isLoading.value = true;
    try {
      // TODO: call update profile API
      await Future.delayed(const Duration(seconds: 1));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated!'), backgroundColor: AppColors.primaryAccent),
        );
        Navigator.pop(context);
      }
    } finally {
      isLoading.value = false;
    }
  }
}
