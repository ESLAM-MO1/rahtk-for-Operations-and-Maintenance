import 'package:flutter/material.dart';

import '../tokens.dart';

final class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.centered = false,
    super.key,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final List<Widget> column = <Widget>[
      if (eyebrow != null) ...<Widget>[
        Text(
          eyebrow!.toUpperCase(),
          style: AppTypography.micro.copyWith(
            color: palette.primary.withValues(alpha: 0.75),
            letterSpacing: 1.6,
          ),
        ),
        const SizedBox(height: AppSpacing.x2),
      ],
      Text(
        title,
        textAlign: centered ? TextAlign.center : TextAlign.start,
        style: AppTypography.headline.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w300,
          color: palette.primary,
        ),
      ),
      if (subtitle != null) ...<Widget>[
        const SizedBox(height: AppSpacing.x2),
        Text(
          subtitle!,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: AppTypography.body.copyWith(color: palette.textSecondary),
        ),
      ],
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x4,
        AppSpacing.x6,
        AppSpacing.x4,
        AppSpacing.x4,
      ),
      child: Column(
        crossAxisAlignment: centered
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: centered
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: column,
                ),
              ),
              if (actionLabel != null)
                TextButton(
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    foregroundColor: palette.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x2,
                    ),
                  ),
                  child: Text(actionLabel!),
                ),
            ],
          ),
          if (centered) ...<Widget>[
            const SizedBox(height: AppSpacing.x2),
            Container(
              width: 40,
              height: 3,
              decoration: BoxDecoration(
                color: palette.gold,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
