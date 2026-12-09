import 'package:flutter/material.dart';

import '../tokens.dart';

final class AppPage extends StatelessWidget {
  const AppPage({
    required this.title,
    required this.child,
    this.eyebrow,
    this.actions = const <Widget>[],
    this.showBack = true,
    this.bottomBar,
    super.key,
  });

  final String title;
  final String? eyebrow;
  final Widget child;
  final List<Widget> actions;
  final bool showBack;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surfaceSunken,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (eyebrow != null)
              Text(
                eyebrow!,
                style: AppTypography.micro.copyWith(
                  color: palette.primary.withValues(alpha: 0.8),
                ),
              ),
            Text(
              title,
              style: AppTypography.title.copyWith(color: palette.textPrimary),
            ),
          ],
        ),
        actions: actions,
      ),
      bottomNavigationBar: bottomBar == null
          ? null
          : Container(
              decoration: BoxDecoration(
                color: palette.surfaceRaised,
                border: Border(top: BorderSide(color: palette.border)),
              ),
              child: SafeArea(top: false, child: bottomBar!),
            ),
      body: SafeArea(top: false, child: child),
    );
  }
}

final class AppBottomBar extends StatelessWidget {
  const AppBottomBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x4,
        AppSpacing.x3,
        AppSpacing.x4,
        AppSpacing.x3,
      ),
      child: child,
    );
  }
}

EdgeInsets bottomInset(BuildContext context) {
  final MediaQueryData media = MediaQuery.of(context);
  return EdgeInsets.only(
    bottom: MediaQuery.viewInsetsOf(context).bottom + media.padding.bottom,
  );
}

void showAppMessage(
  BuildContext context,
  String message, {
  bool error = false,
}) {
  final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: <Widget>[
          Icon(
            error ? Icons.error_outline : Icons.check_circle_outline,
            size: 18,
            color: error ? palette.errorContainer : palette.gold,
          ),
          const SizedBox(width: AppSpacing.x2),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: error ? palette.primaryDeep : palette.primaryDeep,
    ),
  );
}
