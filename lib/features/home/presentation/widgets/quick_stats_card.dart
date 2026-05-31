import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/crex_card.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../providers/home_provider.dart';

class QuickStatsCard extends ConsumerWidget {
  const QuickStatsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(myQuickStatsProvider);

    return statsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: CrexShimmer(height: 120, borderRadius: 16),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (stats) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: CrexGradientCard(
          gradientColors: const [Color(0xFF1A2E1A), Color(0xFF0D1F2D)],
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primaryAccent.withOpacity(0.3),
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.trending_up_rounded,
                          color: AppColors.primaryAccent,
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'YOUR STATS',
                          style: AppTypography.overline.copyWith(
                            color: AppColors.primaryAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StatItem(
                    value: stats.matchesPlayed.toString(),
                    label: 'MATCHES',
                    color: AppColors.primaryAccent,
                  ),
                  _Divider(),
                  _StatItem(
                    value: stats.totalRuns.toString(),
                    label: 'RUNS',
                    color: AppColors.secondaryAccent,
                  ),
                  _Divider(),
                  _StatItem(
                    value: stats.wickets.toString(),
                    label: 'WICKETS',
                    color: AppColors.error,
                  ),
                  _Divider(),
                  _StatItem(
                    value: stats.battingAverage.toStringAsFixed(1),
                    label: 'AVG',
                    color: AppColors.tertiaryAccent,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _SmallStat(
                    label: 'Strike Rate',
                    value: stats.strikeRate.toStringAsFixed(1),
                  ),
                  _SmallStat(
                    label: 'Highest',
                    value: stats.highestScore.toString(),
                  ),
                  _SmallStat(
                    label: 'Best Bowling',
                    value: stats.bestBowling,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatItem({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.statValue.copyWith(color: color),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.statLabel),
      ],
    );
  }
}

class _SmallStat extends StatelessWidget {
  final String label;
  final String value;

  const _SmallStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(fontSize: 10),
        ),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 0.5,
        height: 32,
        color: AppColors.divider,
      );
}
