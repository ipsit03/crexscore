import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/constants/app_constants.dart';

enum ScoreButtonSize { normal, small }

class ScoreButton extends StatefulWidget {
  final String label;
  final String? sublabel;
  final Color color;
  final VoidCallback onTap;
  final bool isAccent;
  final ScoreButtonSize size;

  const ScoreButton({
    super.key,
    required this.label,
    this.sublabel,
    required this.color,
    required this.onTap,
    this.isAccent = false,
    this.size = ScoreButtonSize.normal,
  });

  @override
  State<ScoreButton> createState() => _ScoreButtonState();
}

class _ScoreButtonState extends State<ScoreButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    _glow = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = widget.size == ScoreButtonSize.small;
    final height = isSmall ? 52.0 : AppConstants.scoringButtonSize;

    return Expanded(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Transform.scale(
          scale: _scale.value,
          child: GestureDetector(
            onTapDown: (_) {
              HapticFeedback.lightImpact();
              _ctrl.forward();
            },
            onTapUp: (_) {
              _ctrl.reverse();
              widget.onTap();
            },
            onTapCancel: () => _ctrl.reverse(),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: widget.isAccent
                    ? widget.color.withOpacity(0.12)
                    : AppColors.cardBackgroundElevated,
                borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
                border: Border.all(
                  color: widget.isAccent
                      ? widget.color.withOpacity(0.4 + _glow.value * 0.3)
                      : AppColors.divider,
                  width: widget.isAccent ? 1.5 : 0.5,
                ),
                boxShadow: widget.isAccent
                    ? [
                        BoxShadow(
                          color: widget.color
                              .withOpacity(0.1 + _glow.value * 0.2),
                          blurRadius: 12 + _glow.value * 8,
                          spreadRadius: _glow.value * 2,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.label,
                    style: (isSmall
                            ? AppTypography.headingSmall
                            : AppTypography.scoreLarge)
                        .copyWith(
                      color: widget.isAccent ? widget.color : AppColors.textPrimary,
                      fontSize: isSmall ? 18 : 32,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (widget.sublabel != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      widget.sublabel!,
                      style: AppTypography.caption.copyWith(
                        color: widget.color.withOpacity(0.7),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
