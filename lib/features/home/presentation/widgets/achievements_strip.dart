import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/crex_badge.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class AchievementsStrip extends ConsumerWidget {
  const AchievementsStrip({super.key});

  static const _allBadges = [
    AppConstants.achievementMVP,
    AppConstants.achievementCentury,
    AppConstants.achievementHalfCentury,
    AppConstants.achievementFiveWickets,
    AppConstants.achievementWinningCaptain,
    AppConstants.achievementOrangeCap,
    AppConstants.achievementPurpleCap,
    AppConstants.achievementHattrick,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final earned = user?.achievements ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Achievements', style: AppTypography.headingSmall),
              Text(
                '${earned.length}/${_allBadges.length}',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.primaryAccent,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _allBadges.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (_, i) {
              final id = _allBadges[i];
              return AchievementBadge.fromId(
                id,
                earned: earned.contains(id),
                size: 52,
              );
            },
          ),
        ),
      ],
    );
  }
}
