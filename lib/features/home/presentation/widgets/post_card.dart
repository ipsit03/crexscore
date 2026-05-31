import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/crex_card.dart';
import '../../../../shared/widgets/crex_badge.dart';
import '../../domain/entities/post.dart';
import '../providers/home_provider.dart';

class PostCard extends ConsumerWidget {
  final Post post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CrexCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                _Avatar(
                  imageUrl: post.authorProfilePicture,
                  username: post.authorUsername,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorUsername,
                        style: AppTypography.labelLarge,
                      ),
                      Text(
                        post.createdAt != null
                            ? timeago.format(post.createdAt!)
                            : 'Just now',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                _PostTypeBadge(type: post.type),
                const SizedBox(width: 4),
                Icon(Icons.more_horiz, color: AppColors.textSecondary, size: 20),
              ],
            ),
          ),

          // Content
          if (post.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                post.content,
                style: AppTypography.bodyMedium.copyWith(height: 1.5),
              ),
            ),

          // Images
          if (post.imageUrls != null && post.imageUrls!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _PostImages(imageUrls: post.imageUrls!),
          ],

          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Row(
              children: [
                _ActionButton(
                  icon: post.isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  label: _formatCount(post.likesCount),
                  color: post.isLiked ? AppColors.error : AppColors.textSecondary,
                  onTap: () => ref
                      .read(feedNotifierProvider.notifier)
                      .toggleLike(post.id),
                ),
                const SizedBox(width: 4),
                _ActionButton(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: _formatCount(post.commentsCount),
                  color: AppColors.textSecondary,
                  onTap: () {}, // TODO: open comments
                ),
                const SizedBox(width: 4),
                _ActionButton(
                  icon: Icons.share_outlined,
                  label: 'Share',
                  color: AppColors.textSecondary,
                  onTap: () {},
                ),
                const Spacer(),
                _ActionButton(
                  icon: Icons.bookmark_border_rounded,
                  label: '',
                  color: AppColors.textSecondary,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatCount(int n) {
    if (n == 0) return '';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}

class _Avatar extends StatelessWidget {
  final String? imageUrl;
  final String username;

  const _Avatar({this.imageUrl, required this.username});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: imageUrl == null ? AppColors.primaryGradient : null,
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: imageUrl != null
          ? ClipOval(
              child: CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => _Initials(username: username),
              ),
            )
          : ClipOval(child: _Initials(username: username)),
    );
  }
}

class _Initials extends StatelessWidget {
  final String username;
  const _Initials({required this.username});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primaryAccent.withOpacity(0.15),
      child: Center(
        child: Text(
          username.isNotEmpty ? username[0].toUpperCase() : '?',
          style: AppTypography.labelLarge.copyWith(color: AppColors.primaryAccent),
        ),
      ),
    );
  }
}

class _PostImages extends StatelessWidget {
  final List<String> imageUrls;
  const _PostImages({required this.imageUrls});

  @override
  Widget build(BuildContext context) {
    if (imageUrls.length == 1) {
      return CachedNetworkImage(
        imageUrl: imageUrls.first,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) => Container(
          height: 220,
          color: AppColors.surfaceVariant,
          child: const Icon(Icons.broken_image_outlined, color: AppColors.textSecondary),
        ),
      );
    }

    return SizedBox(
      height: 160,
      child: Row(
        children: [
          Expanded(
            child: CachedNetworkImage(
              imageUrl: imageUrls[0],
              height: 160,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: imageUrls[1],
                  height: 160,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
                if (imageUrls.length > 2)
                  Container(
                    height: 160,
                    color: Colors.black54,
                    child: Center(
                      child: Text(
                        '+${imageUrls.length - 2}',
                        style: AppTypography.displayMedium,
                      ),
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

class _PostTypeBadge extends StatelessWidget {
  final PostType type;
  const _PostTypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      PostType.achievement => const CrexTag(
          label: 'Achievement',
          icon: Icons.military_tech_rounded,
          color: AppColors.badgeGold,
        ),
      PostType.matchResult => const CrexTag(
          label: 'Match',
          icon: Icons.sports_cricket,
          color: AppColors.primaryAccent,
        ),
      PostType.tournamentWin => const CrexTag(
          label: 'Trophy',
          icon: Icons.emoji_events_rounded,
          color: AppColors.tertiaryAccent,
        ),
      _ => const SizedBox.shrink(),
    };
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTypography.labelMedium.copyWith(color: color),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
