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
          const _StatsStrip(),
          rahtkSectionTitle(
            Strings.bestSellers,
            action: _sectionAction(Strings.viewAll, AppRoutes.shop),
          ),
          const _BestSellers(),
          rahtkSectionTitle('منظومة راحتك'),
          const _Ecosystem(),
          rahtkSectionTitle(Strings.ourServices),
          const _ServicesCard(),
          rahtkSectionTitle(
            Strings.packages,
            action: _sectionAction(Strings.viewAll, AppRoutes.packages),
          ),
          const _PackagesCarousel(),
          rahtkSectionTitle(Strings.whyUs),
          const _WhyUs(),
          rahtkSectionTitle('آراء عملائنا'),
          const _Reviews(),
          const _FacilityCta(),
        ],
      ),
    );
  }

  static Widget _sectionAction(String label, String route) {
    return Builder(
      builder: (BuildContext context) => GFButton(
        text: label,
        onPressed: () => context.push(route),
        type: GFButtonType.outline2x,
        color: AppColors.primary,
        textColor: AppColors.primary,
        size: GFSize.SMALL,
        shape: GFButtonShape.pills,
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
          height: 380,
          width: double.infinity,
          image: const AssetImage(SiteData.heroImage),
          color: AppColors.primaryDeep,
          boxFit: BoxFit.cover,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          colorFilter: ColorFilter.mode(
            AppColors.primaryDeep.withValues(alpha: 0.86),
            BlendMode.srcOver,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.x5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const GFBadge(
                  text: SiteData.factoryBadge,
                  color: AppColors.gold,
                  textColor: AppColors.onAccent,
                  size: GFSize.SMALL,
                ),
                const SizedBox(height: AppSpacing.x3),
                const GFTypography(
                  text: SiteData.heroTitle,
                  type: GFTypographyType.typo2,
                  showDivider: false,
                  textColor: AppColors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: AppSpacing.x3),
                Text(
                  SiteData.heroDescription,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.onPrimary.withValues(alpha: 0.92),
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AppSpacing.x5),
                GFButtonBar(
                  alignment: WrapAlignment.start,
                  spacing: AppSpacing.x2,
                  runSpacing: AppSpacing.x2,
                  children: <Widget>[
                    rahtkButton(
                      Strings.shopNow,
                      icon: Icons.shopping_bag_outlined,
                      onPressed: () => context.push(AppRoutes.shop),
                    ),
                    rahtkButton(
                      Strings.requestQuote,
                      icon: Icons.request_quote_outlined,
                      color: AppColors.gold,
                      onPressed: () => context.push(AppRoutes.quote),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _StatsStrip extends StatelessWidget {
  const _StatsStrip();

  @override
  Widget build(BuildContext context) {
    return rahtkCard(
      padding: const EdgeInsets.all(AppSpacing.x4),
      content: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.x2,
        runSpacing: AppSpacing.x2,
        children: <Widget>[
          for (final SiteStat stat in SiteData.siteStats)
            GFBadge(
              text: '${stat.value}  ${stat.label}',
              color: AppColors.primaryContainer,
              textColor: AppColors.onPrimaryContainer,
              size: GFSize.SMALL,
            ),
        ],
      ),
    );
  }
}

final class _BestSellers extends StatelessWidget {
  const _BestSellers();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.x2,
        mainAxisSpacing: AppSpacing.x2,
        childAspectRatio: 0.76,
      ),
      itemCount: SiteData.bestSellers.length,
      itemBuilder: (BuildContext context, int index) {
        final SiteProduct product = SiteData.bestSellers[index];
        return GFCard(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          borderRadius: BorderRadius.circular(AppRadius.container),
          elevation: 1,
          showImage: true,
          image: rahtkImage(product.image, height: 104),
          boxFit: BoxFit.cover,
          content: Padding(
            padding: const EdgeInsets.all(AppSpacing.x3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  product.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  product.price,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

final class _Ecosystem extends StatelessWidget {
  const _Ecosystem();

  @override
  Widget build(BuildContext context) {
    return rahtkCard(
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
    );
  }
}

final class _ServicesCard extends StatelessWidget {
  const _ServicesCard();

  static IconData iconFor(String icon) {
    switch (icon) {
      case 'maintenance':
        return Icons.build_outlined;
      case 'deep':
        return Icons.auto_awesome;
      default:
        return Icons.cleaning_services_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return rahtkCard(
      image: rahtkImage(SiteData.servicesImage, height: 120),
      padding: const EdgeInsets.only(top: AppSpacing.x2),
      content: Column(
        children: <Widget>[
          for (final SiteService service in SiteData.services)
            rahtkRow(
              icon: iconFor(service.icon),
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
      height: 392,
      viewportFraction: 1,
      hasPagination: false,
      autoPlay: true,
      autoPlayInterval: const Duration(seconds: 7),
      items: SiteData.packages.map((SitePackage package) {
        return GFCard(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.x3),
          padding: EdgeInsets.zero,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          elevation: 1,
          showImage: true,
          image: rahtkImage(package.image, height: 168),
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
                Row(
                  children: <Widget>[
                    GFBadge(
                      text: package.audience,
                      color: AppColors.primaryContainer,
                      textColor: AppColors.onPrimaryContainer,
                      size: GFSize.SMALL,
                    ),
                    const SizedBox(width: AppSpacing.x2),
                    Text(
                      package.contents,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  package.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Row(
                  children: <Widget>[
                    Text(
                      package.oldPrice,
                      style: const TextStyle(
                        color: AppColors.textDisabled,
                        fontSize: 12,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.x2),
                    Expanded(
                      child: GFTypography(
                        text: package.price,
                        type: GFTypographyType.typo4,
                        showDivider: false,
                        textColor: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    GFButton(
                      text: Strings.viewAll,
                      size: GFSize.SMALL,
                      shape: GFButtonShape.pills,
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

  @override
  Widget build(BuildContext context) {
    return rahtkCard(
      content: Column(
        children: <Widget>[
          for (final SiteTrust item in SiteData.trustItems)
            GFListTile(
              avatar: const GFAvatar(
                size: 38,
                backgroundColor: AppColors.primaryContainer,
                foregroundColor: AppColors.primary,
                child: Icon(Icons.verified_outlined, size: 19),
              ),
              titleText: item.title,
              subTitleText: item.text,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.x2,
                vertical: AppSpacing.x2,
              ),
            ),
        ],
      ),
    );
  }
}

final class _Reviews extends StatelessWidget {
  const _Reviews();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (final SiteReview review in SiteData.reviews)
          rahtkCard(
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.star, color: AppColors.gold, size: 16),
                    const Icon(Icons.star, color: AppColors.gold, size: 16),
                    const Icon(Icons.star, color: AppColors.gold, size: 16),
                    const Icon(Icons.star, color: AppColors.gold, size: 16),
                    const Icon(Icons.star, color: AppColors.gold, size: 16),
                    const SizedBox(width: AppSpacing.x2),
                    Text(
                      review.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  review.quote,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  review.role,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
      ],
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
