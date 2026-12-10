import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/money/money.dart';
import '../../core/routing/app_routes.dart';
import '../shop/cart_store.dart';

final class PackagesScreen extends StatefulWidget {
  const PackagesScreen({super.key});

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

final class _PackagesScreenState extends State<PackagesScreen> {
  late Future<Bootstrap> _future = SiteRepository.bootstrap();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      body: Column(
        children: <Widget>[
          _PackagesHeader(
            onAccount: () => context.push(AppRoutes.account),
            onCart: () => context.push(AppRoutes.cart),
          ),
          Expanded(
            child: FutureBuilder<Bootstrap>(
              future: _future,
              builder: (BuildContext context, AsyncSnapshot<Bootstrap> snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LoadingView(label: 'نجهز الباقات');
                }
                if (snapshot.hasError) {
                  return StateMessage(
                    icon: Icons.cloud_off_outlined,
                    title: 'تعذر تحميل الباقات',
                    body: 'تحقق من الاتصال ثم أعد المحاولة.',
                    actionLabel: 'إعادة المحاولة',
                    onAction: () => setState(
                      () => _future = SiteRepository.bootstrap(refresh: true),
                    ),
                  );
                }
                final List<SitePackage> packages = snapshot.data!.packages;
                return ListView(
                  padding:
                      const EdgeInsets.only(bottom: AppSpacing.x6) +
                      bottomInset(context),
                  children: <Widget>[
                    for (final SitePackage item in packages)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.x4,
                          AppSpacing.x4,
                          AppSpacing.x4,
                          0,
                        ),
                        child: _PackageTile(
                          item: item,
                          onTap: () =>
                              context.push(AppRoutes.package(item.slug)),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.x4),
                      child: AppCard(
                        child: Column(
                          children: <Widget>[
                            Text(
                              'تحتاج باقة مخصصة؟',
                              textAlign: TextAlign.center,
                              style: AppTypography.titleLarge.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.x2),
                            Text(
                              'نبني لك باقة على مقاس منشأتك: عدد الموظفين، المساحات، ومعدل الاستهلاك الشهري. توصيل مجاني فوق 300 ر.س، وفاتورة ضريبية معتمدة.',
                              textAlign: TextAlign.center,
                              style: AppTypography.body.copyWith(
                                color: palette.textSecondary,
                                height: 1.7,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.x4),
                            AppButton(
                              label: 'اطلب عرض سعر',
                              expand: true,
                              onPressed: () => context.push(AppRoutes.quote),
                            ),
                            const SizedBox(height: AppSpacing.x2),
                            AppButton(
                              label: 'تواصل معنا',
                              variant: AppButtonVariant.outline,
                              expand: true,
                              onPressed: () => context.push(AppRoutes.contact),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

final class _PackagesHeader extends StatelessWidget {
  const _PackagesHeader({required this.onAccount, required this.onCart});

  final VoidCallback onAccount;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.x4,
        MediaQuery.paddingOf(context).top + AppSpacing.x4,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _HeaderAction(icon: Icons.person_outline, onTap: onAccount),
              const Spacer(),
              Text(
                'الباقات',
                style: AppTypography.titleLarge.copyWith(
                  color: palette.onPrimaryContainer,
                ),
              ),
              const Spacer(),
              ValueListenableBuilder<int>(
                valueListenable: CartStore.countNotifier,
                builder: (BuildContext context, int count, _) => _HeaderAction(
                  icon: Icons.shopping_bag_outlined,
                  badge: count,
                  onTap: onCart,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x3),
          AppBadge(
            'الباقات الجاهزة',
            color: palette.primary,
            textColor: palette.onPrimary,
          ),
          const SizedBox(height: AppSpacing.x2),
          Text(
            'باقات راحتك الجاهزة',
            style: AppTypography.headline.copyWith(
              color: palette.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          Text(
            'اخترنا لك المنتجات التي تحتاجها فعلاً في باقة واحدة بسعر أقل من شرائها مفردة. مناسبة للبيت والمدرسة والمسجد والفندق والسيارة.',
            style: AppTypography.body.copyWith(
              color: palette.onPrimaryContainer.withValues(alpha: 0.85),
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

final class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.icon, required this.onTap, this.badge});

  final IconData icon;
  final VoidCallback onTap;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Material(
      color: palette.primary,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: AppSize.touchTarget,
          height: AppSize.touchTarget,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Icon(icon, size: AppSize.iconMedium, color: palette.onPrimary),
              if (badge != null && badge! > 0)
                PositionedDirectional(
                  top: AppSpacing.x1,
                  start: AppSpacing.x1,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.gold,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '$badge',
                      style: AppTypography.micro.copyWith(
                        color: palette.onAccent,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _PackageTile extends StatelessWidget {
  const _PackageTile({required this.item, required this.onTap});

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
              Stack(
                children: <Widget>[
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.x2),
                      child: BrandImage(item.imageUrl, fit: BoxFit.contain),
                    ),
                  ),
                  if (hasDiscount)
                    PositionedDirectional(
                      top: AppSpacing.x3,
                      start: AppSpacing.x3,
                      child: AppBadge(
                        'وفّر ${Money.percentOff(item.price, item.comparePrice!)}%',
                        color: palette.gold,
                        textColor: palette.onAccent,
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.x4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            item.audienceLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.label.copyWith(
                              fontSize: 12,
                              color: palette.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Text(
                          arabicCountProducts(item.itemsCount),
                          style: AppTypography.caption.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      item.nameAr,
                      style: AppTypography.titleLarge.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    if (item.description.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.x1),
                      Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.x3),
                    Container(height: 1, color: palette.border),
                    const SizedBox(height: AppSpacing.x3),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.x2,
                            runSpacing: AppSpacing.x1,
                            children: <Widget>[
                              Text(
                                Money.sar(item.price),
                                style: AppTypography.titleLarge.copyWith(
                                  color: palette.primary,
                                ),
                              ),
                              if (hasDiscount)
                                Text(
                                  Money.sar(item.comparePrice!),
                                  style: AppTypography.caption.copyWith(
                                    color: palette.textDisabled,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.x4,
                            vertical: AppSpacing.x2,
                          ),
                          decoration: BoxDecoration(
                            color: palette.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'عرض الباقة',
                                style: AppTypography.label.copyWith(
                                  fontSize: 12,
                                  color: palette.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.x1),
                              Icon(
                                Icons.arrow_forward,
                                size: AppSize.iconSmall,
                                color: palette.onPrimaryContainer,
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
        ),
      ),
    );
  }
}
