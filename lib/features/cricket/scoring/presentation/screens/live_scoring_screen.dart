import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:animate_do/animate_do.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../shared/widgets/crex_badge.dart';
import '../../../matches/domain/entities/match.dart';
import '../providers/scoring_provider.dart';
import '../widgets/score_button.dart';
import '../widgets/current_players_panel.dart';
import '../widgets/over_summary_strip.dart';
import '../widgets/scorecard_sheet.dart';

class LiveScoringScreen extends HookConsumerWidget {
  final String matchId;

  const LiveScoringScreen({super.key, required this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final match = ref.watch(scoringNotifierProvider);
    final notifier = ref.read(scoringNotifierProvider.notifier);
    final showWicketDialog = useState(false);
    final lastScored = useState<int?>(null);

    if (match == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
      );
    }

    final innings = _currentInnings(match);
    final target = match.firstInnings != null &&
            match.battingTeamId == match.team2Id
        ? match.firstInnings!.runs + 1
        : null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // ── Sticky Scoring Header ─────────────────────────────────────
              _ScoringHeader(
                match: match,
                innings: innings,
                target: target,
                crr: notifier.currentRunRate,
                rrr: target != null ? notifier.requiredRunRate : null,
              ),

              // ── Scrollable content ────────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),

                      // Over summary strip
                      if (innings != null)
                        OverSummaryStrip(balls: innings.balls.reversed
                            .take(6)
                            .toList()
                            .reversed
                            .toList()),

                      const SizedBox(height: 12),

                      // Current players
                      if (innings != null)
                        CurrentPlayersPanel(innings: innings),

                      const SizedBox(height: 16),

                      // ── Run buttons ───────────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            Row(children: [
                              ScoreButton(
                                label: '0',
                                color: AppColors.dot,
                                onTap: () => _recordRun(ref, notifier, 0, lastScored),
                              ),
                              const SizedBox(width: 8),
                              ScoreButton(
                                label: '1',
                                color: AppColors.textSecondary,
                                onTap: () => _recordRun(ref, notifier, 1, lastScored),
                              ),
                              const SizedBox(width: 8),
                              ScoreButton(
                                label: '2',
                                color: AppColors.textSecondary,
                                onTap: () => _recordRun(ref, notifier, 2, lastScored),
                              ),
                              const SizedBox(width: 8),
                              ScoreButton(
                                label: '3',
                                color: AppColors.textSecondary,
                                onTap: () => _recordRun(ref, notifier, 3, lastScored),
                              ),
                            ]),
                            const SizedBox(height: 8),
                            Row(children: [
                              ScoreButton(
                                label: '4',
                                color: AppColors.boundary4,
                                isAccent: true,
                                onTap: () => _recordRun(ref, notifier, 4, lastScored),
                              ),
                              const SizedBox(width: 8),
                              ScoreButton(
                                label: '6',
                                color: AppColors.boundary6,
                                isAccent: true,
                                onTap: () => _recordRun(ref, notifier, 6, lastScored),
                              ),
                              const SizedBox(width: 8),
                              ScoreButton(
                                label: 'W',
                                color: AppColors.wicket,
                                isAccent: true,
                                onTap: () => showWicketDialog.value = true,
                              ),
                            ]),
                            const SizedBox(height: 8),
                            // Extras row
                            Row(children: [
                              ScoreButton(
                                label: 'WD',
                                sublabel: 'Wide',
                                color: AppColors.wide,
                                size: ScoreButtonSize.small,
                                onTap: () => notifier.recordBall(runs: 0, isWide: true),
                              ),
                              const SizedBox(width: 8),
                              ScoreButton(
                                label: 'NB',
                                sublabel: 'No Ball',
                                color: AppColors.noBall,
                                size: ScoreButtonSize.small,
                                onTap: () => notifier.recordBall(runs: 0, isNoBall: true),
                              ),
                              const SizedBox(width: 8),
                              ScoreButton(
                                label: 'B',
                                sublabel: 'Bye',
                                color: AppColors.textSecondary,
                                size: ScoreButtonSize.small,
                                onTap: () => notifier.recordBall(runs: 1, isBye: true),
                              ),
                              const SizedBox(width: 8),
                              ScoreButton(
                                label: 'LB',
                                sublabel: 'Leg Bye',
                                color: AppColors.textSecondary,
                                size: ScoreButtonSize.small,
                                onTap: () => notifier.recordBall(runs: 1, isLegBye: true),
                              ),
                            ]),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Action bar ────────────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(children: [
                          Expanded(
                            child: _ActionChip(
                              icon: Icons.undo_rounded,
                              label: 'Undo',
                              onTap: () {
                                HapticFeedback.lightImpact();
                                notifier.undoLastBall();
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ActionChip(
                              icon: Icons.sync_alt_rounded,
                              label: 'Rotate',
                              onTap: () {
                                HapticFeedback.lightImpact();
                                notifier.rotateStrike();
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ActionChip(
                              icon: Icons.list_alt_rounded,
                              label: 'Scorecard',
                              onTap: () => _showScorecard(context, match),
                            ),
                          ),
                        ]),
                      ),

                      const SizedBox(height: 16),

                      // ── Fall of Wickets ───────────────────────────────────
                      if (innings != null && innings.fallOfWickets.isNotEmpty)
                        _FallOfWicketsPanel(innings: innings),

                      const SizedBox(height: 16),

                      // ── Partnership ───────────────────────────────────────
                      if (innings != null && innings.partnerships.isNotEmpty)
                        _PartnershipPanel(innings: innings),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Wicket dialog
        floatingActionButton: showWicketDialog.value
            ? null
            : null,
      ),
    );
  }

  Innings? _currentInnings(CricketMatch match) {
    if (match.battingTeamId == match.team1Id) return match.firstInnings;
    return match.secondInnings;
  }

  Future<void> _recordRun(
    WidgetRef ref,
    ScoringNotifier notifier,
    int runs,
    ValueNotifier<int?> lastScored,
  ) async {
    HapticFeedback.lightImpact();
    lastScored.value = runs;
    await notifier.recordBall(runs: runs);
  }

  void _showScorecard(BuildContext context, CricketMatch match) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ScorecardSheet(match: match),
    );
  }
}

// ── Sticky Header ─────────────────────────────────────────────────────────────
class _ScoringHeader extends StatelessWidget {
  final CricketMatch match;
  final Innings? innings;
  final int? target;
  final double crr;
  final double? rrr;

  const _ScoringHeader({
    required this.match,
    required this.innings,
    required this.target,
    required this.crr,
    this.rrr,
  });

  @override
  Widget build(BuildContext context) {
    final score = innings?.runs ?? 0;
    final wickets = innings?.wickets ?? 0;
    final overs = innings != null
        ? '${innings!.ballsBowled ~/ 6}.${innings!.ballsBowled % 6}'
        : '0.0';

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: Column(
        children: [
          // App bar row
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
            child: Row(children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${match.team1Name} vs ${match.team2Name}',
                      style: AppTypography.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${match.type.name.toUpperCase()} · ${match.overs} Overs',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const LiveIndicator(),
            ]),
          ),

          // Main score
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              // Team scoring
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$score',
                      style: AppTypography.scoreHero,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 4),
                      child: Text(
                        '/$wickets',
                        style: AppTypography.scoreMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Right info
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    overs,
                    style: AppTypography.headingMedium,
                  ),
                  Text('OVERS', style: AppTypography.statLabel),
                ],
              ),
            ]),
          ),

          // Stats row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(children: [
              _HeaderStat(label: 'CRR', value: crr.toStringAsFixed(2)),
              if (target != null) ...[
                const SizedBox(width: 20),
                _HeaderStat(
                  label: 'Target',
                  value: target.toString(),
                  color: AppColors.secondaryAccent,
                ),
                const SizedBox(width: 20),
                _HeaderStat(
                  label: 'Need',
                  value: '${(target! - score).clamp(0, target!)}',
                  color: (target! - score) < 20
                      ? AppColors.error
                      : AppColors.textPrimary,
                ),
                if (rrr != null) ...[
                  const SizedBox(width: 20),
                  _HeaderStat(
                    label: 'RRR',
                    value: rrr!.toStringAsFixed(2),
                    color: rrr! > crr ? AppColors.error : AppColors.primaryAccent,
                  ),
                ],
              ],
            ]),
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _HeaderStat({
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.statLabel),
        Text(
          value,
          style: AppTypography.labelLarge.copyWith(
            color: color ?? AppColors.textPrimary,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.cardBackgroundElevated,
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 16),
            const SizedBox(width: 6),
            Text(label, style: AppTypography.labelMedium),
          ],
        ),
      ),
    );
  }
}

class _FallOfWicketsPanel extends StatelessWidget {
  final Innings innings;
  const _FallOfWicketsPanel({required this.innings});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fall of Wickets', style: AppTypography.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: innings.fallOfWickets.map((fow) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.wicket.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.wicket.withOpacity(0.2)),
                ),
                child: Text(
                  '${fow.wicketNumber}-${fow.runs} (${fow.batsman}, ${fow.over})',
                  style: AppTypography.caption.copyWith(color: AppColors.wicket),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _PartnershipPanel extends StatelessWidget {
  final Innings innings;
  const _PartnershipPanel({required this.innings});

  @override
  Widget build(BuildContext context) {
    if (innings.partnerships.isEmpty) return const SizedBox.shrink();
    final current = innings.partnerships.last;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Row(children: [
          const Icon(Icons.handshake_outlined, color: AppColors.secondaryAccent, size: 18),
          const SizedBox(width: 10),
          Text('Partnership:', style: AppTypography.labelMedium),
          const SizedBox(width: 8),
          Text(
            '${current.runs} (${current.balls})',
            style: AppTypography.labelLarge.copyWith(color: AppColors.secondaryAccent),
          ),
          const Spacer(),
          Text(
            '${current.batter1Name} & ${current.batter2Name}',
            style: AppTypography.caption,
          ),
        ]),
      ),
    );
  }
}
