import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_button.dart';
import 'app_card.dart';

final class LoadingView extends StatelessWidget {
  const LoadingView({this.label, super.key});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CircularProgressIndicator(color: palette.primary),
            if (label != null) ...<Widget>[
              const SizedBox(height: AppSpacing.x4),
              Text(
                label!,
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class StateMessage extends StatelessWidget {
  const StateMessage({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x6),
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.x6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Icon(icon, size: 28, color: palette.primary),
              ),
              const SizedBox(height: AppSpacing.x4),
              Text(
                title,
                style: AppTypography.title.copyWith(color: palette.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                body,
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(height: AppSpacing.x5),
                AppButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  variant: AppButtonVariant.outline,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    this.width,
    this.height = 14,
    this.radius = AppRadius.control,
    super.key,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: palette.surfaceSunken,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

final class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SkeletonBox(height: 140, radius: AppRadius.container),
        SizedBox(height: AppSpacing.x2),
        SkeletonBox(width: 60, height: 10),
        SizedBox(height: AppSpacing.x1),
        SkeletonBox(height: 12),
        SizedBox(height: AppSpacing.x1),
        SkeletonBox(width: 80, height: 12),
      ],
    );
  }
}
