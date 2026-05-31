import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../shared/widgets/crex_card.dart';
import '../../../../../shared/widgets/crex_badge.dart';
import '../../../../../shared/widgets/loading_shimmer.dart';
import '../../domain/entities/tournament.dart';
import '../providers/tournament_provider.dart';

class TournamentsTab extends ConsumerWidget {
  const TournamentsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(tournamentsProvider);

    return RefreshIndicator(
      color: AppColors.primaryAccent,
      backgroundColor: AppColors.cardBackground,
      onRefresh: () => ref.refresh(tournamentsProvider.future),
      child: async.when(
        loading: () => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 4,
          itemBuilder: (_, __) => const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: CrexShimmer(height: 120, borderRadius: 16),
          ),
        ),
        error: (e, _) => Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.emoji_events_outlined, color: AppColors.textSecondary, size: 48),
            const SizedBox(height: 12),
            Text(e.toString(), style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          ]),
        ),
        data: (tournaments) => tournaments.isEmpty
            ? _EmptyTournaments()
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: tournaments.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => TournamentCard(tournament: tournaments[i]),
              ),
      ),
    );
  }
}

class TournamentCard extends StatelessWidget {
  final Tournament tournament;
  const TournamentCard({super.key, required this.tournament});

  @override
  Widget build(BuildContext context) {
    return CrexCard(
      onTap: () => context.push('/cricket/tournament/${tournament.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tournament.name, style: AppTypography.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(tournament.format, style: AppTypography.caption),
              ]),
            ),
            _statusBadge(tournament.status),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _InfoChip(Icons.group_rounded, '${tournament.teamsCount} Teams'),
            const SizedBox(width: 8),
            _InfoChip(Icons.sports_cricket_rounded, '${tournament.matchesCount} Matches'),
            if (tournament.venue != null) ...[
              const SizedBox(width: 8),
              _InfoChip(Icons.location_on_outlined, tournament.venue!),
            ],
          ]),
        ],
      ),
    );
  }

  Widget _statusBadge(TournamentStatus status) {
    return switch (status) {
      TournamentStatus.ongoing => const CrexTag(label: 'Ongoing', color: AppColors.primaryAccent),
      TournamentStatus.completed => const CrexTag(label: 'Completed', color: AppColors.textSecondary),
      TournamentStatus.upcoming => const CrexTag(label: 'Upcoming', color: AppColors.secondaryAccent),
      TournamentStatus.registration => const CrexTag(label: 'Registering', color: AppColors.tertiaryAccent),
    };
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.caption),
      ]);
}

class _EmptyTournaments extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView(children: [
        const SizedBox(height: 80),
        Center(child: Column(children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(color: AppColors.tertiaryAccent.withOpacity(0.08), shape: BoxShape.circle),
            child: const Icon(Icons.emoji_events_rounded, color: AppColors.tertiaryAccent, size: 40),
          ),
          const SizedBox(height: 20),
          Text('No tournaments yet', style: AppTypography.headingSmall),
          const SizedBox(height: 8),
          Text('Tap + to create a tournament', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
        ])),
      ]);
}
