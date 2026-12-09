import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens.dart';

final class AppTextField extends StatelessWidget {
  const AppTextField({
    this.controller,
    this.label,
    this.hint,
    this.help,
    this.error,
    this.keyboardType,
    this.maxLines = 1,
    this.textDirection,
    this.prefixIcon,
    this.suffix,
    this.enabled = true,
    this.inputFormatters,
    this.maxLength,
    this.autofillHints,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.obscureText = false,
    super.key,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? help;
  final String? error;
  final TextInputType? keyboardType;
  final int? maxLines;
  final TextDirection? textDirection;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final OutlineInputBorder fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      borderSide: BorderSide.none,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (label != null) ...<Widget>[
          Text(
            label!,
            style: AppTypography.label.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.x2),
        ],
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          minLines: maxLines == null ? 1 : null,
          textDirection: textDirection,
          enabled: enabled,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          onChanged: onChanged,
          obscureText: obscureText,
          style: AppTypography.body.copyWith(color: palette.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            errorText: error,
            filled: true,
            fillColor: palette.surfaceSunken,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x4,
              vertical: AppSpacing.x3,
            ),
            border: fieldBorder,
            enabledBorder: fieldBorder,
            focusedBorder: fieldBorder,
            disabledBorder: fieldBorder,
            errorBorder: fieldBorder,
            focusedErrorBorder: fieldBorder,
            prefixIcon: prefixIcon == null
                ? null
                : Icon(
                    prefixIcon,
                    size: AppSize.iconMedium,
                    color: palette.textSecondary,
                  ),
            suffixIcon: suffix,
            counterText: '',
          ),
        ),
        if (help != null) ...<Widget>[
          const SizedBox(height: AppSpacing.x2),
          Text(
            help!,
            style: AppTypography.micro.copyWith(color: palette.textSecondary),
          ),
        ],
      ],
    );
  }
}

final class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    super.key,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppTypography.label.copyWith(color: palette.textPrimary),
        ),
        const SizedBox(height: AppSpacing.x2),
        Container(
          decoration: BoxDecoration(
            color: palette.surfaceSunken,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              items: items,
              onChanged: onChanged,
              isExpanded: true,
              hint: hint == null
                  ? null
                  : Text(
                      hint!,
                      style: AppTypography.body.copyWith(
                        color: palette.textDisabled,
                      ),
                    ),
              style: AppTypography.body.copyWith(color: palette.textPrimary),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: palette.textSecondary,
              ),
              dropdownColor: palette.surfaceRaised,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
          ),
        ),
      ],
    );
  }
}
