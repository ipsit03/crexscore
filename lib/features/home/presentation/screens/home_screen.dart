import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:animate_do/animate_do.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/home_provider.dart';
import '../widgets/quick_stats_card.dart';
import '../widgets/achievements_strip.dart';
import '../widgets/stories_strip.dart';
import '../widgets/post_card.dart';

class HomeScreen extends HookConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final feedAsync = ref.watch(feedNotifierProvider);
    final scrollCtrl = useScrollController();
    final showFab = useState(true);

    // Hide FAB when scrolling down
    useEffect(() {
      void listener() {
        if (scrollCtrl.position.userScrollDirection == ScrollDirection.reverse) {
          if (showFab.value) showFab.value = false;
        } else if (scrollCtrl.position.userScrollDirection == ScrollDirection.forward) {
          if (!showFab.value) showFab.value = true;
        }
      }
      scrollCtrl.addListener(listener);
      return () => scrollCtrl.removeListener(listener);
    }, [scrollCtrl]);

    // Infinite scroll
    useEffect(() {
      void listener() {
        if (scrollCtrl.position.pixels >=
            scrollCtrl.position.maxScrollExtent - 300) {
          ref.read(feedNotifierProvider.notifier).loadMore();
        }
      }
      scrollCtrl.addListener(listener);
      return () => scrollCtrl.removeListener(listener);
    }, [scrollCtrl]);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primaryAccent,
          backgroundColor: AppColors.cardBackground,
          onRefresh: () => ref.read(feedNotifierProvider.notifier).refresh(),
          child: CustomScrollView(
            controller: scrollCtrl,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── Greeting Header ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: FadeInDown(
                  duration: const Duration(milliseconds: 500),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _greeting(),
                                style: AppTypography.bodySmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user?.username ?? 'Cricketer',
                                style: AppTypography.displayMedium.copyWith(
                                  fontSize: 24,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        _NotificationBell(),
                        const SizedBox(width: 10),
                        _ProfileAvatar(
                          imageUrl: user?.profilePicture,
                          username: user?.username ?? '',
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Quick Stats ───────────────────────────────────────────────
              const SliverToBoxAdapter(child: QuickStatsCard()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ── Stories ───────────────────────────────────────────────────
              const SliverToBoxAdapter(child: StoriesStrip()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ── Achievements ──────────────────────────────────────────────
              const SliverToBoxAdapter(child: AchievementsStrip()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ── Feed Header ───────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text('Community Feed', style: AppTypography.headingSmall),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {},
                        child: Text(
                          'Following',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.primaryAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              // ── Feed Posts ────────────────────────────────────────────────
              feedAsync.when(
                loading: () => SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const CrexFeedShimmer(),
                    childCount: 4,
                  ),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: _FeedError(
                    message: e.toString(),
                    onRetry: () => ref.invalidate(feedNotifierProvider),
                  ),
                ),
                data: (posts) => posts.isEmpty
                    ? const SliverToBoxAdapter(child: _EmptyFeed())
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => PostCard(post: posts[i]),
                          childCount: posts.length,
                        ),
                      ),
              ),

              // Bottom padding for nav bar
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
      floatingActionButton: AnimatedSlide(
        duration: const Duration(milliseconds: 300),
        offset: showFab.value ? Offset.zero : const Offset(0, 2),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: showFab.value ? 1 : 0,
          child: FloatingActionButton.extended(
            onPressed: _showCreatePostSheet,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Post'),
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  void _showCreatePostSheet() {
    // TODO: implement create post bottom sheet
  }
}

class _ProfileAvatar extends StatelessWidget {
  final String? imageUrl;
  final String username;

  const _ProfileAvatar({this.imageUrl, required this.username});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.primaryGradient,
        border: Border.all(
          color: AppColors.primaryAccent.withOpacity(0.4),
          width: 2,
        ),
      ),
      child: imageUrl != null
          ? ClipOval(
              child: CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => _initial(username),
              ),
            )
          : _initial(username),
    );
  }

  Widget _initial(String name) => Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'C',
          style: AppTypography.labelLarge.copyWith(color: AppColors.textInverse),
        ),
      );
}

class _NotificationBell extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          color: AppColors.textPrimary,
          onPressed: () {},
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.error,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _FeedError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, color: AppColors.textSecondary, size: 48),
          const SizedBox(height: 12),
          Text(
            'Could not load feed',
            style: AppTypography.headingSmall.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryAccent.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.sports_cricket_rounded,
              color: AppColors.primaryAccent,
              size: 40,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No posts yet',
            style: AppTypography.headingSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Follow other players to see their\nperformances and highlights here.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
