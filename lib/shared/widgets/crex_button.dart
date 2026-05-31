import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_constants.dart';

enum CrexButtonVariant { primary, secondary, outlined, ghost, danger }

class CrexButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final CrexButtonVariant variant;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final double? height;
  final double? fontSize;

  const CrexButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = CrexButtonVariant.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.leadingIcon,
    this.trailingIcon,
    this.height,
    this.fontSize,
  });

  @override
  State<CrexButton> createState() => _CrexButtonState();
}

class _CrexButtonState extends State<CrexButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.96).animate(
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
    final isDisabled = widget.onPressed == null || widget.isLoading;
    final config = _variantConfig(widget.variant, isDisabled);

    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (_, child) => Transform.scale(scale: _scaleAnim.value, child: child),
      child: GestureDetector(
        onTapDown: isDisabled ? null : (_) => _controller.forward(),
        onTapUp: isDisabled ? null : (_) => _controller.reverse(),
        onTapCancel: isDisabled ? null : () => _controller.reverse(),
        onTap: isDisabled ? null : widget.onPressed,
        child: AnimatedContainer(
          duration: AppConstants.fastAnimation,
          height: widget.height ?? 52,
          width: widget.isFullWidth ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: config.backgroundColor,
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
            border: config.borderColor != null
                ? Border.all(color: config.borderColor!, width: 1.5)
                : null,
            boxShadow: config.shadow,
          ),
          child: _buildChild(config),
        ),
      ),
    );
  }

  Widget _buildChild(_ButtonConfig config) {
    if (widget.isLoading) {
      return Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: config.foregroundColor,
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.leadingIcon != null) ...[
          Icon(widget.leadingIcon, color: config.foregroundColor, size: 18),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: AppTypography.buttonLarge.copyWith(
            color: config.foregroundColor,
            fontSize: widget.fontSize,
          ),
        ),
        if (widget.trailingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(widget.trailingIcon, color: config.foregroundColor, size: 18),
        ],
      ],
    );
  }

  _ButtonConfig _variantConfig(CrexButtonVariant variant, bool disabled) {
    if (disabled) {
      return _ButtonConfig(
        backgroundColor: AppColors.divider,
        foregroundColor: AppColors.textDisabled,
      );
    }
    return switch (variant) {
      CrexButtonVariant.primary => _ButtonConfig(
          backgroundColor: AppColors.primaryAccent,
          foregroundColor: AppColors.textInverse,
          shadow: [
            BoxShadow(
              color: AppColors.primaryAccent.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      CrexButtonVariant.secondary => _ButtonConfig(
          backgroundColor: AppColors.secondaryAccent,
          foregroundColor: AppColors.textInverse,
          shadow: [
            BoxShadow(
              color: AppColors.secondaryAccent.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      CrexButtonVariant.outlined => _ButtonConfig(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.primaryAccent,
          borderColor: AppColors.primaryAccent,
        ),
      CrexButtonVariant.ghost => _ButtonConfig(
          backgroundColor: AppColors.primaryAccent.withOpacity(0.08),
          foregroundColor: AppColors.primaryAccent,
        ),
      CrexButtonVariant.danger => _ButtonConfig(
          backgroundColor: AppColors.error,
          foregroundColor: Colors.white,
          shadow: [
            BoxShadow(
              color: AppColors.error.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
    };
  }
}

class _ButtonConfig {
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final List<BoxShadow>? shadow;

  const _ButtonConfig({
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
    this.shadow,
  });
}
