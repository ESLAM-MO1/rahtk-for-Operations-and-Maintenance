import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/routing/app_router.dart';
import 'app_shell.dart';

final class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static const List<({IconData icon, String label, String route})> entries =
      <({IconData icon, String label, String route})>[
        (
          icon: Icons.inventory_2_outlined,
          label: Strings.packages,
          route: AppRoutes.packages,
        ),
        (
          icon: Icons.request_quote_outlined,
          label: Strings.requestQuote,
          route: AppRoutes.quote,
        ),
        (icon: Icons.help_outline, label: Strings.faq, route: AppRoutes.faq),
        (
          icon: Icons.work_outline,
          label: Strings.careers,
          route: AppRoutes.careers,
        ),
        (
          icon: Icons.school_outlined,
          label: Strings.training,
          route: AppRoutes.training,
        ),
        (
          icon: Icons.info_outline,
          label: Strings.about,
          route: AppRoutes.about,
        ),
        (
          icon: Icons.description_outlined,
          label: Strings.profile,
          route: AppRoutes.profile,
        ),
        (
          icon: Icons.contact_support_outlined,
          label: Strings.contact,
          route: AppRoutes.contact,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 3,
      title: Strings.more,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.all(AppSpacing.x4),
            child: Text('كل خدمات راحتك', style: AppTypography.headline),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FCard(
              child: Column(
                children: <Widget>[
                  for (final entry in entries)
                    FTile(
                      prefix: CircleAvatar(
                        backgroundColor: AppColors.primaryContainer,
                        child: Icon(
                          entry.icon,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(entry.label, style: AppTypography.label),
                      suffix: const Icon(
                        Icons.chevron_left,
                        color: AppColors.textSecondary,
                      ),
                      onPress: () => context.push(entry.route),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
