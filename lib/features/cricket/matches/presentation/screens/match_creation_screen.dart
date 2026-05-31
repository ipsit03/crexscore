import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../shared/widgets/crex_button.dart';
import '../../domain/entities/match.dart';

class MatchCreationScreen extends HookConsumerWidget {
  const MatchCreationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = useState(0);
    final matchType = useState(MatchType.t20);
    final customOvers = useState(20);
    final tossWinner = useState<String?>(null);
    final tossDecision = useState<TossDecision?>(null);

    final steps = ['Teams', 'Match Type', 'Toss', 'Review'];

    return Scaffold(
      appBar: AppBar(
        title: Text('New Match — ${steps[step.value]}'),
        leading: step.value > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded),
                onPressed: () => step.value--,
              )
            : IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => context.pop(),
              ),
      ),
      body: Column(
        children: [
          // Progress
          _StepIndicator(current: step.value, total: steps.length),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: switch (step.value) {
                0 => _TeamsStep(),
                1 => _MatchTypeStep(
                    selected: matchType.value,
                    customOvers: customOvers.value,
                    onTypeChanged: (t) => matchType.value = t,
                    onOversChanged: (o) => customOvers.value = o,
                  ),
                2 => _TossStep(
                    tossWinner: tossWinner.value,
                    tossDecision: tossDecision.value,
                    onWinnerChanged: (w) => tossWinner.value = w,
                    onDecisionChanged: (d) => tossDecision.value = d,
                  ),
                _ => _ReviewStep(
                    matchType: matchType.value,
                    overs: customOvers.value,
                    tossDecision: tossDecision.value,
                  ),
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: CrexButton(
              label: step.value < steps.length - 1 ? 'Continue' : 'Start Match',
              onPressed: () {
                if (step.value < steps.length - 1) {
                  step.value++;
                } else {
                  _createMatch(context, matchType.value, customOvers.value);
                }
              },
              leadingIcon: step.value == steps.length - 1 ? Icons.sports_cricket_rounded : null,
            ),
          ),
        ],
      ),
    );
  }

  void _createMatch(BuildContext context, MatchType type, int overs) {
    // TODO: call matches API and navigate to scoring
    context.pop();
  }
}

class _StepIndicator extends StatelessWidget {
  final int current;
  final int total;
  const _StepIndicator({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: List.generate(total, (i) {
          final done = i < current;
          final active = i == current;
          return Expanded(
            child: Row(children: [
              Expanded(
                child: AnimatedContainer(
                  duration: AppConstants.normalAnimation,
                  height: 4,
                  decoration: BoxDecoration(
                    color: done || active ? AppColors.primaryAccent : AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (i < total - 1) const SizedBox(width: 4),
            ]),
          );
        }),
      ),
    );
  }
}

class _TeamsStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Teams', style: AppTypography.headingMedium),
        const SizedBox(height: 8),
        Text('Choose the two teams playing this match.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 24),
        _TeamSelector(label: 'Team 1 (Batting First)'),
        const SizedBox(height: 16),
        _TeamSelector(label: 'Team 2'),
      ],
    );
  }
}

class _TeamSelector extends StatelessWidget {
  final String label;
  const _TeamSelector({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: AppColors.divider, width: 0.5),
      ),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.group_outlined, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary))),
        const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
      ]),
    );
  }
}

class _MatchTypeStep extends StatelessWidget {
  final MatchType selected;
  final int customOvers;
  final ValueChanged<MatchType> onTypeChanged;
  final ValueChanged<int> onOversChanged;

  const _MatchTypeStep({
    required this.selected,
    required this.customOvers,
    required this.onTypeChanged,
    required this.onOversChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Match Type', style: AppTypography.headingMedium),
        const SizedBox(height: 20),
        ...MatchType.values.map((type) {
          final isSelected = type == selected;
          final overs = switch (type) {
            MatchType.t10 => 10,
            MatchType.t20 => 20,
            MatchType.odi => 50,
            MatchType.custom => customOvers,
          };
          return GestureDetector(
            onTap: () => onTypeChanged(type),
            child: AnimatedContainer(
              duration: AppConstants.fastAnimation,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryAccent.withOpacity(0.08) : AppColors.cardBackground,
                borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                border: Border.all(
                  color: isSelected ? AppColors.primaryAccent : AppColors.divider,
                  width: isSelected ? 1.5 : 0.5,
                ),
              ),
              child: Row(children: [
                Icon(
                  Icons.sports_cricket_rounded,
                  color: isSelected ? AppColors.primaryAccent : AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    type.name.toUpperCase(),
                    style: AppTypography.labelLarge.copyWith(
                      color: isSelected ? AppColors.primaryAccent : AppColors.textPrimary,
                    ),
                  ),
                  if (type != MatchType.custom)
                    Text('$overs overs', style: AppTypography.caption),
                ]),
                if (isSelected && type == MatchType.custom) ...[
                  const Spacer(),
                  Row(children: [
                    IconButton(
                      icon: const Icon(Icons.remove_rounded, size: 18),
                      onPressed: () => onOversChanged((customOvers - 1).clamp(1, 99)),
                    ),
                    Text('$customOvers', style: AppTypography.labelLarge),
                    IconButton(
                      icon: const Icon(Icons.add_rounded, size: 18),
                      onPressed: () => onOversChanged((customOvers + 1).clamp(1, 99)),
                    ),
                  ]),
                ],
              ]),
            ),
          );
        }),
      ],
    );
  }
}

class _TossStep extends StatelessWidget {
  final String? tossWinner;
  final TossDecision? tossDecision;
  final ValueChanged<String?> onWinnerChanged;
  final ValueChanged<TossDecision?> onDecisionChanged;

  const _TossStep({
    this.tossWinner,
    this.tossDecision,
    required this.onWinnerChanged,
    required this.onDecisionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Toss', style: AppTypography.headingMedium),
        const SizedBox(height: 8),
        Text('Who won the toss?', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 24),
        for (final team in ['Team 1', 'Team 2'])
          GestureDetector(
            onTap: () => onWinnerChanged(team),
            child: AnimatedContainer(
              duration: AppConstants.fastAnimation,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tossWinner == team ? AppColors.primaryAccent.withOpacity(0.08) : AppColors.cardBackground,
                borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                border: Border.all(
                  color: tossWinner == team ? AppColors.primaryAccent : AppColors.divider,
                  width: tossWinner == team ? 1.5 : 0.5,
                ),
              ),
              child: Text(team, style: AppTypography.labelLarge),
            ),
          ),
        if (tossWinner != null) ...[
          const SizedBox(height: 20),
          Text('Chose to...', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: GestureDetector(
                onTap: () => onDecisionChanged(TossDecision.bat),
                child: AnimatedContainer(
                  duration: AppConstants.fastAnimation,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: tossDecision == TossDecision.bat ? AppColors.primaryAccent.withOpacity(0.08) : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                    border: Border.all(
                      color: tossDecision == TossDecision.bat ? AppColors.primaryAccent : AppColors.divider,
                    ),
                  ),
                  child: Column(children: [
                    const Icon(Icons.sports_cricket_rounded, color: AppColors.primaryAccent),
                    const SizedBox(height: 4),
                    const Text('BAT', style: TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () => onDecisionChanged(TossDecision.field),
                child: AnimatedContainer(
                  duration: AppConstants.fastAnimation,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: tossDecision == TossDecision.field ? AppColors.secondaryAccent.withOpacity(0.08) : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                    border: Border.all(
                      color: tossDecision == TossDecision.field ? AppColors.secondaryAccent : AppColors.divider,
                    ),
                  ),
                  child: Column(children: [
                    const Icon(Icons.track_changes_rounded, color: AppColors.secondaryAccent),
                    const SizedBox(height: 4),
                    const Text('FIELD', style: TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
          ]),
        ],
      ],
    );
  }
}

class _ReviewStep extends StatelessWidget {
  final MatchType matchType;
  final int overs;
  final TossDecision? tossDecision;

  const _ReviewStep({required this.matchType, required this.overs, this.tossDecision});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ready to Start', style: AppTypography.headingMedium),
        const SizedBox(height: 20),
        _ReviewRow('Match Type', matchType.name.toUpperCase()),
        _ReviewRow('Overs', overs.toString()),
        if (tossDecision != null)
          _ReviewRow('Toss Decision', tossDecision!.name.toUpperCase()),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final String label;
  final String value;
  const _ReviewRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Text('$label:', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          const SizedBox(width: 8),
          Text(value, style: AppTypography.labelLarge),
        ]),
      );
}
