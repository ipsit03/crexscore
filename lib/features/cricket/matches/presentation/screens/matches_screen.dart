import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/crex_card.dart';
import '../../../../shared/widgets/crex_badge.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../matches/domain/entities/match.dart';
import '../../tournaments/presentation/screens/tournaments_screen.dart';
import '../providers/matches_provider.dart';

class MatchesScreen extends ConsumerWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: DefaultTabController(
          length: 2,
          child: NestedScrollView(
            headerSliverBuilder: (_, __) => [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Text('Cricket', style: AppTypography.displayMedium.copyWith(fontSize: 26)),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyTabBar(
                  const TabBar(
                    tabs: [Tab(text: 'Matches'), Tab(text: 'Tournaments')],
                    labelColor: AppColors.primaryAccent,
                    unselectedLabelColor: AppColors.textSecondary,
                    indicatorColor: AppColors.primaryAccent,
                    indicatorSize: TabBarIndicatorSize.label,
                    dividerColor: AppColors.divider,
                  ),
                ),
              ),
            ],
            body: const TabBarView(
              children: [
                _MatchesTab(),
                TournamentsTab(),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Create', style: AppTypography.headingMedium),
            const SizedBox(height: 20),
            _SheetItem(
              icon: Icons.sports_cricket_rounded,
              label: 'Start Match',
              color: AppColors.primaryAccent,
              onTap: () {
                Navigator.pop(context);
                context.push('/cricket/match/create');
              },
            ),
            _SheetItem(
              icon: Icons.emoji_events_rounded,
              label: 'Add Tournament',
              color: AppColors.tertiaryAccent,
              onTap: () {
                Navigator.pop(context);
                context.push('/cricket/tournament/create');
              },
            ),
            _SheetItem(
              icon: Icons.group_rounded,
              label: 'Add Team',
              color: AppColors.secondaryAccent,
              onTap: () {
                Navigator.pop(context);
                context.push('/cricket/team/create');
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _MatchesTab extends ConsumerWidget {
  const _MatchesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(matchesProvider);

    return RefreshIndicator(
      color: AppColors.primaryAccent,
      backgroundColor: AppColors.cardBackground,
      onRefresh: () => ref.refresh(matchesProvider.future),
      child: matchesAsync.when(
        loading: () => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 5,
          itemBuilder: (_, __) => const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: CrexShimmer(height: 100, borderRadius: 16),
          ),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.sports_cricket, color: AppColors.textSecondary, size: 48),
              const SizedBox(height: 12),
              Text(e.toString(), style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
              TextButton(onPressed: () => ref.invalidate(matchesProvider), child: const Text('Retry')),
            ],
          ),
        ),
        data: (matches) => matches.isEmpty
            ? _EmptyMatches()
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: matches.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => MatchCard(match: matches[i]),
              ),
      ),
    );
  }
}

class MatchCard extends StatelessWidget {
  final CricketMatch match;

  const MatchCard({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    return CrexCard(
      onTap: () => context.push('/cricket/match/${match.id}'),
      child: Column(
        children: [
          // Header row
          Row(children: [
            _statusBadge(match.status),
            const Spacer(),
            Text(
              match.type.name.toUpperCase(),
              style: AppTypography.overline,
            ),
            const SizedBox(width: 8),
            Text(
              '${match.overs} ov',
              style: AppTypography.caption,
            ),
          ]),
          const SizedBox(height: 12),

          // Teams
          Row(
            children: [
              Expanded(child: _TeamRow(name: match.team1Name, innings: match.firstInnings, isLeft: true)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  match.status == MatchStatus.completed ? 'FT' : 'vs',
                  style: AppTypography.labelMedium,
                ),
              ),
              Expanded(child: _TeamRow(name: match.team2Name, innings: match.secondInnings, isLeft: false)),
            ],
          ),

          // Result
          if (match.result != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryAccent.withOpacity(0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                match.result!,
                style: AppTypography.labelMedium.copyWith(color: AppColors.primaryAccent),
                textAlign: TextAlign.center,
              ),
            ),
          ],

          if (match.status == MatchStatus.live) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.push('/cricket/match/${match.id}/scoring'),
                icon: const Icon(Icons.radio_button_checked, size: 14, color: AppColors.liveIndicator),
                label: const Text('Score Live'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  minimumSize: Size.zero,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusBadge(MatchStatus status) {
    return switch (status) {
      MatchStatus.live => const LiveIndicator(),
      MatchStatus.completed => const CrexTag(label: 'Completed', color: AppColors.primaryAccent),
      MatchStatus.upcoming => const CrexTag(label: 'Upcoming', color: AppColors.secondaryAccent),
      MatchStatus.abandoned => const CrexTag(label: 'Abandoned', color: AppColors.error),
    };
  }
}

class _TeamRow extends StatelessWidget {
  final String name;
  final Innings? innings;
  final bool isLeft;

  const _TeamRow({required this.name, this.innings, required this.isLeft});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: isLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(name, style: AppTypography.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
        if (innings != null)
          Text(
            '${innings!.runs}/${innings!.wickets} (${innings!.ballsBowled ~/ 6}.${innings!.ballsBowled % 6})',
            style: AppTypography.scoreMedium.copyWith(fontSize: 20),
          )
        else
          Text('Yet to bat', style: AppTypography.caption),
      ],
    );
  }
}

class _EmptyMatches extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 80),
        Center(
          child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.primaryAccent.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.sports_cricket_rounded, color: AppColors.primaryAccent, size: 40),
            ),
            const SizedBox(height: 20),
            Text('No matches yet', style: AppTypography.headingSmall),
            const SizedBox(height: 8),
            Text(
              'Tap + to start your first match',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
          ]),
        ),
      ],
    );
  }
}

class _SheetItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SheetItem({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(label, style: AppTypography.bodyMedium),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}

class _StickyTabBar extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _StickyTabBar(this.tabBar);

  @override
  Widget build(_, __, ___) => Container(color: AppColors.background, child: tabBar);
  @override
  double get maxExtent => 48;
  @override
  double get minExtent => 48;
  @override
  bool shouldRebuild(_) => false;
}
