import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/crex_button.dart';
import '../../../../shared/widgets/crex_text_field.dart';

class CreateTournamentScreen extends HookWidget {
  const CreateTournamentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nameCtrl = useTextEditingController();
    final venueCtrl = useTextEditingController();
    final descCtrl = useTextEditingController();
    final format = useState('League + Knockout');
    final isLoading = useState(false);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Tournament')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CrexTextField(label: 'Tournament Name', controller: nameCtrl, prefixIcon: Icons.emoji_events_outlined),
          const SizedBox(height: 16),
          CrexTextField(label: 'Venue (optional)', controller: venueCtrl, prefixIcon: Icons.location_on_outlined),
          const SizedBox(height: 16),
          CrexTextField(label: 'Description', controller: descCtrl, maxLines: 3),
          const SizedBox(height: 20),
          Text('Format', style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: ['League + Knockout', 'League Only', 'Knockout', 'Round Robin'].map((f) {
            final sel = format.value == f;
            return GestureDetector(
              onTap: () => format.value = f,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: sel ? AppColors.primaryAccent.withOpacity(0.12) : AppColors.cardBackgroundElevated,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: sel ? AppColors.primaryAccent : AppColors.divider, width: sel ? 1.5 : 0.5),
                ),
                child: Text(f, style: AppTypography.labelMedium.copyWith(color: sel ? AppColors.primaryAccent : AppColors.textSecondary)),
              ),
            );
          }).toList()),
          const SizedBox(height: 40),
          CrexButton(
            label: 'Create Tournament',
            isLoading: isLoading.value,
            leadingIcon: Icons.emoji_events_rounded,
            onPressed: () async {
              isLoading.value = true;
              await Future.delayed(const Duration(seconds: 1));
              isLoading.value = false;
              if (context.mounted) context.pop();
            },
          ),
        ]),
      ),
    );
  }
}
