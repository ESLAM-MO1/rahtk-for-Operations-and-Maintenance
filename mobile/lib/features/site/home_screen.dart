import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/routing/app_router.dart';
import 'app_shell.dart';
import 'data.dart';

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
          const _HeroCard(),
          const SizedBox(height: AppSpacing.x5),
          const _QuickActions(),
          const SizedBox(height: AppSpacing.x6),
          const _Stats(),
          const SizedBox(height: AppSpacing.x6),
          const _SectionTitle(
            title: Strings.bestSellers,
            route: AppRoutes.packages,
          ),
          const _PackagesStrip(),
          const SizedBox(height: AppSpacing.x6),
          const _SectionTitle(title: Strings.whyUs),
          const _WhyUs(),
          const SizedBox(height: AppSpacing.x6),
          const _FacilityCta(),
        ],
      ),
    );
  }
}

final class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x4,
        AppSpacing.x4,
        AppSpacing.x4,
        0,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        child: Stack(
          children: <Widget>[
            Image.network(
              SiteData.heroImage,
              height: 230,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(height: 230, color: AppColors.primary),
            ),
            Container(
              height: 230,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    AppColors.primaryDeep.withValues(alpha: 0.92),
                    AppColors.primary.withValues(alpha: 0.55),
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.x5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x3,
                        vertical: AppSpacing.x1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppRadius.control),
                      ),
                      child: Text(
                        'مصنع سعودي معتمد',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.gold,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    Text(
                      Strings.homeHeadline,
                      style: AppTypography.headline.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      Strings.homeBrief,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body.copyWith(
                        color: AppColors.onPrimary.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
          icon: Icons.build_outlined,
          label: Strings.navServices,
          route: AppRoutes.services,
        ),
        (
          icon: Icons.request_quote_outlined,
          label: Strings.requestQuote,
          route: AppRoutes.quote,
        ),
        (icon: Icons.help_outline, label: Strings.faq, route: AppRoutes.faq),
      ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.x4),
        itemBuilder: (BuildContext context, int index) {
          final action = actions[index];
          return GestureDetector(
            onTap: () => context.push(action.route),
            child: SizedBox(
              width: 68,
              child: Column(
                children: <Widget>[
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryContainer,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      action.icon,
                      color: AppColors.primary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    action.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

final class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
      child: FCard(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x4),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 46,
              crossAxisSpacing: AppSpacing.x3,
            ),
            itemCount: SiteData.stats.length,
            itemBuilder: (BuildContext context, int index) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  const Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.x2),
                  Expanded(
                    child: Text(
                      SiteData.stats[index],
                      style: AppTypography.caption,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

final class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.route});
  final String title;
  final String? route;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(title, style: AppTypography.titleLarge),
          if (route != null)
            TextButton(
              onPressed: () => context.push(route!),
              child: const Text(Strings.viewAll),
            ),
        ],
      ),
    );
  }
}

final class _PackagesStrip extends StatelessWidget {
  const _PackagesStrip();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
        itemCount: SiteData.packages.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.x3),
        itemBuilder: (BuildContext context, int index) {
          final item = SiteData.packages[index];
          return GestureDetector(
            onTap: () => context.push(AppRoutes.packages),
            child: SizedBox(
              width: 156,
              child: FCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      child: Image.network(
                        item.image,
                        height: 96,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 96,
                          color: AppColors.cream,
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Text(item.name, style: AppTypography.label),
                    Text(
                      item.price,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

final class _WhyUs extends StatelessWidget {
  const _WhyUs();

  @override
  Widget build(BuildContext context) {
    const List<String> items = <String>[
      'تصنيع مرخّص: منتجات مسجّلة في هيئة الغذاء والدواء',
      'مواد آمنة: تركيبات مطابقة للمواصفات السعودية',
      'رقابة على كل دفعة: فحص قبل التغليف وتتبّع لكل رقم تشغيلة',
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
      child: FCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final String item in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.x2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(
                      Icons.verified_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.x2),
                    Expanded(child: Text(item, style: AppTypography.body)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final class _FacilityCta extends StatelessWidget {
  const _FacilityCta();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
      child: FCard(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x5),
          child: Column(
            children: <Widget>[
              const Text(
                'تشغيل وصيانة بعقد واحد',
                textAlign: TextAlign.center,
                style: AppTypography.titleLarge,
              ),
              const SizedBox(height: AppSpacing.x2),
              const Text(
                'عمالة نظافة مدرّبة، وصيانة سباكة وكهرباء وتكييف، وتنظيف خزانات وسجاد وواجهات. عقود شهرية وسنوية بفاتورة واحدة ومشرف مسؤول.',
                textAlign: TextAlign.center,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.x4),
              FButton(
                onPress: () => context.push(AppRoutes.quote),
                child: const Text(Strings.requestQuote),
              ),
              const SizedBox(height: AppSpacing.x2),
              FButton(
                variant: FButtonVariant.outline,
                onPress: () => launchUrl(Uri.parse(SiteData.whatsapp)),
                child: const Text('تواصل واتساب'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
