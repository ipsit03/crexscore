import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_colors.dart';

/// Shimmer skeleton loader used for all loading states
class CrexShimmer extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const CrexShimmer({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.cardBackground,
      highlightColor: AppColors.surfaceVariant,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.cardBackgroundElevated,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class CrexCardShimmer extends StatelessWidget {
  const CrexCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.cardBackground,
      highlightColor: AppColors.surfaceVariant,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        height: 120,
        decoration: BoxDecoration(
          color: AppColors.cardBackgroundElevated,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

class CrexFeedShimmer extends StatelessWidget {
  const CrexFeedShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.cardBackground,
      highlightColor: AppColors.surfaceVariant,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              _circle(40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _box(120, 14),
                    const SizedBox(height: 6),
                    _box(80, 10),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 12),
            _box(double.infinity, 14),
            const SizedBox(height: 6),
            _box(200, 14),
            const SizedBox(height: 12),
            _box(double.infinity, 200, radius: 12),
          ],
        ),
      ),
    );
  }

  Widget _box(double w, double h, {double radius = 6}) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: AppColors.cardBackgroundElevated,
          borderRadius: BorderRadius.circular(radius),
        ),
      );

  Widget _circle(double size) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.cardBackgroundElevated,
          shape: BoxShape.circle,
        ),
      );
}

class CrexStatShimmer extends StatelessWidget {
  const CrexStatShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.cardBackground,
      highlightColor: AppColors.surfaceVariant,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(
          4,
          (_) => Column(children: [
            Container(
              width: 40, height: 28,
              decoration: BoxDecoration(
                color: AppColors.cardBackgroundElevated,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 55, height: 10,
              decoration: BoxDecoration(
                color: AppColors.cardBackgroundElevated,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
