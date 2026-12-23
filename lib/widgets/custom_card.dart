  import 'package:flutter/material.dart';
  import '../core/constants/app_constants.dart';

  class CustomCard extends StatelessWidget {
    final Widget child;
    final VoidCallback? onTap;
    final Color? color;
    final Color? borderColor;
    final EdgeInsetsGeometry? padding;
    final double? borderRadius;

    const CustomCard({
      super.key,
      required this.child,
      this.onTap,
      this.color,
      this.borderColor,
      this.padding,
      this.borderRadius,
    });

    @override
    Widget build(BuildContext context) {
      final theme = Theme.of(context);
      final cardColor = color ?? theme.cardTheme.color ?? theme.colorScheme.surface;
      final finalRadius = borderRadius ?? AppConstants.radiusM;

      final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(finalRadius),
        side: BorderSide(
          color: borderColor ?? theme.colorScheme.outlineVariant.withAlpha(127),
          width: 1,
        ),
      );

      Widget content = Padding(
        padding: padding ?? const EdgeInsets.all(AppConstants.paddingM),
        child: child,
      );

      if (onTap != null) {
        content = InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(finalRadius),
          child: content,
        );
      }

      return Card(
        elevation: 0,
        color: cardColor,
        shape: shape,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }
  }