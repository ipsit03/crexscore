import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../shared/widgets/crex_badge.dart';
import '../../../../../shared/widgets/crex_button.dart';
import '../../../../../shared/widgets/loading_shimmer.dart';
import '../../domain/entities/match.dart';
import '../providers/matches_provider.dart';
import '../../../../cricket/scoring/presentation/widgets/scorecard_sheet.dart';

class MatchDetailScreen extends ConsumerWidget {
  final String matchId;
  const MatchDetailScreen({super.key, required this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchAsync = ref.watch(matchByIdProvider(matchId));

    return Scaffold(
      body: matchAsync.when(
        loading: () => const CustomScrollView(
          slivers: [
            SliverAppBar(title: Text('Match')),
            SliverToBoxAdapter(child: Padding(
              padding: EdgeInsets.all(16),
              child: CrexShimmer(height: 200, borderRadius: 16),
            )),
          ],
        ),
        error: (e, _) => Scaffold(
          appBar: AppBar(title: const Text('Match')),
          body: Center(child: Text(e.toString())),
        ),
        data: (match) => _MatchDetailBody(match: match),
      ),
    );
  }
}

class _MatchDetailBody extends StatelessWidget {
  final CricketMatch match;
  const _MatchDetailBody({required this.match});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: Text('${match.team1Name} vs ${match.team2Name}'),
          pinned: true,
          actions: [
            if (match.status == MatchStatus.live)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: TextButton.icon(
                  onPressed: () => context.push('/cricket/match/${match.id}/scoring'),
                  icon: const Icon(Icons.radio_button_checked, size: 14, color: AppColors.liveIndicator),
                  label: const Text('Score'),
                ),
              ),
          ],
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero score card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1A2E1A), Color(0xFF0D1F2D)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider, width: 0.5),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _TeamScoreBlock(
                            name: match.team1Name,
                            innings: match.firstInnings,
                            isWinner: match.result?.startsWith(match.team1Name) ?? false,
                          ),
                          Column(children: [
                            Text('vs', style: AppTypography.headingSmall.copyWith(color: AppColors.textSecondary)),
                            const SizedBox(height: 4),
                            Text(
                              '${match.type.name.toUpperCase()} · ${match.overs} ov',
                              style: AppTypography.caption,
                            ),
                          ]),
                          _TeamScoreBlock(
                            name: match.team2Name,
                            innings: match.secondInnings,
                            isWinner: match.result?.startsWith(match.team2Name) ?? false,
                            alignRight: true,
                          ),
                        ],
                      ),
                      if (match.result != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryAccent.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            match.result!,
                            textAlign: TextAlign.center,
                            style: AppTypography.labelLarge.copyWith(color: AppColors.primaryAccent),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Toss info
                if (match.tossWinnerId != null)
                  _InfoRow(
                    icon: Icons.flip_rounded,
                    label: 'Toss',
                    value: '${match.tossDecision?.name.toUpperCase() ?? ''}',
                  ),

                if (match.venue != null)
                  _InfoRow(icon: Icons.location_on_outlined, label: 'Venue', value: match.venue!),

                if (match.playerOfMatchName != null)
                  _InfoRow(
                    icon: Icons.military_tech_rounded,
                    label: 'Player of Match',
                    value: match.playerOfMatchName!,
                    valueColor: AppColors.badgeGold,
                  ),

                const SizedBox(height: 20),

                // Action buttons
                if (match.status == MatchStatus.live ||
                    match.status == MatchStatus.completed) ...[
                  CrexButton(
                    label: 'View Full Scorecard',
                    variant: CrexButtonVariant.outlined,
                    leadingIcon: Icons.list_alt_rounded,
                    onPressed: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => ScorecardSheet(match: match),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                if (match.status == MatchStatus.live)
                  CrexButton(
                    label: 'Continue Scoring',
                    leadingIcon: Icons.radio_button_checked,
                    onPressed: () => context.push('/cricket/match/${match.id}/scoring'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TeamScoreBlock extends StatelessWidget {
  final String name;
  final Innings? innings;
  final bool isWinner;
  final bool alignRight;

  const _TeamScoreBlock({
    required this.name,
    this.innings,
    this.isWinner = false,
    this.alignRight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isWinner && !alignRight) ...[
              const Icon(Icons.emoji_events_rounded, color: AppColors.badgeGold, size: 14),
              const SizedBox(width: 4),
            ],
            Text(name, style: AppTypography.labelLarge, maxLines: 1),
            if (isWinner && alignRight) ...[
              const SizedBox(width: 4),
              const Icon(Icons.emoji_events_rounded, color: AppColors.badgeGold, size: 14),
            ],
          ],
        ),
        const SizedBox(height: 4),
        if (innings != null)
          Text(
            '${innings!.runs}/${innings!.wickets}',
            style: AppTypography.scoreLarge.copyWith(fontSize: 28),
          )
        else
          Text('–', style: AppTypography.scoreLarge.copyWith(fontSize: 28, color: AppColors.textDisabled)),
        if (innings != null)
          Text(
            '(${innings!.ballsBowled ~/ 6}.${innings!.ballsBowled % 6} ov)',
            style: AppTypography.caption,
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({required this.icon, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Icon(icon, color: AppColors.textSecondary, size: 16),
        const SizedBox(width: 8),
        Text('$label: ', style: AppTypography.bodySmall),
        Text(
          value,
          style: AppTypography.labelLarge.copyWith(
            color: valueColor ?? AppColors.textPrimary,
            fontSize: 13,
          ),
        ),
      ]),
    );
  }
}
