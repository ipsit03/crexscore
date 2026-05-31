import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../matches/domain/entities/match.dart';

class OverSummaryStrip extends StatelessWidget {
  final List<Ball> balls;

  const OverSummaryStrip({super.key, required this.balls});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            'THIS OVER',
            style: AppTypography.overline,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                ...balls.map((b) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _BallDot(ball: b),
                )),
                // Empty slots for remaining balls in over
                ...List.generate(
                  (6 - balls.length).clamp(0, 6),
                  (_) => const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: _EmptyBallDot(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BallDot extends StatelessWidget {
  final Ball ball;

  const _BallDot({required this.ball});

  @override
  Widget build(BuildContext context) {
    final (label, color) = _labelAndColor(ball);

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.15),
        border: Border.all(color: color.withOpacity(0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Center(
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  (String, Color) _labelAndColor(Ball ball) {
    if (ball.isWicket) return ('W', AppColors.wicket);
    if (ball.isSix) return ('6', AppColors.boundary6);
    if (ball.isBoundary) return ('4', AppColors.boundary4);
    if (ball.isWide) return ('Wd', AppColors.wide);
    if (ball.isNoBall) return ('Nb', AppColors.noBall);
    if (ball.isBye || ball.isLegBye) return ('${ball.runs}b', AppColors.textSecondary);
    if (ball.runs == 0) return ('•', AppColors.dot);
    return ('${ball.runs}', AppColors.textSecondary);
  }
}

class _EmptyBallDot extends StatelessWidget {
  const _EmptyBallDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.transparent,
        border: Border.all(color: AppColors.divider, width: 1),
      ),
    );
  }
}
