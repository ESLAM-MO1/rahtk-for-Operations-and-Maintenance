import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/components/stars.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/money/money.dart';
import '../../core/routing/app_routes.dart';
import '../../core/utils/links.dart';
import '../shop/widgets/category_tile.dart';
import '../shop/widgets/product_card.dart';

final class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

final class _HomeScreenState extends State<HomeScreen> {
  late Future<(Bootstrap, List<SiteProduct>)> _future = _load();

  Future<(Bootstrap, List<SiteProduct>)> _load() async {
    final (Bootstrap bootstrap, List<SiteProduct> products) = await (
      SiteRepository.bootstrap(),
      SiteRepository.products(),
    ).wait;
    return (bootstrap, products);
  }

  Future<void> _refresh() async {
    setState(() {
      _future = SiteRepository.bootstrap(refresh: true).then(
        (Bootstrap bootstrap) async =>
            (bootstrap, await SiteRepository.products()),
      );
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      body: FutureBuilder<(Bootstrap, List<SiteProduct>)>(
        future: _future,
        builder:
            (
              BuildContext context,
              AsyncSnapshot<(Bootstrap, List<SiteProduct>)> snapshot,
            ) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const LoadingView(label: 'نجهز لك المتجر');
              }
              if (snapshot.hasError) {
                return StateMessage(
                  icon: Icons.cloud_off_outlined,
                  title: 'تعذر تحميل الصفحة',
                  body: snapshot.error is Exception
                      ? (snapshot.error as Exception)
                            .toString()
                            .split(':')
                            .last
                            .trim()
                      : 'تحقق من الاتصال ثم أعد المحاولة.',
                  actionLabel: 'إعادة المحاولة',
                  onAction: () => setState(() => _future = _load()),
                );
              }

              final (Bootstrap bootstrap, List<SiteProduct> products) =
                  snapshot.data!;
              final List<SiteProduct> bestSellers = products
                  .take(8)
                  .toList(growable: false);
              final List<Map<String, dynamic>> whyUs =
                  ((bootstrap.sections['why-us']?['items'] as List<Object?>?) ??
                          const <Object?>[])
                      .whereType<Map<String, dynamic>>()
                      .toList(growable: false);
              final String servicesCount = bootstrap.stats.isEmpty
                  ? '${bootstrap.categories.length}'
                  : bootstrap.stats.first.value;

              return RefreshIndicator(
                color: palette.primary,
                onRefresh: _refresh,
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.x6),
                  children: <Widget>[
                    _HomeHeader(
                      productsCount: products.length,
                      packagesCount: bootstrap.packages.length,
                      servicesCount: servicesCount,
                      location: bootstrap.contact.address,
                    ),
                    const _NewsSection(),
                    _SectionTitle(
                      title: 'تسوق حسب القسم',
                      subtitle: 'كل احتياجات النظافة في مكان واحد',
                      actionLabel: 'كل المنتجات',
                      onAction: () => context.go(AppRoutes.shop),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x4,
                      ),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: bootstrap.categories.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: AppSpacing.x3,
                              crossAxisSpacing: AppSpacing.x3,
                              childAspectRatio: 0.84,
                            ),
                        itemBuilder: (BuildContext context, int index) {
                          final SiteCategory category =
                              bootstrap.categories[index];
                          return CategoryTile(
                            category: category,
                            onTap: () =>
                                context.push(AppRoutes.category(category.slug)),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x6),
                    const _FactoryStory(),
                    if (whyUs.isNotEmpty) ...<Widget>[
                      _SectionTitle(
                        eyebrow: 'الثقة',
                        title:
                            bootstrap.sections['why-us']?['title']
                                ?.toString() ??
                            'لماذا راحتك؟',
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.x4,
                        ),
                        child: _WhyUsList(items: whyUs),
                      ),
                    ],
                    _SectionTitle(
                      eyebrow: 'اختيارات العملاء',
                      title: 'الأكثر مبيعاً',
                      actionLabel: 'عرض الكل',
                      onAction: () => context.go(AppRoutes.shop),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x4,
                      ),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: bestSellers.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: AppSpacing.x3,
                              crossAxisSpacing: AppSpacing.x3,
                              childAspectRatio: 0.55,
                            ),
                        itemBuilder: (BuildContext context, int index) {
                          final SiteProduct product = bestSellers[index];
                          return ProductCard(
                            product: product,
                            onTap: () =>
                                context.push(AppRoutes.product(product.slug)),
                          );
                        },
                      ),
                    ),
                    _SectionTitle(
                      title: 'باقات راحتك الجاهزة',
                      subtitle: 'كرتون كامل بسعر أوفر، يوصلك لباب البيت',
                      actionLabel: 'كل الباقات',
                      onAction: () => context.go(AppRoutes.packages),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x4,
                      ),
                      child: Column(
                        children: <Widget>[
                          for (final SitePackage item
                              in bootstrap.packages.take(3))
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.x3,
                              ),
                              child: _BundleCard(
                                item: item,
                                onTap: () =>
                                    context.push(AppRoutes.package(item.slug)),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const _FacilityCta(),
                    if (bootstrap.reviews.isNotEmpty) ...<Widget>[
                      const _SectionTitle(
                        eyebrow: 'تجارب حقيقية',
                        title: 'آراء عملائنا',
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.x4,
                        ),
                        child: Column(
                          children: <Widget>[
                            for (
                              int index = 0;
                              index < bootstrap.reviews.length;
                              index++
                            ) ...<Widget>[
                              if (index > 0)
                                const SizedBox(height: AppSpacing.x3),
                              _ReviewCard(review: bootstrap.reviews[index]),
                            ],
                          ],
                        ),
                      ),
                    ],
                    _WhatsAppCta(number: bootstrap.whatsappNumber),
                  ],
                ),
              );
            },
      ),
    );
  }
}

final class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.productsCount,
    required this.packagesCount,
    required this.servicesCount,
    required this.location,
  });

  final int productsCount;
  final int packagesCount;
  final String servicesCount;
  final String location;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final double topInset = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.x4,
          topInset + AppSpacing.x4,
          AppSpacing.x4,
          AppSpacing.x6,
        ),
        decoration: BoxDecoration(
          color: palette.primaryContainer,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(AppRadius.sheet),
          ),
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                _HeaderAction(
                  icon: Icons.menu,
                  tooltip: 'القائمة الرئيسية',
                  onTap: () => context.go(AppRoutes.more),
                ),
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Text(
                        'راحتك',
                        style: AppTypography.titleLarge.copyWith(
                          color: palette.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: palette.onPrimaryContainer.withValues(
                              alpha: 0.8,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.x1),
                          if (location.isNotEmpty)
                            Flexible(
                              child: Text(
                                location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.micro.copyWith(
                                  color: palette.onPrimaryContainer.withValues(
                                    alpha: 0.8,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                _HeaderAction(
                  icon: Icons.settings_outlined,
                  tooltip: 'الإعدادات',
                  onTap: () => context.push(AppRoutes.account),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x4),
            Material(
              color: palette.surfaceRaised,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: InkWell(
                onTap: () => context.push(AppRoutes.search),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x4,
                    vertical: AppSpacing.x3,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.search,
                        size: AppSize.iconMedium,
                        color: palette.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.x2),
                      Expanded(
                        child: Text(
                          'ابحث عن منتج، باقة، أو خدمة...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.x4),
            Row(
              children: <Widget>[
                Expanded(
                  child: _MetricTile(value: '$productsCount', label: 'منتجاً'),
                ),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: _MetricTile(
                    value: '$packagesCount',
                    label: 'باقات توفير',
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: _MetricTile(value: servicesCount, label: 'خدمة منشآت'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: palette.primary,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: AppSize.iconMedium,
              color: palette.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

final class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x2,
        vertical: AppSpacing.x2,
      ),
      decoration: BoxDecoration(
        color: palette.primary,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleLarge.copyWith(
              color: palette.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.micro.copyWith(
              color: palette.onPrimary.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

final class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x4,
        AppSpacing.x6,
        AppSpacing.x4,
        AppSpacing.x3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (eyebrow != null) ...<Widget>[
                  Text(
                    eyebrow!,
                    style: AppTypography.micro.copyWith(color: palette.primary),
                  ),
                  const SizedBox(height: AppSpacing.x1),
                ],
                Text(
                  title,
                  style: AppTypography.headline.copyWith(
                    fontSize: 22,
                    color: palette.textPrimary,
                  ),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    subtitle!,
                    style: AppTypography.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (actionLabel != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.x2),
              child: InkWell(
                onTap: onAction,
                borderRadius: BorderRadius.circular(AppRadius.control),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x1,
                    vertical: AppSpacing.x1,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        actionLabel!,
                        style: AppTypography.label.copyWith(
                          fontSize: 12,
                          color: palette.primary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.arrow_back, size: 14, color: palette.primary),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

final class _NewsSection extends StatelessWidget {
  const _NewsSection();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Column(
      children: <Widget>[
        _SectionTitle(
          title: 'أخبار راحتك',
          actionLabel: 'اطلب عرض سعر',
          onAction: () => context.push(AppRoutes.quote),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _NewsBanner(
                  background: palette.primaryContainer,
                  foreground: palette.onPrimaryContainer,
                  muted: palette.onPrimaryContainer.withValues(alpha: 0.8),
                  chipBackground: palette.primary,
                  chipForeground: palette.onPrimary,
                  chipLabel: 'تشغيل وصيانة',
                  title: 'راحتك للتشغيل والصيانة',
                  subtitle: 'عقود شهرية وسنوية للمنشآت',
                  onTap: () => context.push(AppRoutes.services),
                ),
              ),
              const SizedBox(width: AppSpacing.x3),
              Expanded(
                child: _NewsBanner(
                  background: palette.accent,
                  foreground: palette.onAccent,
                  muted: palette.brandBlue,
                  chipBackground: palette.surfaceRaised,
                  chipForeground: palette.onAccent,
                  chipLabel: 'سعر الجملة',
                  title: 'باقات التوفير',
                  subtitle: 'كرتون كامل يوصلك لباب البيت',
                  onTap: () => context.push(AppRoutes.packages),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _NewsBanner extends StatelessWidget {
  const _NewsBanner({
    required this.background,
    required this.foreground,
    required this.muted,
    required this.chipBackground,
    required this.chipForeground,
    required this.chipLabel,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Color background;
  final Color foreground;
  final Color muted;
  final Color chipBackground;
  final Color chipForeground;
  final String chipLabel;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 158,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.x3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x2,
                      vertical: AppSpacing.x1,
                    ),
                    decoration: BoxDecoration(
                      color: chipBackground,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      chipLabel,
                      style: AppTypography.micro.copyWith(
                        color: chipForeground,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(color: muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _FactoryStory extends StatelessWidget {
  const _FactoryStory();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    const List<(IconData, String)> trust = <(IconData, String)>[
      (Icons.verified_outlined, 'تصنيع مرخّص'),
      (Icons.eco_outlined, 'مواد آمنة'),
      (Icons.fact_check_outlined, 'رقابة على كل دفعة'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const AspectRatio(
              aspectRatio: 16 / 9,
              child: BrandImage('factory-illustration.webp'),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.x4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'من المصنع إلى منشأتك',
                    style: AppTypography.micro.copyWith(color: palette.primary),
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    'جودة ثابتة، من الإنتاج إلى التغليف',
                    style: AppTypography.headline.copyWith(
                      fontSize: 20,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'ننتج الصابون والمطهرات ومنظفات المنزل والصناعة في مصنعنا بالرياض، ونوفرها بسعر المفرد للبيت وبسعر الكرتون للمدارس والمساجد والفنادق. سعر واحد واضح، وتغليف آمن، وسحب واستبدال على أي دفعة غير مطابقة.',
                    style: AppTypography.body.copyWith(
                      color: palette.textSecondary,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  Wrap(
                    spacing: AppSpacing.x2,
                    runSpacing: AppSpacing.x2,
                    children: <Widget>[
                      for (final (IconData icon, String label) in trust)
                        _TrustChip(icon: icon, label: label),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  AppButton(
                    label: 'تعرف علينا أكثر',
                    size: AppButtonSize.small,
                    variant: AppButtonVariant.outline,
                    icon: Icons.arrow_back,
                    onPressed: () => context.push(AppRoutes.about),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _TrustChip extends StatelessWidget {
  const _TrustChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x3,
        vertical: AppSpacing.x1 + 2,
      ),
      decoration: BoxDecoration(
        color: palette.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: palette.primary),
          const SizedBox(width: AppSpacing.x1),
          Text(
            label,
            style: AppTypography.micro.copyWith(color: palette.textPrimary),
          ),
        ],
      ),
    );
  }
}

final class _WhyUsList extends StatelessWidget {
  const _WhyUsList({required this.items});

  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < items.length; index++) ...<Widget>[
            if (index > 0) Divider(height: 1, color: palette.border),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.x4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: palette.successContainer,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: palette.success,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.x3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          items[index]['title']?.toString() ?? '',
                          style: AppTypography.label.copyWith(
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          items[index]['text']?.toString() ?? '',
                          style: AppTypography.caption.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final class _BundleCard extends StatelessWidget {
  const _BundleCard({required this.item, required this.onTap});

  final SitePackage item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final bool hasDiscount =
        item.comparePrice != null && item.comparePrice! > item.price;
    return Material(
      color: palette.surfaceRaised,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: palette.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AspectRatio(
                aspectRatio: 4 / 3,
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.x2),
                        child: BrandImage(item.imageUrl, fit: BoxFit.contain),
                      ),
                    ),
                    if (hasDiscount)
                      Positioned(
                        top: AppSpacing.x3,
                        right: AppSpacing.x3,
                        child: AppBadge(
                          'وفّر ${Money.percentOff(item.price, item.comparePrice!)}%',
                          color: palette.accent,
                          textColor: palette.onAccent,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.x4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          item.audienceLabel,
                          style: AppTypography.label.copyWith(
                            fontSize: 12,
                            color: palette.primary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${item.itemsCount} منتج',
                          style: AppTypography.micro.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x1),
                    Text(
                      item.nameAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title.copyWith(
                        fontSize: 18,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x1),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    Divider(height: 1, color: palette.border),
                    const SizedBox(height: AppSpacing.x3),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: <Widget>[
                              Text(
                                Money.sar(item.price),
                                style: AppTypography.titleLarge.copyWith(
                                  color: palette.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (hasDiscount) ...<Widget>[
                                const SizedBox(width: AppSpacing.x2),
                                Flexible(
                                  child: Text(
                                    Money.sar(item.comparePrice!),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.caption.copyWith(
                                      color: palette.textDisabled,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Material(
                          color: palette.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: InkWell(
                            onTap: onTap,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.x4,
                                vertical: AppSpacing.x2,
                              ),
                              child: Text(
                                'عرض الباقة',
                                style: AppTypography.label.copyWith(
                                  fontSize: 12,
                                  color: palette.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _FacilityCta extends StatelessWidget {
  const _FacilityCta();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x4,
        AppSpacing.x6,
        AppSpacing.x4,
        0,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.x4),
        decoration: BoxDecoration(
          color: palette.surfaceSunken,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'خدمات المنشآت',
              style: AppTypography.micro.copyWith(color: palette.primary),
            ),
            const SizedBox(height: AppSpacing.x1),
            Text(
              'تشغيل وصيانة بعقد واحد',
              style: AppTypography.headline.copyWith(
                fontSize: 20,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
            Text(
              'عمالة نظافة مدرّبة، وصيانة سباكة وكهرباء وتكييف، وتنظيف خزانات وسجاد وواجهات. عقود شهرية وسنوية بفاتورة واحدة ومشرف مسؤول عن منشأتك.',
              style: AppTypography.body.copyWith(
                color: palette.textSecondary,
                height: 1.7,
              ),
            ),
            const SizedBox(height: AppSpacing.x4),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    label: 'اطلب الخدمة',
                    icon: Icons.apartment,
                    onPressed: () => context.push(AppRoutes.services),
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: AppButton(
                    label: 'اطلب عرض سعر',
                    variant: AppButtonVariant.outline,
                    onPressed: () => context.push(AppRoutes.quote),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final SiteReview review;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.x4),
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const StarRating(value: 5, size: 16),
              const Spacer(),
              Icon(Icons.format_quote, size: 22, color: palette.primary),
            ],
          ),
          const SizedBox(height: AppSpacing.x3),
          Text(
            '«${review.quote}»',
            style: AppTypography.bodyLarge.copyWith(
              color: palette.textPrimary,
              height: 1.7,
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          Divider(height: 1, color: palette.border),
          const SizedBox(height: AppSpacing.x3),
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.accent,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  review.name.isEmpty ? 'ر' : review.name.substring(0, 1),
                  style: AppTypography.title.copyWith(color: palette.onAccent),
                ),
              ),
              const SizedBox(width: AppSpacing.x2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      review.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      review.role,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class _WhatsAppCta extends StatelessWidget {
  const _WhatsAppCta({required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x4,
        AppSpacing.x6,
        AppSpacing.x4,
        AppSpacing.x6,
      ),
      child: AppPrimaryPanel(
        color: palette.primaryContainer,
        padding: const EdgeInsets.all(AppSpacing.x6),
        child: Column(
          children: <Widget>[
            Text(
              'محتاج مساعدة في اختيار المنتجات؟',
              textAlign: TextAlign.center,
              style: AppTypography.headline.copyWith(
                fontSize: 20,
                color: palette.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
            Text(
              'فريق راحتك يرد عليك على واتساب من 9 صباحاً إلى 9 مساءً، ويساعدك في حساب احتياج منشأتك على الكرتون.',
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(
                color: palette.onPrimaryContainer.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: AppSpacing.x4),
            SizedBox(
              width: double.infinity,
              child: Material(
                color: palette.surfaceRaised,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: InkWell(
                  onTap: () => Links.whatsapp(number),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x5,
                      vertical: AppSpacing.x3,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.chat_bubble_outline,
                          size: AppSize.iconMedium,
                          color: palette.primary,
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Text(
                          'تواصل واتساب',
                          style: AppTypography.label.copyWith(
                            color: palette.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
