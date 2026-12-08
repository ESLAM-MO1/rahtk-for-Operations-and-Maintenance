import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/routing/app_router.dart';
import 'app_shell.dart';
import 'data.dart';
import 'ui.dart';

final class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 3,
      title: Strings.about,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          const SizedBox(height: AppSpacing.x4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sheet),
              child: rahtkImage(SiteData.factoryImage, height: 180),
            ),
          ),
          rahtkCard(
            padding: const EdgeInsets.all(AppSpacing.x4),
            content: Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.x4,
              runSpacing: AppSpacing.x4,
              children: <Widget>[
                for (final SiteBrand brand in SiteData.ecosystem)
                  GFAvatar(
                    size: 52,
                    shape: GFAvatarShape.square,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    backgroundColor: AppColors.surfaceRaised,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.x1),
                      child: Image.asset(brand.image, fit: BoxFit.contain),
                    ),
                  ),
              ],
            ),
          ),
          rahtkSectionTitle('من نحن'),
          rahtkCard(
            content: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  Strings.homeBrief,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    height: 1.7,
                  ),
                ),
                SizedBox(height: AppSpacing.x3),
                Text(
                  'راحتك للتشغيل والصيانة هي الذراع التشغيلي لمنظومة راحتك. من مصنعنا بالرياض نُصنع المنظفات، ومن فرقنا في الموقع نُشغّل ونصون المدارس والمنشآت والمساجد، بعقد واحد وفاتورة واحدة ومشرف مسؤول.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
                SizedBox(height: AppSpacing.x3),
                GFBadge(
                  text: 'منظومة واحدة | علامة واحدة | وعد واحد: راحتك',
                  color: AppColors.primaryContainer,
                  textColor: AppColors.primary,
                  size: GFSize.SMALL,
                ),
              ],
            ),
          ),
          rahtkSectionTitle(Strings.whyUs),
          rahtkCard(
            content: Column(
              children: <Widget>[
                for (final String item in SiteData.stats)
                  rahtkRow(icon: Icons.check_circle_outline, title: item),
              ],
            ),
          ),
          rahtkSectionTitle('من نخدم'),
          rahtkCard(
            content: Wrap(
              spacing: AppSpacing.x2,
              runSpacing: AppSpacing.x2,
              children: <Widget>[
                for (final String sector in SiteData.sectors)
                  GFBadge(
                    text: sector,
                    color: AppColors.surfaceSunken,
                    textColor: AppColors.primary,
                    size: GFSize.MEDIUM,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: rahtkButton(
              Strings.requestQuote,
              icon: Icons.request_quote_outlined,
              onPressed: () => context.push(AppRoutes.quote),
            ),
          ),
        ],
      ),
    );
  }
}
