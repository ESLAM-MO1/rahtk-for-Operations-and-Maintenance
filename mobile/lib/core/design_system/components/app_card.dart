import 'package:flutter/material.dart';

import '../tokens.dart';

final class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.x4),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.color,
    this.highlight = false,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Color? color;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: margin,
      child: Material(
        color: color ?? palette.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.container),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.container),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.container),
              border: Border.all(
                color: highlight
                    ? palette.primary.withValues(alpha: 0.4)
                    : palette.border,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

final class AppBand extends StatelessWidget {
  const AppBand({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.x5),
    this.color,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? palette.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        border: Border.all(color: palette.border),
      ),
      child: child,
    );
  }
}

final class AppPrimaryPanel extends StatelessWidget {
  const AppPrimaryPanel({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.x6),
    this.color,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? palette.primary,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: child,
    );
  }
}
