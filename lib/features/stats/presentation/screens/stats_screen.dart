import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/crex_card.dart';
import '../../../../shared/widgets/crex_badge.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/stats_provider.dart';
import '../../domain/entities/player_stats.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: DefaultTabController(
          length: 3,
          child: NestedScrollView(
            headerSliverBuilder: (_, __) => [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Text('Statistics', style: AppTypography.displayMedium.copyWith(fontSize: 26)),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(
                  TabBar(
                    tabs: const [
                      Tab(text: 'My Stats'),
                      Tab(text: 'Batting'),
                      Tab(text: 'Bowling'),
                    ],
                    labelColor: AppColors.primaryAccent,
                    unselectedLabelColor: AppColors.textSecondary,
                    indicatorColor: AppColors.primaryAccent,
                    indicatorSize: TabBarIndicatorSize.label,
                    dividerColor: AppColors.divider,
                  ),
                ),
              ),
            ],
            body: TabBarView(
              children: [
                _MyStatsTab(ref: ref),
                _LeaderboardTab(type: 'batting'),
                _LeaderboardTab(type: 'bowling'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MyStatsTab extends StatelessWidget {
  final WidgetRef ref;
  const _MyStatsTab({required this.ref});

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(myStatsProvider);

    return statsAsync.when(
      loading: () => ListView(
        padding: const EdgeInsets.all(16),
        children: List.generate(3, (_) => const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: CrexShimmer(height: 120, borderRadius: 16),
        )),
      ),
      error: (e, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.textSecondary, size: 48),
            const SizedBox(height: 12),
            Text(e.toString(), style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
            TextButton(
              onPressed: () => ref.invalidate(myStatsProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (stats) => _StatsContent(stats: stats),
    );
  }
}

class _StatsContent extends StatelessWidget {
  final PlayerStats stats;
  const _StatsContent({required this.stats});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Career Summary
        _SectionHeader(title: 'Career Summary'),
        const SizedBox(height: 10),
        CrexGradientCard(
          gradientColors: const [Color(0xFF1A2E1A), Color(0xFF0D1F2D)],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BigStat('${stats.matchesPlayed}', 'Matches'),
              _VertDiv(),
              _BigStat('${stats.wins}', 'Wins'),
              _VertDiv(),
              _BigStat('${stats.playerOfMatchAwards}', 'POM'),
              _VertDiv(),
              _BigStat(
                '${stats.wins + stats.losses == 0 ? 0 : ((stats.wins / (stats.wins + stats.losses)) * 100).toStringAsFixed(0)}%',
                'Win Rate',
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        _SectionHeader(title: 'Batting'),
        const SizedBox(height: 10),
        CrexCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatTile('${stats.totalRuns}', 'Total Runs', AppColors.primaryAccent),
                  _StatTile('${stats.highestScore}', 'Highest', AppColors.tertiaryAccent),
                  _StatTile(stats.battingAverage.toStringAsFixed(1), 'Average', AppColors.secondaryAccent),
                  _StatTile(stats.strikeRate.toStringAsFixed(1), 'Strike Rate', AppColors.primaryAccent),
                ],
              ),
              const Divider(height: 24, color: AppColors.divider),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatTile('${stats.centuries}', '100s', AppColors.badgeGold),
                  _StatTile('${stats.halfCenturies}', '50s', AppColors.badgeSilver),
                  _StatTile('${stats.fours}', 'Fours', AppColors.boundary4),
                  _StatTile('${stats.sixes}', 'Sixes', AppColors.boundary6),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        _SectionHeader(title: 'Bowling'),
        const SizedBox(height: 10),
        CrexCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatTile('${stats.wickets}', 'Wickets', AppColors.error),
                  _StatTile(stats.economy.toStringAsFixed(2), 'Economy', AppColors.secondaryAccent),
                  _StatTile(stats.bowlingAverage.toStringAsFixed(1), 'Average', AppColors.textSecondary),
                  _StatTile(stats.bestBowling, 'Best', AppColors.error),
                ],
              ),
              const Divider(height: 24, color: AppColors.divider),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatTile('${stats.fiveWicketHauls}', '5-fors', AppColors.error),
                  _StatTile('${stats.maidens}', 'Maidens', AppColors.textSecondary),
                  _StatTile('${stats.overs}', 'Overs', AppColors.textSecondary),
                  _StatTile(
                    stats.bowlingStrikeRate.toStringAsFixed(1),
                    'SR',
                    AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        _SectionHeader(title: 'Fielding'),
        const SizedBox(height: 10),
        CrexCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatTile('${stats.catches}', 'Catches', AppColors.primaryAccent),
              _StatTile('${stats.runOuts}', 'Run Outs', AppColors.tertiaryAccent),
              _StatTile('${stats.stumpings}', 'Stumpings', AppColors.secondaryAccent),
            ],
          ),
        ),

        const SizedBox(height: 20),
        _SectionHeader(title: 'Runs Chart'),
        const SizedBox(height: 10),
        CrexCard(
          child: SizedBox(
            height: 160,
            child: _RunsBarChart(),
          ),
        ),

        const SizedBox(height: 80),
      ],
    );
  }
}

class _RunsBarChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Placeholder chart with mock data — wire to real API data
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 100,
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (val, _) {
                const labels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                if (val.toInt() >= labels.length) return const SizedBox.shrink();
                return Text(labels[val.toInt()], style: AppTypography.caption);
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          drawHorizontalLine: true,
          horizontalInterval: 25,
          getDrawingHorizontalLine: (_) => FlLine(
            color: AppColors.divider,
            strokeWidth: 0.5,
          ),
          drawVerticalLine: false,
        ),
        borderData: FlBorderData(show: false),
        barGroups: [
          _bar(0, 42),
          _bar(1, 75),
          _bar(2, 28),
          _bar(3, 90),
          _bar(4, 55),
          _bar(5, 68),
        ],
      ),
    );
  }

  BarChartGroupData _bar(int x, double y) => BarChartGroupData(
        x: x,
        barRods: [
          BarChartRodData(
            toY: y,
            gradient: const LinearGradient(
              colors: [AppColors.primaryAccent, AppColors.secondaryAccent],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            width: 16,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
}

class _LeaderboardTab extends ConsumerWidget {
  final String type;
  const _LeaderboardTab({required this.type});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = type == 'batting'
        ? ref.watch(battingLeaderboardProvider)
        : ref.watch(bowlingLeaderboardProvider);

    return async.when(
      loading: () => ListView.builder(
        itemCount: 10,
        padding: const EdgeInsets.all(16),
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: CrexShimmer(height: 56, borderRadius: 12),
        ),
      ),
      error: (e, _) => Center(
        child: Text(e.toString(), style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
      ),
      data: (entries) => ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, i) => _LeaderboardRow(entry: entries[i]),
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final LeaderboardEntry entry;
  const _LeaderboardRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final isTop3 = entry.rank <= 3;
    final rankColor = switch (entry.rank) {
      1 => AppColors.badgeGold,
      2 => AppColors.badgeSilver,
      3 => AppColors.badgeBronze,
      _ => AppColors.textSecondary,
    };

    return CrexCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      borderColor: isTop3 ? rankColor.withOpacity(0.3) : null,
      child: Row(children: [
        SizedBox(
          width: 28,
          child: Text(
            '#${entry.rank}',
            style: AppTypography.labelLarge.copyWith(color: rankColor),
          ),
        ),
        const SizedBox(width: 10),
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.primaryAccent.withOpacity(0.1),
          backgroundImage: entry.profilePicture != null
              ? NetworkImage(entry.profilePicture!)
              : null,
          child: entry.profilePicture == null
              ? Text(
                  entry.username[0].toUpperCase(),
                  style: AppTypography.labelLarge.copyWith(color: AppColors.primaryAccent),
                )
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(entry.username, style: AppTypography.labelLarge),
        ),
        Text(
          entry.value.toStringAsFixed(1),
          style: AppTypography.statValue.copyWith(
            color: AppColors.primaryAccent,
            fontSize: 18,
          ),
        ),
      ]),
    );
  }
}

// ── Shared widgets ─────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.primaryAccent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(title, style: AppTypography.headingSmall),
      ]);
}

class _BigStat extends StatelessWidget {
  final String value;
  final String label;
  const _BigStat(this.value, this.label);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: AppTypography.scoreMedium),
          Text(label, style: AppTypography.statLabel),
        ],
      );
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatTile(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(
            value,
            style: AppTypography.statValue.copyWith(color: color, fontSize: 20),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.statLabel),
        ],
      );
}

class _VertDiv extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 0.5, height: 40, color: AppColors.divider);
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabBarDelegate(this.tabBar);

  @override
  Widget build(_, __, ___) => Container(
        color: AppColors.background,
        child: tabBar,
      );

  @override
  double get maxExtent => 48;
  @override
  double get minExtent => 48;
  @override
  bool shouldRebuild(_) => false;
}
