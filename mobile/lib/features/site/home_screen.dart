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

final class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 0,
      title: Strings.appName,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          const _Hero(),
          const _QuickActions(),
          rahtkSectionTitle(Strings.ourServices),
          const _ServicesCard(),
          rahtkSectionTitle(Strings.bestSellers),
          const _PackagesCarousel(),
          rahtkSectionTitle(Strings.whyUs),
          const _WhyUs(),
          const _FacilityCta(),
        ],
      ),
    );
  }
}

final class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x4,
        AppSpacing.x4,
        AppSpacing.x4,
        AppSpacing.x2,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        child: GFImageOverlay(
          height: 250,
          width: double.infinity,
          image: const NetworkImage(SiteData.heroImage),
          boxFit: BoxFit.cover,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          colorFilter: ColorFilter.mode(
            AppColors.primaryDeep.withValues(alpha: 0.62),
            BlendMode.srcOver,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.x5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                const GFBadge(
                  text: 'مصنع سعودي معتمد',
                  color: AppColors.gold,
                  textColor: AppColors.onAccent,
                  size: GFSize.SMALL,
                ),
                const SizedBox(height: AppSpacing.x3),
                const GFTypography(
                  text: Strings.homeHeadline,
                  type: GFTypographyType.typo2,
                  showDivider: false,
                  textColor: AppColors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  Strings.homeBrief,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.onPrimary.withValues(alpha: 0.9),
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
                rahtkButton(
                  Strings.shopNow,
                  icon: Icons.shopping_bag_outlined,
                  onPressed: () => context.push(AppRoutes.shop),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _QuickActions extends StatelessWidget {
  const _QuickActions();

  static const List<({IconData icon, String label, String route})> actions =
      <({IconData icon, String label, String route})>[
        (
          icon: Icons.shopping_bag_outlined,
          label: Strings.store,
          route: AppRoutes.shop,
        ),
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
          icon: Icons.phone_outlined,
          label: Strings.contact,
          route: AppRoutes.contact,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return rahtkCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x3,
        vertical: AppSpacing.x4,
      ),
      content: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.x2,
        runSpacing: AppSpacing.x2,
        children: <Widget>[
          for (final action in actions)
            GFButton(
              text: action.label,
              icon: Icon(action.icon, size: 18),
              onPressed: () => context.push(action.route),
              type: GFButtonType.outline,
              color: AppColors.primary,
              textColor: AppColors.primary,
              shape: GFButtonShape.pills,
              size: GFSize.SMALL,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.x4,
                vertical: AppSpacing.x2,
              ),
            ),
        ],
      ),
    );
  }
}

final class _ServicesCard extends StatelessWidget {
  const _ServicesCard();

  @override
  Widget build(BuildContext context) {
    return rahtkCard(
      content: Column(
        children: <Widget>[
          for (final service in SiteData.services)
            rahtkRow(
              icon: Icons.cleaning_services_outlined,
              title: service.title,
              subtitle: service.tagline,
              onTap: () => context.push(AppRoutes.services),
            ),
        ],
      ),
      actions: <Widget>[
        rahtkButton(
          Strings.viewAll,
          type: GFButtonType.outline,
          onPressed: () => context.push(AppRoutes.services),
        ),
      ],
    );
  }
}

final class _PackagesCarousel extends StatelessWidget {
  const _PackagesCarousel();

  @override
  Widget build(BuildContext context) {
    return GFCarousel(
      height: 310,
      viewportFraction: 0.82,
      hasPagination: true,
      autoPlay: true,
      autoPlayInterval: const Duration(seconds: 6),
      items: SiteData.packages.map((package) {
        return GFCard(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.x2),
          padding: EdgeInsets.zero,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          elevation: 1,
          showImage: true,
          image: rahtkImage(package.image, height: 150),
          content: Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                GFTypography(
                  text: package.name,
                  type: GFTypographyType.typo4,
                  showDivider: false,
                  textColor: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  package.audience,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  package.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: GFTypography(
                        text: package.price,
                        type: GFTypographyType.typo5,
                        showDivider: false,
                        textColor: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    rahtkButton(
                      Strings.viewAll,
                      size: GFSize.SMALL,
                      onPressed: () => context.push(AppRoutes.packages),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

final class _WhyUs extends StatelessWidget {
  const _WhyUs();

  static const List<String> items = <String>[
    'تصنيع مرخّص: منتجات مسجّلة في هيئة الغذاء والدواء',
    'مواد آمنة: تركيبات مطابقة للمواصفات السعودية',
    'رقابة على كل دفعة: فحص قبل التغليف وتتبّع لكل رقم تشغيلة',
  ];

  @override
  Widget build(BuildContext context) {
    return rahtkCard(
      content: Column(
        children: <Widget>[
          for (final item in items)
            rahtkRow(icon: Icons.verified_outlined, title: item),
        ],
      ),
    );
  }
}

final class _FacilityCta extends StatelessWidget {
  const _FacilityCta();

  @override
  Widget build(BuildContext context) {
    return rahtkCard(
      color: AppColors.primaryDeep,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const GFTypography(
            text: 'تشغيل وصيانة بعقد واحد',
            type: GFTypographyType.typo3,
            showDivider: false,
            textColor: AppColors.onPrimary,
            fontWeight: FontWeight.w700,
          ),
          const SizedBox(height: AppSpacing.x2),
          Text(
            'عمالة نظافة مدرّبة، وصيانة سباكة وكهرباء وتكييف، وتنظيف خزانات وسجاد وواجهات. عقود شهرية وسنوية بفاتورة واحدة ومشرف مسؤول.',
            style: TextStyle(
              color: AppColors.onPrimary.withValues(alpha: 0.85),
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
      actions: <Widget>[
        rahtkButton(
          Strings.requestQuote,
          icon: Icons.request_quote_outlined,
          color: AppColors.gold,
          onPressed: () => context.push(AppRoutes.quote),
        ),
        rahtkButton(
          'واتساب',
          icon: Icons.chat_outlined,
          type: GFButtonType.outline,
          color: AppColors.onPrimary,
          onPressed: () => launchUrl(Uri.parse(SiteData.whatsapp)),
        ),
      ],
    );
  }
}
