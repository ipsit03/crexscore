import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_constants.dart';

/// Achievement badge widget
class AchievementBadge extends StatelessWidget {
  final String id;
  final String label;
  final IconData icon;
  final Color color;
  final bool earned;
  final bool showLabel;
  final double size;

  const AchievementBadge({
    super.key,
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    this.earned = true,
    this.showLabel = true,
    this.size = 56,
  });

  static const Map<String, _BadgeConfig> _configs = {
    AppConstants.achievementCentury: _BadgeConfig(
      label: 'Century',
      icon: Icons.looks_one_rounded,
      color: AppColors.badgeGold,
    ),
    AppConstants.achievementHalfCentury: _BadgeConfig(
      label: 'Half Century',
      icon: Icons.looks_two_rounded,
      color: AppColors.badgeSilver,
    ),
    AppConstants.achievementFiveWickets: _BadgeConfig(
      label: '5 Wickets',
      icon: Icons.sports_cricket,
      color: AppColors.error,
    ),
    AppConstants.achievementMVP: _BadgeConfig(
      label: 'MVP',
      icon: Icons.military_tech_rounded,
      color: AppColors.badgeGold,
    ),
    AppConstants.achievementOrangeCap: _BadgeConfig(
      label: 'Orange Cap',
      icon: Icons.workspace_premium_rounded,
      color: Color(0xFFFF6D00),
    ),
    AppConstants.achievementPurpleCap: _BadgeConfig(
      label: 'Purple Cap',
      icon: Icons.workspace_premium_rounded,
      color: Color(0xFFAA00FF),
    ),
    AppConstants.achievementWinningCaptain: _BadgeConfig(
      label: 'W. Captain',
      icon: Icons.emoji_events_rounded,
      color: AppColors.tertiaryAccent,
    ),
    AppConstants.achievementHattrick: _BadgeConfig(
      label: 'Hat-trick',
      icon: Icons.local_fire_department_rounded,
      color: AppColors.error,
    ),
  };

  static AchievementBadge fromId(
    String achievementId, {
    bool earned = true,
    bool showLabel = true,
    double size = 56,
  }) {
    final config = _configs[achievementId] ??
        const _BadgeConfig(
          label: 'Achievement',
          icon: Icons.star_rounded,
          color: AppColors.badgeGold,
        );
    return AchievementBadge(
      id: achievementId,
      label: config.label,
      icon: config.icon,
      color: config.color,
      earned: earned,
      showLabel: showLabel,
      size: size,
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveColor = earned ? color : AppColors.textDisabled;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: effectiveColor.withOpacity(0.12),
            border: Border.all(
              color: effectiveColor.withOpacity(earned ? 0.6 : 0.2),
              width: 1.5,
            ),
            boxShadow: earned
                ? [
                    BoxShadow(
                      color: effectiveColor.withOpacity(0.25),
                      blurRadius: 12,
                      spreadRadius: 0,
                    ),
                  ]
                : null,
          ),
          child: Icon(icon, color: effectiveColor, size: size * 0.44),
        ),
        if (showLabel) ...[
          const SizedBox(height: 6),
          SizedBox(
            width: size + 8,
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: effectiveColor,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}

/// Inline tag/chip
class CrexTag extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;
  final bool filled;

  const CrexTag({
    super.key,
    required this.label,
    this.color,
    this.icon,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primaryAccent;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: icon != null ? 8 : 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: filled ? c : c.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppConstants.chipRadius),
        border: Border.all(color: c.withOpacity(0.3), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: filled ? AppColors.textInverse : c, size: 12),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: filled ? AppColors.textInverse : c,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Live indicator dot
class LiveIndicator extends StatefulWidget {
  const LiveIndicator({super.key});

  @override
  State<LiveIndicator> createState() => _LiveIndicatorState();
}

class _LiveIndicatorState extends State<LiveIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, __) => Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.liveIndicator.withOpacity(_pulse.value),
              boxShadow: [
                BoxShadow(
                  color: AppColors.liveIndicator.withOpacity(_pulse.value * 0.5),
                  blurRadius: 6,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          'LIVE',
          style: AppTypography.overline.copyWith(
            color: AppColors.liveIndicator,
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}

class _BadgeConfig {
  final String label;
  final IconData icon;
  final Color color;
  const _BadgeConfig({
    required this.label,
    required this.icon,
    required this.color,
  });
}
