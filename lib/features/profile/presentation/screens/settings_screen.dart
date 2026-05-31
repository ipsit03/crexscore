import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/crex_button.dart';
import '../../../../shared/widgets/crex_text_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SettingsScreen extends HookConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(title: 'Account'),
          _SettingsTile(
            icon: Icons.person_outline_rounded,
            title: 'Edit Profile',
            subtitle: 'Change name, photo, bio',
            onTap: () => context.push('/profile/edit'),
          ),
          _SettingsTile(
            icon: Icons.email_outlined,
            title: 'Email',
            subtitle: user?.email ?? '',
            onTap: () => _showChangeEmailSheet(context, ref),
          ),
          _SettingsTile(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            subtitle: user?.phone ?? 'Not set',
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.lock_outline_rounded,
            title: 'Change Password',
            onTap: () => _showChangePasswordSheet(context, ref),
          ),

          const SizedBox(height: 20),
          _Section(title: 'Preferences'),
          _SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Manage alerts',
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy',
            subtitle: 'Control who sees your profile',
            onTap: () {},
          ),
          _SettingsToggle(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            subtitle: 'Always on for CrexScore',
            value: true,
            onChanged: (_) {}, // dark-mode only app
          ),

          const SizedBox(height: 20),
          _Section(title: 'About'),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: 'App Version',
            subtitle: '1.0.0',
            onTap: null,
          ),
          _SettingsTile(
            icon: Icons.description_outlined,
            title: 'Terms & Privacy Policy',
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.help_outline_rounded,
            title: 'Help & Support',
            onTap: () {},
          ),

          const SizedBox(height: 32),
          CrexButton(
            label: 'Sign Out',
            variant: CrexButtonVariant.danger,
            onPressed: () => _confirmLogout(context, ref),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  void _showChangeEmailSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ChangeEmailSheet(),
    );
  }

  void _showChangePasswordSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _ChangePasswordSheet(),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authStateNotifierProvider.notifier).logout();
            },
            child: const Text('Sign Out', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section({required this.title});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          title.toUpperCase(),
          style: AppTypography.overline.copyWith(color: AppColors.primaryAccent),
        ),
      );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.textSecondary, size: 20),
      ),
      title: Text(title, style: AppTypography.bodyMedium),
      subtitle: subtitle != null
          ? Text(subtitle!, style: AppTypography.caption)
          : null,
      trailing: onTap != null
          ? const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 18)
          : null,
      onTap: onTap,
    );
  }
}

class _SettingsToggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsToggle({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.textSecondary, size: 20),
      ),
      title: Text(title, style: AppTypography.bodyMedium),
      subtitle: subtitle != null ? Text(subtitle!, style: AppTypography.caption) : null,
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}

class _ChangeEmailSheet extends HookWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = useTextEditingController();
    return Padding(
      padding: EdgeInsets.only(
        left: 16, right: 16, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Change Email', style: AppTypography.headingMedium),
          const SizedBox(height: 20),
          CrexTextField(
            label: 'New Email',
            controller: ctrl,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
          ),
          const SizedBox(height: 16),
          CrexButton(label: 'Update Email', onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}

class _ChangePasswordSheet extends HookWidget {
  const _ChangePasswordSheet();

  @override
  Widget build(BuildContext context) {
    final currentCtrl = useTextEditingController();
    final newCtrl = useTextEditingController();
    final confirmCtrl = useTextEditingController();

    return Padding(
      padding: EdgeInsets.only(
        left: 16, right: 16, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Change Password', style: AppTypography.headingMedium),
          const SizedBox(height: 20),
          CrexTextField(
            label: 'Current Password',
            controller: currentCtrl,
            obscureText: true,
            prefixIcon: Icons.lock_outline_rounded,
          ),
          const SizedBox(height: 12),
          CrexTextField(
            label: 'New Password',
            controller: newCtrl,
            obscureText: true,
            prefixIcon: Icons.lock_reset_rounded,
          ),
          const SizedBox(height: 12),
          CrexTextField(
            label: 'Confirm New Password',
            controller: confirmCtrl,
            obscureText: true,
            textInputAction: TextInputAction.done,
            prefixIcon: Icons.lock_outline_rounded,
          ),
          const SizedBox(height: 16),
          CrexButton(label: 'Update Password', onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}
