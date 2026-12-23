import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';

enum ButtonType { primary, secondary, text }

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final IconData? icon;
  final bool isLoading;
  final Color? color;
  final Color? textColor;
  final double? width;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.color,
    this.textColor,
    this.width,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.95,
      upperBound: 1.0,
      value: 1.0,
    );
    _scaleAnimation = _controller;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      _controller.reverse();
    }
  }

  void _onTapUp() {
    if (widget.onPressed != null && !widget.isLoading) {
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDisabled = widget.onPressed == null || widget.isLoading;

    Color buttonColor;
    Color textAndIconColor;
    BorderSide borderSide = BorderSide.none;

    switch (widget.type) {
      case ButtonType.primary:
        buttonColor = widget.color ?? theme.colorScheme.primary;
        textAndIconColor = widget.textColor ?? theme.colorScheme.onPrimary;
        if (isDisabled) {
          buttonColor = theme.colorScheme.onSurface.withValues(alpha: 0.12);
          textAndIconColor = theme.colorScheme.onSurface.withValues(alpha: 0.38);
        }
        break;
      case ButtonType.secondary:
        buttonColor = Colors.transparent;
        textAndIconColor = widget.textColor ?? widget.color ?? theme.colorScheme.primary;
        borderSide = BorderSide(
          color: isDisabled
              ? theme.colorScheme.onSurface.withValues(alpha: 0.12)
              : widget.color ?? theme.colorScheme.primary,
          width: 1.5,
        );
        if (isDisabled) {
          textAndIconColor = theme.colorScheme.onSurface.withValues(alpha: 0.38);
        }
        break;
      case ButtonType.text:
        buttonColor = Colors.transparent;
        textAndIconColor = widget.textColor ?? widget.color ?? theme.colorScheme.primary;
        if (isDisabled) {
          textAndIconColor = theme.colorScheme.onSurface.withValues(alpha: 0.38);
        }
        break;
    }

    Widget child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textAndIconColor),
            ),
          ),
          const SizedBox(width: AppConstants.paddingS),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: 18, color: textAndIconColor),
          const SizedBox(width: AppConstants.paddingS),
        ],
        Flexible(
          child: Text(
            widget.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: textAndIconColor,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );

    return ScaleTransition(
      scale: _scaleAnimation,
      child: SizedBox(
        width: widget.width,
        child: Material(
          color: buttonColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            side: borderSide,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isDisabled ? null : widget.onPressed,
            onTapDown: _onTapDown,
            onTapUp: (_) => _onTapUp(),
            onTapCancel: _onTapUp,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingL,
                vertical: AppConstants.paddingM,
              ),
              child: Center(
                widthFactor: 1.0,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
