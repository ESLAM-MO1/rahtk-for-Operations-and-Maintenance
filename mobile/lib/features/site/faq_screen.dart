import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';

final class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 3,
      title: Strings.faq,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          const SizedBox(height: AppSpacing.x4),
          for (final FaqEntry entry in SiteData.faqs)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.x4,
                vertical: AppSpacing.x1,
              ),
              child: GFAccordion(
                title: entry.question,
                content: entry.answer,
                collapsedTitleBackgroundColor: AppColors.surfaceRaised,
                expandedTitleBackgroundColor: AppColors.primaryContainer,
                contentBackgroundColor: AppColors.surfaceRaised,
                textStyle: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                collapsedIcon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.primary,
                ),
                expandedIcon: const Icon(
                  Icons.keyboard_arrow_up,
                  color: AppColors.primary,
                ),
                titlePadding: const EdgeInsets.all(AppSpacing.x4),
                contentPadding: const EdgeInsets.all(AppSpacing.x4),
                titleBorderRadius: BorderRadius.circular(AppRadius.container),
                contentBorderRadius: BorderRadius.circular(AppRadius.container),
                margin: const EdgeInsets.symmetric(vertical: AppSpacing.x1),
              ),
            ),
        ],
      ),
    );
  }
}
