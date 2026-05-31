import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';

class StoriesStrip extends StatelessWidget {
  const StoriesStrip({super.key});

  // Placeholder story data — replace with provider-driven data
  static const _stories = [
    _Story(label: 'Tournament\nFinals', gradient: [Color(0xFF00E676), Color(0xFF00BCD4)]),
    _Story(label: 'Century\nClub', gradient: [Color(0xFFFFD600), Color(0xFFFF6D00)]),
    _Story(label: 'Weekly\nTop', gradient: [Color(0xFFAA00FF), Color(0xFF6200EA)]),
    _Story(label: 'Best\nBowler', gradient: [Color(0xFFFF1744), Color(0xFFFF6D00)]),
    _Story(label: 'Rising\nStars', gradient: [Color(0xFF00B0FF), Color(0xFF7C4DFF)]),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('Highlights', style: AppTypography.headingSmall),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _stories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => _StoryCard(story: _stories[i]),
          ),
        ),
      ],
    );
  }
}

class _StoryCard extends StatelessWidget {
  final _Story story;
  const _StoryCard({required this.story});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {}, // TODO: open story viewer
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: story.gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: story.gradient.first.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.sports_cricket_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              story.label,
              style: AppTypography.caption.copyWith(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _Story {
  final String label;
  final List<Color> gradient;
  final String? imageUrl;

  const _Story({
    required this.label,
    required this.gradient,
    this.imageUrl,
  });
}
