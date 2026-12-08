import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';

import '../../core/design_system/tokens.dart';

const EdgeInsets kCardMargin = EdgeInsets.symmetric(
  horizontal: AppSpacing.x4,
  vertical: AppSpacing.x2,
);

Widget rahtkSectionTitle(String text, {Widget? action}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.x4,
      AppSpacing.x6,
      AppSpacing.x4,
      AppSpacing.x3,
    ),
    child: Row(
      children: <Widget>[
        Expanded(
          child: GFTypography(
            text: text,
            type: GFTypographyType.typo3,
            showDivider: false,
            textColor: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (action != null) action,
      ],
    ),
  );
}

Widget rahtkCard({
  GFListTile? title,
  Widget? content,
  Image? image,
  List<Widget>? actions,
  EdgeInsets margin = kCardMargin,
  EdgeInsets padding = const EdgeInsets.all(AppSpacing.x4),
  Color color = AppColors.surfaceRaised,
}) {
  return GFCard(
    color: color,
    elevation: 1,
    margin: margin,
    padding: padding,
    borderRadius: BorderRadius.circular(AppRadius.sheet),
    showImage: image != null,
    image: image,
    boxFit: BoxFit.cover,
    title: title,
    content: content,
    buttonBar: actions == null
        ? null
        : GFButtonBar(
            alignment: WrapAlignment.start,
            spacing: AppSpacing.x2,
            runSpacing: AppSpacing.x2,
            children: actions,
          ),
  );
}

Widget rahtkCardTitle(String text, {IconData? icon}) {
  return GFListTile(
    padding: EdgeInsets.zero,
    margin: EdgeInsets.zero,
    avatar: icon == null
        ? null
        : GFAvatar(
            size: 34,
            shape: GFAvatarShape.square,
            borderRadius: BorderRadius.circular(AppRadius.control),
            backgroundColor: AppColors.primaryContainer,
            foregroundColor: AppColors.primary,
            child: Icon(icon, size: 18),
          ),
    title: GFTypography(
      text: text,
      type: GFTypographyType.typo4,
      showDivider: false,
      textColor: AppColors.textPrimary,
      fontWeight: FontWeight.w700,
    ),
  );
}

Widget rahtkRow({
  required IconData icon,
  required String title,
  String? subtitle,
  VoidCallback? onTap,
}) {
  return GFListTile(
    avatar: GFAvatar(
      size: 38,
      backgroundColor: AppColors.primaryContainer,
      foregroundColor: AppColors.primary,
      child: Icon(icon, size: 19),
    ),
    titleText: title,
    subTitleText: subtitle,
    onTap: onTap,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.x2,
      vertical: AppSpacing.x3,
    ),
    margin: const EdgeInsets.symmetric(vertical: AppSpacing.x1),
    listItemTextColor: AppColors.textPrimary,
  );
}

Widget rahtkButton(
  String text, {
  VoidCallback? onPressed,
  IconData? icon,
  GFButtonType type = GFButtonType.solid,
  Color color = AppColors.primary,
  double size = GFSize.MEDIUM,
}) {
  return GFButton(
    text: text,
    icon: icon == null ? null : Icon(icon, size: 18),
    onPressed: onPressed,
    type: type,
    color: color,
    textColor: type == GFButtonType.solid ? AppColors.onPrimary : color,
    size: size,
    shape: GFButtonShape.pills,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.x5,
      vertical: AppSpacing.x2,
    ),
  );
}

Image rahtkNetworkImage(String url, {double? height, double? width}) {
  return Image.network(
    url,
    height: height,
    width: width,
    fit: BoxFit.cover,
    errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
      return Image.asset(
        'assets/brand/pkg-home.webp',
        height: height,
        width: width,
        fit: BoxFit.cover,
      );
    },
  );
}

Image rahtkImage(
  String asset, {
  double? height,
  double? width,
  BoxFit fit = BoxFit.cover,
}) {
  return Image.asset(
    asset,
    height: height,
    width: width,
    fit: fit,
    errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
      return Container(
        height: height,
        width: width,
        color: AppColors.primaryContainer,
        alignment: Alignment.center,
        child: Image.asset(
          'assets/brand/logo.png',
          height: (height ?? 80) * 0.55,
          fit: BoxFit.contain,
        ),
      );
    },
  );
}
