import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../matches/domain/entities/match.dart';

class ScorecardSheet extends StatelessWidget {
  final CricketMatch match;

  const ScorecardSheet({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textDisabled,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(children: [
                Text('Scorecard', style: AppTypography.headingMedium),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                  color: AppColors.textSecondary,
                ),
              ]),
            ),

            const Divider(color: AppColors.divider, height: 0.5),

            // Tabs
            Expanded(
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    const TabBar(
                      tabs: [
                        Tab(text: '1st Innings'),
                        Tab(text: '2nd Innings'),
                      ],
                      labelColor: AppColors.primaryAccent,
                      unselectedLabelColor: AppColors.textSecondary,
                      indicatorColor: AppColors.primaryAccent,
                      dividerColor: AppColors.divider,
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _InningsScorecard(innings: match.firstInnings),
                          _InningsScorecard(innings: match.secondInnings),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InningsScorecard extends StatelessWidget {
  final Innings? innings;

  const _InningsScorecard({required this.innings});

  @override
  Widget build(BuildContext context) {
    if (innings == null) {
      return Center(
        child: Text(
          'Innings not started',
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Score summary
          _SummaryRow(innings: innings!),
          const SizedBox(height: 16),

          // Batting
          Text('BATTING', style: AppTypography.overline.copyWith(color: AppColors.primaryAccent)),
          const SizedBox(height: 8),
          _BattingTable(batters: innings!.batters),
          const SizedBox(height: 16),

          // Extras & Total
          _ExtrasRow(innings: innings!),
          const SizedBox(height: 16),

          // Bowling
          Text('BOWLING', style: AppTypography.overline.copyWith(color: AppColors.secondaryAccent)),
          const SizedBox(height: 8),
          _BowlingTable(bowlers: innings!.bowlers),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final Innings innings;
  const _SummaryRow({required this.innings});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A2E1A), Color(0xFF0D1F2D)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        Text(
          '${innings.runs}/${innings.wickets}',
          style: AppTypography.scoreLarge,
        ),
        const SizedBox(width: 12),
        Text(
          '(${innings.ballsBowled ~/ 6}.${innings.ballsBowled % 6} ov)',
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('Extras: ${innings.extras}', style: AppTypography.caption),
            Text(
              'W:${innings.wides} NB:${innings.noBalls} B:${innings.byes} LB:${innings.legByes}',
              style: AppTypography.caption,
            ),
          ],
        ),
      ]),
    );
  }
}

class _BattingTable extends StatelessWidget {
  final List<BatterScore> batters;
  const _BattingTable({required this.batters});

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
        3: FlexColumnWidth(1),
        4: FlexColumnWidth(1),
        5: FlexColumnWidth(1.2),
      },
      children: [
        // Header
        TableRow(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
          ),
          children: ['Batsman', 'R', 'B', '4s', '6s', 'SR']
              .map((h) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      h,
                      style: AppTypography.overline,
                      textAlign: h == 'Batsman' ? TextAlign.left : TextAlign.center,
                    ),
                  ))
              .toList(),
        ),
        // Rows
        ...batters.map(
          (b) {
            final sr = b.balls == 0
                ? '-'
                : ((b.runs / b.balls) * 100).toStringAsFixed(1);
            return TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.playerName,
                        style: AppTypography.labelLarge.copyWith(
                          color: b.isOut
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                      if (b.isOut && b.dismissalType != null)
                        Text(
                          b.dismissalType!,
                          style: AppTypography.caption,
                        ),
                    ],
                  ),
                ),
                for (final val in [
                  b.runs.toString(),
                  b.balls.toString(),
                  b.fours.toString(),
                  b.sixes.toString(),
                  sr,
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      val,
                      style: AppTypography.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _BowlingTable extends StatelessWidget {
  final List<BowlerScore> bowlers;
  const _BowlingTable({required this.bowlers});

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
        3: FlexColumnWidth(1),
        4: FlexColumnWidth(1),
        5: FlexColumnWidth(1.2),
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
          ),
          children: ['Bowler', 'O', 'M', 'R', 'W', 'Eco']
              .map((h) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      h,
                      style: AppTypography.overline,
                      textAlign: h == 'Bowler' ? TextAlign.left : TextAlign.center,
                    ),
                  ))
              .toList(),
        ),
        ...bowlers.map((b) {
          final eco = b.balls == 0
              ? '-'
              : (b.runs / (b.balls / 6)).toStringAsFixed(1);
          return TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(b.playerName, style: AppTypography.labelLarge),
              ),
              for (final val in [
                '${b.overs}.${b.balls % 6}',
                b.maidens.toString(),
                b.runs.toString(),
                b.wickets.toString(),
                eco,
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    val,
                    style: AppTypography.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}

class _ExtrasRow extends StatelessWidget {
  final Innings innings;
  const _ExtrasRow({required this.innings});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(children: [
        Text('Total Extras', style: AppTypography.labelMedium),
        const Spacer(),
        Text(
          '${innings.extras} (wd ${innings.wides}, nb ${innings.noBalls}, b ${innings.byes}, lb ${innings.legByes})',
          style: AppTypography.bodySmall,
        ),
      ]),
    );
  }
}
