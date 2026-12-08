import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/routing/app_router.dart';
import 'app_shell.dart';
import 'data.dart';
import 'ui.dart';

final class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 1,
      title: Strings.navServices,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          const SizedBox(height: AppSpacing.x4),
          rahtkCard(
            color: AppColors.primary,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const GFTypography(
                  text: Strings.servicesTitle,
                  type: GFTypographyType.typo3,
                  showDivider: false,
                  textColor: AppColors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'فريق مقيم أو زيارات مجدولة، مشرف مسؤول، ومواد من مصنعنا. عقود شهرية وسنوية بفاتورة واحدة.',
                  style: TextStyle(
                    color: AppColors.onPrimary.withValues(alpha: 0.9),
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
          for (final SiteService service in SiteData.services)
            rahtkCard(
              image: rahtkImage(service.image, height: 132),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    service.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    service.tagline,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  Text(
                    service.intro,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  for (final String bullet in service.bullets)
                    rahtkRow(icon: Icons.check_circle_outline, title: bullet),
                ],
              ),
              actions: <Widget>[
                rahtkButton(
                  Strings.requestQuote,
                  icon: Icons.request_quote_outlined,
                  size: GFSize.SMALL,
                  onPressed: () => context.push(AppRoutes.quote),
                ),
                rahtkButton(
                  'واتساب',
                  icon: Icons.chat_outlined,
                  type: GFButtonType.outline,
                  size: GFSize.SMALL,
                  onPressed: () => launchUrl(Uri.parse(SiteData.whatsapp)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
