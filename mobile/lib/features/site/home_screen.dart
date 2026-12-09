import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/components/section_header.dart';
import '../../core/design_system/components/stars.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/routing/app_routes.dart';
import '../../core/utils/links.dart';
import '../shop/widgets/category_tile.dart';
import '../shop/widgets/package_card.dart';
import '../shop/widgets/product_card.dart';
import 'app_actions.dart';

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
      appBar: AppBar(
        titleSpacing: AppSpacing.x4,
        title: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.control),
              child: Image.asset(
                'assets/brand/logo.png',
                width: 34,
                height: 34,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: AppSpacing.x2),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'راحتك',
                  style: AppTypography.title.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  'للتشغيل والصيانة',
                  style: AppTypography.micro.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: const <Widget>[AppActions()],
      ),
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

              return RefreshIndicator(
                color: palette.primary,
                onRefresh: _refresh,
                child: ListView(
                  padding: bottomInset(context),
                  children: <Widget>[
                    _Hero(
                      title: bootstrap.heroTitle.isEmpty
                          ? 'نظافة تريحك.. وصيانة تريح بالك'
                          : bootstrap.heroTitle,
                    ),
                    _Stats(stats: bootstrap.stats),
                    SectionHeader(
                      title: 'الأكثر مبيعاً',
                      eyebrow: 'اختيارات العملاء',
                      subtitle: 'اختيارات العملاء لهذا الشهر',
                      actionLabel: 'عرض الكل',
                      onAction: () => context.go(AppRoutes.shop),
                    ),
                    SizedBox(
                      height: 255,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.x4,
                        ),
                        itemCount: bestSellers.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.x3),
                        itemBuilder: (BuildContext context, int index) {
                          final SiteProduct product = bestSellers[index];
                          return ProductRailCard(
                            product: product,
                            onTap: () =>
                                context.push(AppRoutes.product(product.slug)),
                          );
                        },
                      ),
                    ),
                    SectionHeader(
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
                              childAspectRatio: 0.92,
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
                    SectionHeader(
                      title:
                          bootstrap.sections['why-us']?['title']?.toString() ??
                          'لماذا راحتك؟',
                      eyebrow: 'الثقة',
                      centered: true,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x4,
                      ),
                      child: Column(
                        children: <Widget>[
                          for (final Map<String, dynamic> item in whyUs)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.x3,
                              ),
                              child: AppCard(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Icon(
                                      Icons.check_circle_outline,
                                      color: palette.primary,
                                      size: 22,
                                    ),
                                    const SizedBox(width: AppSpacing.x3),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            item['title']?.toString() ?? '',
                                            style: AppTypography.label.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item['text']?.toString() ?? '',
                                            style: AppTypography.caption
                                                .copyWith(
                                                  color: palette.textSecondary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SectionHeader(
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
                                bottom: AppSpacing.x4,
                              ),
                              child: PackageCard(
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
                      const SectionHeader(
                        title: 'آراء عملائنا',
                        eyebrow: 'تجارب حقيقية',
                        subtitle: 'تجارب حقيقية من منشآت وبيوت',
                        centered: true,
                      ),
                      SizedBox(
                        height: 210,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.x4,
                          ),
                          itemCount: bootstrap.reviews.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: AppSpacing.x3),
                          itemBuilder: (BuildContext context, int index) =>
                              _ReviewCard(review: bootstrap.reviews[index]),
                        ),
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.x4,
                        AppSpacing.x6,
                        AppSpacing.x4,
                        AppSpacing.x6,
                      ),
                      child: AppPrimaryPanel(
                        child: Column(
                          children: <Widget>[
                            Text(
                              'محتاج مساعدة في اختيار المنتجات؟',
                              textAlign: TextAlign.center,
                              style: AppTypography.headline.copyWith(
                                fontSize: 22,
                                color: palette.onPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.x3),
                            Text(
                              'فريق راحتك يرد عليك على واتساب من 9 صباحاً إلى 9 مساءً، ويساعدك في حساب احتياج منشأتك على الكرتون.',
                              textAlign: TextAlign.center,
                              style: AppTypography.body.copyWith(
                                color: palette.onPrimary.withValues(alpha: 0.8),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.x5),
                            AppButton(
                              label: 'تواصل واتساب',
                              icon: Icons.chat_bubble_outline,
                              variant: AppButtonVariant.gold,
                              onPressed: () =>
                                  Links.whatsapp(bootstrap.whatsappNumber),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
      ),
    );
  }
}

final class _Hero extends StatelessWidget {
  const _Hero({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    const List<(IconData, String, String)> highlights =
        <(IconData, String, String)>[
          (
            Icons.factory_outlined,
            'من مصنعنا بالرياض',
            'جودة ثابتة على كل كرتون',
          ),
          (Icons.local_shipping_outlined, 'توصيل سريع', 'داخل الرياض وخارجها'),
          (Icons.verified_outlined, 'سعر جملة', 'للمدارس والمنشآت'),
          (Icons.support_agent_outlined, 'فريق جاهز', 'تشغيل وصيانة بعقد واحد'),
        ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[palette.primary, palette.primaryDeep],
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            left: -60,
            top: -70,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x5,
              AppSpacing.x6,
              AppSpacing.x5,
              AppSpacing.x6,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x3,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.verified, size: 13, color: palette.gold),
                      const SizedBox(width: AppSpacing.x1),
                      Text(
                        'مصنع سعودي معتمد',
                        style: AppTypography.micro.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
                Text(
                  title,
                  style: AppTypography.display.copyWith(
                    color: Colors.white,
                    fontSize: 30,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),
                Text(
                  'من منظفات مصنعة بجودة ثابتة إلى فريق تشغيل وصيانة يوصلك في وقتك. سعر المفرد للبيت وسعر الكرتون للمدارس والمنشآت، بفاتورة واحدة ومشرف مسؤول.',
                  style: AppTypography.body.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                    height: 1.8,
                  ),
                ),
                const SizedBox(height: AppSpacing.x5),
                Wrap(
                  spacing: AppSpacing.x2,
                  runSpacing: AppSpacing.x2,
                  children: <Widget>[
                    AppButton(
                      label: 'تسوق الآن',
                      variant: AppButtonVariant.gold,
                      icon: Icons.arrow_back,
                      onPressed: () => context.go(AppRoutes.shop),
                    ),
                    AppButton(
                      label: 'اطلب عرض سعر',
                      variant: AppButtonVariant.outline,
                      onPressed: () => context.push(AppRoutes.quote),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.x6),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                const SizedBox(height: AppSpacing.x4),
                Wrap(
                  spacing: AppSpacing.x4,
                  runSpacing: AppSpacing.x3,
                  children: <Widget>[
                    for (final (IconData icon, String label, String caption)
                        in highlights)
                      SizedBox(
                        width: 150,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(icon, size: 18, color: palette.gold),
                            const SizedBox(width: AppSpacing.x2),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    label,
                                    style: AppTypography.micro.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    caption,
                                    style: AppTypography.micro.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.6,
                                      ),
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _Stats extends StatelessWidget {
  const _Stats({required this.stats});

  final List<SiteStat> stats;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      color: palette.surfaceSunken,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.x5,
        horizontal: AppSpacing.x4,
      ),
      child: Wrap(
        children: <Widget>[
          for (final SiteStat stat in stats)
            SizedBox(
              width:
                  MediaQuery.sizeOf(context).width / 2 -
                  AppSpacing.x4 -
                  AppSpacing.x2,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.x2),
                child: Column(
                  children: <Widget>[
                    Text(
                      stat.value,
                      style: AppTypography.headline.copyWith(
                        color: palette.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stat.label,
                      textAlign: TextAlign.center,
                      style: AppTypography.micro.copyWith(
                        color: palette.textSecondary,
                      ),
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

final class _FactoryStory extends StatelessWidget {
  const _FactoryStory();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    const List<(String, String)> trust = <(String, String)>[
      ('تصنيع مرخّص', 'منتجات مسجّلة في هيئة الغذاء والدواء'),
      ('مواد آمنة', 'تركيبات مطابقة للمواصفات السعودية'),
      ('رقابة على كل دفعة', 'فحص قبل التغليف وتتبّع لكل رقم تشغيلة'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const AspectRatio(
              aspectRatio: 16 / 10,
              child: BrandImage('factory-illustration.webp'),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.x5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'من المصنع إلى منشأتك',
                    style: AppTypography.micro.copyWith(
                      color: palette.primary,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'جودة ثابتة، من الإنتاج إلى التغليف',
                    style: AppTypography.headline.copyWith(
                      fontSize: 21,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'ننتج الصابون والمطهرات ومنظفات المنزل والصناعة في مصنعنا بالرياض، ونوفرها بسعر المفرد للبيت وبسعر الكرتون للمدارس والمساجد والفنادق. سعر واحد واضح، وتغليف آمن، وسحب واستبدال على أي دفعة غير مطابقة.',
                    style: AppTypography.body.copyWith(
                      color: palette.textSecondary,
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  for (final (String title, String text) in trust)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            Icons.verified_outlined,
                            size: 18,
                            color: palette.primary,
                          ),
                          const SizedBox(width: AppSpacing.x2),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  title,
                                  style: AppTypography.caption.copyWith(
                                    color: palette.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  text,
                                  style: AppTypography.micro.copyWith(
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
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
        AppSpacing.x2,
      ),
      child: AppBand(
        padding: const EdgeInsets.all(AppSpacing.x5),
        child: Column(
          children: <Widget>[
            Text(
              'خدمات المنشآت',
              style: AppTypography.micro.copyWith(
                color: palette.primary,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
            Text(
              'تشغيل وصيانة بعقد واحد',
              textAlign: TextAlign.center,
              style: AppTypography.headline.copyWith(
                fontSize: 22,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.x3),
            Text(
              'عمالة نظافة مدرّبة، وصيانة سباكة وكهرباء وتكييف، وتنظيف خزانات وسجاد وواجهات. عقود شهرية وسنوية بفاتورة واحدة ومشرف مسؤول عن منشأتك.',
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(
                color: palette.textSecondary,
                height: 1.8,
              ),
            ),
            const SizedBox(height: AppSpacing.x5),
            AppButton(
              label: 'اطلب الخدمة',
              icon: Icons.apartment,
              onPressed: () => context.push(AppRoutes.services),
            ),
            const SizedBox(height: AppSpacing.x2),
            AppButton(
              label: 'اطلب عرض سعر',
              variant: AppButtonVariant.outline,
              onPressed: () => context.push(AppRoutes.quote),
            ),
            const SizedBox(height: AppSpacing.x4),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.x4,
              runSpacing: AppSpacing.x2,
              children: <Widget>[
                for (final (IconData icon, String label)
                    in <(IconData, String)>[
                      (Icons.local_shipping_outlined, 'توصيل داخل الرياض'),
                      (Icons.verified_outlined, 'سعر المصنع'),
                      (Icons.build_outlined, 'فريق صيانة متكامل'),
                    ])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(icon, size: 14, color: palette.primary),
                      const SizedBox(width: 4),
                      Text(
                        label,
                        style: AppTypography.micro.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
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
    return SizedBox(
      width: 260,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: palette.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  child: Icon(
                    Icons.format_quote,
                    size: 18,
                    color: palette.primary,
                  ),
                ),
                const Spacer(),
                const StarRating(value: 5, size: 12),
              ],
            ),
            const SizedBox(height: AppSpacing.x3),
            Expanded(
              child: Text(
                '«${review.quote}»',
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: palette.textPrimary,
                  height: 1.9,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
            Container(height: 1, color: palette.border),
            const SizedBox(height: AppSpacing.x2),
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 14,
                  backgroundColor: palette.primaryContainer,
                  child: Text(
                    review.name.isEmpty ? 'ر' : review.name.substring(0, 1),
                    style: AppTypography.micro.copyWith(
                      color: palette.onPrimaryContainer,
                    ),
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
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        review.role,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.micro.copyWith(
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
      ),
    );
  }
}
