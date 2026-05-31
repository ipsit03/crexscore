import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/crex_card.dart';
import '../../../../shared/widgets/crex_badge.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../stats/presentation/providers/stats_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final statsAsync = ref.watch(myStatsProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Profile Header (SliverAppBar) ────────────────────────────────
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: AppColors.cardBackground,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push(AppRoutes.settings),
              ),
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Banner gradient
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF003320), Color(0xFF0D1117)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),

                  // Content
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Avatar
                        Stack(
                          children: [
                            Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.primaryGradient,
                                border: Border.all(
                                  color: AppColors.primaryAccent.withOpacity(0.5),
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryAccent.withOpacity(0.3),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                              child: user.profilePicture != null
                                  ? ClipOval(
                                      child: CachedNetworkImage(
                                        imageUrl: user.profilePicture!,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Center(
                                      child: Text(
                                        user.username[0].toUpperCase(),
                                        style: AppTypography.displayLarge.copyWith(
                                          color: AppColors.textInverse,
                                        ),
                                      ),
                                    ),
                            ),
                            if (user.isVerified)
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(
                                    color: AppColors.secondaryAccent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.verified_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),

                        // Name + role
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                user.username,
                                style: AppTypography.headingLarge,
                              ),
                              const SizedBox(height: 4),
                              CrexTag(
                                label: user.role,
                                color: AppColors.primaryAccent,
                                icon: Icons.sports_cricket,
                              ),
                              if (user.teamName != null) ...[
                                const SizedBox(height: 4),
                                CrexTag(
                                  label: user.teamName!,
                                  color: AppColors.secondaryAccent,
                                  icon: Icons.group_rounded,
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Edit button
                        OutlinedButton.icon(
                          onPressed: () => context.push(AppRoutes.editProfile),
                          icon: const Icon(Icons.edit_outlined, size: 14),
                          label: const Text('Edit'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            minimumSize: Size.zero,
                            textStyle: AppTypography.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Follow counts ────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  _FollowCount('${user.followersCount}', 'Followers'),
                  const SizedBox(width: 24),
                  _FollowCount('${user.followingCount}', 'Following'),
                  const Spacer(),
                  if (user.achievements.isNotEmpty)
                    Row(children: [
                      const Icon(Icons.military_tech_rounded,
                          color: AppColors.badgeGold, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${user.achievements.length} badges',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.badgeGold,
                        ),
                      ),
                    ]),
                ],
              ),
            ),
          ),

          // ── Quick Stats ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: statsAsync.whenOrNull(
              data: (stats) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: CrexGradientCard(
                  gradientColors: const [Color(0xFF1A2E1A), Color(0xFF0D1F2D)],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _PStat('${stats.matchesPlayed}', 'Matches'),
                      _Div(),
                      _PStat('${stats.totalRuns}', 'Runs'),
                      _Div(),
                      _PStat('${stats.wickets}', 'Wickets'),
                      _Div(),
                      _PStat(stats.battingAverage.toStringAsFixed(1), 'Avg'),
                    ],
                  ),
                ),
              ),
            ) ?? const SizedBox.shrink(),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // ── Achievements ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Achievements', style: AppTypography.headingSmall),
                  const SizedBox(height: 12),
                  if (user.achievements.isEmpty)
                    Text(
                      'Play matches to earn badges',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      children: user.achievements
                          .map((id) => AchievementBadge.fromId(id, size: 48))
                          .toList(),
                    ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // ── Menu items ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Account', style: AppTypography.headingSmall),
                  const SizedBox(height: 12),
                  _MenuItem(
                    icon: Icons.edit_outlined,
                    label: 'Edit Profile',
                    onTap: () => context.push(AppRoutes.editProfile),
                  ),
                  _MenuItem(
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    onTap: () => context.push(AppRoutes.settings),
                  ),
                  _MenuItem(
                    icon: Icons.notifications_outlined,
                    label: 'Notifications',
                    onTap: () {},
                  ),
                  _MenuItem(
                    icon: Icons.privacy_tip_outlined,
                    label: 'Privacy',
                    onTap: () {},
                  ),
                  const SizedBox(height: 16),
                  _MenuItem(
                    icon: Icons.logout_rounded,
                    label: 'Sign Out',
                    color: AppColors.error,
                    onTap: () => _confirmLogout(context, ref),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authStateNotifierProvider.notifier).logout();
            },
            child: const Text('Sign Out', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _FollowCount extends StatelessWidget {
  final String count;
  final String label;
  const _FollowCount(this.count, this.label);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(count,
              style: AppTypography.headingMedium.copyWith(color: AppColors.primaryAccent)),
          Text(label, style: AppTypography.caption),
        ],
      );
}

class _PStat extends StatelessWidget {
  final String value;
  final String label;
  const _PStat(this.value, this.label);

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value, style: AppTypography.statValue),
        Text(label, style: AppTypography.statLabel),
      ]);
}

class _Div extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 0.5, height: 32, color: AppColors.divider);
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: c.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: c, size: 20),
      ),
      title: Text(label, style: AppTypography.bodyMedium.copyWith(color: c)),
      trailing: color == null
          ? const Icon(Icons.chevron_right_rounded,
              color: AppColors.textSecondary, size: 20)
          : null,
      onTap: onTap,
    );
  }
}
