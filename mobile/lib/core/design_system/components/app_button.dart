import 'package:flutter/material.dart';

import '../tokens.dart';

enum AppButtonVariant { filled, outline, ghost, gold, destructive }

enum AppButtonSize { small, medium, large }

final class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.size = AppButtonSize.medium,
    this.icon,
    this.expand = false,
    this.busy = false,
    this.busyLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool expand;
  final bool busy;
  final String? busyLabel;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;

    final double height = switch (size) {
      AppButtonSize.small => 38,
      AppButtonSize.medium => AppSize.buttonHeight,
      AppButtonSize.large => 52,
    };
    final TextStyle style = switch (size) {
      AppButtonSize.small => AppTypography.caption.copyWith(
        fontWeight: FontWeight.w600,
      ),
      AppButtonSize.large => AppTypography.bodyLarge.copyWith(
        fontWeight: FontWeight.w600,
      ),
      AppButtonSize.medium => AppTypography.label,
    };
    final double horizontal = switch (size) {
      AppButtonSize.small => AppSpacing.x3,
      AppButtonSize.large => AppSpacing.x6,
      AppButtonSize.medium => AppSpacing.x5,
    };
    final double radius = size == AppButtonSize.large
        ? AppRadius.card
        : AppRadius.control;

    final bool enabled = onPressed != null && !busy;
    final (Color bg, Color fg, BorderSide side) = switch (variant) {
      AppButtonVariant.filled => (
        palette.primary,
        palette.onPrimary,
        BorderSide.none,
      ),
      AppButtonVariant.gold => (
        palette.gold,
        palette.onAccent,
        BorderSide.none,
      ),
      AppButtonVariant.outline => (
        palette.surfaceRaised,
        palette.textPrimary,
        BorderSide(color: palette.borderStrong),
      ),
      AppButtonVariant.ghost => (
        Colors.transparent,
        palette.primary,
        BorderSide.none,
      ),
      AppButtonVariant.destructive => (
        palette.errorContainer,
        palette.error,
        BorderSide.none,
      ),
    };

    final Widget content = busy
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              ),
              if (busyLabel != null) ...<Widget>[
                const SizedBox(width: AppSpacing.x2),
                Text(busyLabel!, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(
                  icon,
                  size: size == AppButtonSize.small ? 15 : 18,
                  color: fg,
                ),
                const SizedBox(width: AppSpacing.x2),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    return Semantics(
      button: true,
      child: Material(
        color: enabled ? bg : palette.surfaceSunken,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(radius),
          child: Container(
            height: height,
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: side == BorderSide.none
                  ? null
                  : Border.fromBorderSide(side),
            ),
            alignment: Alignment.center,
            child: DefaultTextStyle.merge(
              style: style.copyWith(
                color: enabled ? fg : palette.textDisabled,
                fontWeight: FontWeight.w600,
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: enabled ? fg : palette.textDisabled),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget block(
    String label, {
    required VoidCallback? onPressed,
    AppButtonVariant variant = AppButtonVariant.filled,
    IconData? icon,
    bool busy = false,
    Key? key,
  }) {
    return AppButton(
      key: key,
      label: label,
      onPressed: onPressed,
      variant: variant,
      size: AppButtonSize.large,
      icon: icon,
      expand: true,
      busy: busy,
    );
  }
}
