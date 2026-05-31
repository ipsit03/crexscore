import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../matches/domain/entities/match.dart';

class CurrentPlayersPanel extends StatelessWidget {
  final Innings innings;

  const CurrentPlayersPanel({super.key, required this.innings});

  @override
  Widget build(BuildContext context) {
    final striker = innings.batters.where(
      (b) => b.playerId == innings.currentBatsmanId && !b.isOut,
    ).firstOrNull;
    final nonStriker = innings.batters.where(
      (b) => b.playerId == innings.currentNonStrikerId && !b.isOut,
    ).firstOrNull;
    final bowler = innings.bowlers.where(
      (b) => b.playerId == innings.currentBowlerId,
    ).firstOrNull;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'BATSMAN',
                    style: AppTypography.overline.copyWith(
                      color: AppColors.primaryAccent,
                    ),
                  ),
                  const Spacer(),
                  for (final h in ['R', 'B', '4s', '6s', 'SR'])
                    SizedBox(
                      width: 36,
                      child: Text(
                        h,
                        style: AppTypography.overline,
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),

            // Striker
            if (striker != null)
              _BatterRow(batter: striker, isStriker: true)
            else
              _EmptyBatterRow(isStriker: true),

            const Divider(height: 0.5, color: AppColors.divider),

            // Non-striker
            if (nonStriker != null)
              _BatterRow(batter: nonStriker, isStriker: false)
            else
              _EmptyBatterRow(isStriker: false),

            const Divider(height: 1, color: AppColors.divider),

            // Bowler
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.divider, width: 0.5),
                ),
              ),
              child: Row(children: [
                Text(
                  'BOWLER',
                  style: AppTypography.overline.copyWith(
                    color: AppColors.secondaryAccent,
                  ),
                ),
                const Spacer(),
                for (final h in ['O', 'M', 'R', 'W', 'Eco'])
                  SizedBox(
                    width: 36,
                    child: Text(
                      h,
                      style: AppTypography.overline,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ]),
            ),
            if (bowler != null)
              _BowlerRow(bowler: bowler)
            else
              _EmptyBowlerRow(),
          ],
        ),
      ),
    );
  }
}

class _BatterRow extends StatelessWidget {
  final BatterScore batter;
  final bool isStriker;

  const _BatterRow({required this.batter, required this.isStriker});

  @override
  Widget build(BuildContext context) {
    final sr = batter.balls == 0
        ? '0.0'
        : ((batter.runs / batter.balls) * 100).toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(children: [
        if (isStriker)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 6),
            decoration: const BoxDecoration(
              color: AppColors.primaryAccent,
              shape: BoxShape.circle,
            ),
          )
        else
          const SizedBox(width: 14),
        Expanded(
          child: Text(
            batter.playerName,
            style: AppTypography.labelLarge.copyWith(
              color: isStriker ? AppColors.textPrimary : AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        for (final val in [
          batter.runs.toString(),
          batter.balls.toString(),
          batter.fours.toString(),
          batter.sixes.toString(),
          sr,
        ])
          SizedBox(
            width: 36,
            child: Text(
              val,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: isStriker ? FontWeight.w600 : FontWeight.w400,
                color: isStriker ? AppColors.textPrimary : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ]),
    );
  }
}

class _EmptyBatterRow extends StatelessWidget {
  final bool isStriker;
  const _EmptyBatterRow({required this.isStriker});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(children: [
        const SizedBox(width: 14),
        Text(
          isStriker ? 'Select batsman' : 'Select non-striker',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textDisabled,
            fontStyle: FontStyle.italic,
          ),
        ),
      ]),
    );
  }
}

class _BowlerRow extends StatelessWidget {
  final BowlerScore bowler;
  const _BowlerRow({required this.bowler});

  @override
  Widget build(BuildContext context) {
    final eco = bowler.balls == 0
        ? '0.0'
        : (bowler.runs / (bowler.balls / 6)).toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
      child: Row(children: [
        Expanded(
          child: Text(
            bowler.playerName,
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.secondaryAccent,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        for (final val in [
          '${bowler.overs}.${bowler.balls % 6}',
          bowler.maidens.toString(),
          bowler.runs.toString(),
          bowler.wickets.toString(),
          eco,
        ])
          SizedBox(
            width: 36,
            child: Text(
              val,
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
      ]),
    );
  }
}

class _EmptyBowlerRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
      child: Text(
        'Select bowler',
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.textDisabled,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}
