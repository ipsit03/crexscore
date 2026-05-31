import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../shared/widgets/crex_card.dart';
import '../../../../../shared/widgets/loading_shimmer.dart';
import '../providers/tournament_provider.dart';
import '../../domain/entities/tournament.dart';

class TournamentDetailScreen extends ConsumerWidget {
  final String tournamentId;
  const TournamentDetailScreen({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(tournamentByIdProvider(tournamentId));
    final pointsAsync = ref.watch(tournamentPointsProvider(tournamentId));

    return Scaffold(
      body: async.when(
        loading: () => const CustomScrollView(slivers: [
          SliverAppBar(title: Text('Tournament')),
          SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(16), child: CrexShimmer(height: 200, borderRadius: 16))),
        ]),
        error: (e, _) => Scaffold(appBar: AppBar(), body: Center(child: Text(e.toString()))),
        data: (t) => CustomScrollView(
          slivers: [
            SliverAppBar(title: Text(t.name), pinned: true),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Header card
                  CrexGradientCard(
                    child: Row(children: [
                      Container(width: 56, height: 56, decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 30)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.name, style: AppTypography.headingMedium.copyWith(color: Colors.white)),
                        Text(t.format, style: AppTypography.caption.copyWith(color: Colors.white70)),
                        if (t.venue != null) Text(t.venue!, style: AppTypography.caption.copyWith(color: Colors.white70)),
                      ])),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  // Stats row
                  Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                    _TStat('${t.teamsCount}', 'Teams'),
                    _TStat('${t.matchesCount}', 'Matches'),
                    _TStat(t.status.name, 'Status'),
                  ]),
                  const SizedBox(height: 24),
                  // Points table
                  Text('Points Table', style: AppTypography.headingSmall),
                  const SizedBox(height: 12),
                  pointsAsync.when(
                    loading: () => const CrexShimmer(height: 200, borderRadius: 12),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (points) => _PointsTable(entries: points),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TStat extends StatelessWidget {
  final String value, label;
  const _TStat(this.value, this.label);
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value, style: AppTypography.statValue),
        Text(label, style: AppTypography.statLabel),
      ]);
}

class _PointsTable extends StatelessWidget {
  final List<PointsTableEntry> entries;
  const _PointsTable({required this.entries});

  @override
  Widget build(BuildContext context) {
    return CrexCard(
      padding: EdgeInsets.zero,
      child: Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5))),
          child: Row(children: [
            const SizedBox(width: 20),
            Expanded(child: Text('TEAM', style: AppTypography.overline)),
            for (final h in ['P', 'W', 'L', 'Pts', 'NRR'])
              SizedBox(width: 36, child: Text(h, style: AppTypography.overline, textAlign: TextAlign.center)),
          ]),
        ),
        ...entries.asMap().entries.map((e) {
          final entry = e.value;
          final index = e.key;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: index < 4 ? AppColors.primaryAccent.withOpacity(0.03) : null,
              border: index < entries.length - 1 ? const Border(bottom: BorderSide(color: AppColors.divider, width: 0.3)) : null,
            ),
            child: Row(children: [
              SizedBox(width: 20, child: Text('${index + 1}', style: AppTypography.caption)),
              Expanded(child: Text(entry.teamName, style: AppTypography.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
              for (final val in [
                entry.played.toString(),
                entry.won.toString(),
                entry.lost.toString(),
                entry.points.toString(),
                entry.nrr.toStringAsFixed(3),
              ])
                SizedBox(
                  width: 36,
                  child: Text(
                    val,
                    style: AppTypography.bodySmall.copyWith(
                      color: val == entry.points.toString() ? AppColors.primaryAccent : AppColors.textSecondary,
                      fontWeight: val == entry.points.toString() ? FontWeight.w600 : FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
            ]),
          );
        }),
      ]),
    );
  }
}
