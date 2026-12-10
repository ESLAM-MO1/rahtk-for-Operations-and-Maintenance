import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/components/price.dart';
import '../../core/design_system/components/qty_stepper.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/routing/app_routes.dart';
import '../../core/utils/links.dart';
import 'cart_store.dart';
import 'widgets/product_card.dart';

final class ProductScreen extends StatefulWidget {
  const ProductScreen({required this.slug, super.key});

  final String slug;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

final class _ProductScreenState extends State<ProductScreen> {
  late Future<(SiteProduct?, List<SiteProduct>, Bootstrap)> _future = _load();

  Future<(SiteProduct?, List<SiteProduct>, Bootstrap)> _load() async {
    final (List<SiteProduct> products, Bootstrap bootstrap) = await (
      SiteRepository.products(),
      SiteRepository.bootstrap(),
    ).wait;
    SiteProduct? product;
    for (final SiteProduct item in products) {
      if (item.slug == widget.slug) {
        product = item;
      }
    }
    return (product, products, bootstrap);
  }

  void _share() {
    Links.open('${AppConfig.siteBaseUrl}/shop/p/${widget.slug}');
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            _ProductHeader(onBack: () => context.pop(), onShare: _share),
            Expanded(
              child: FutureBuilder<(SiteProduct?, List<SiteProduct>, Bootstrap)>(
                future: _future,
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<
                        (SiteProduct?, List<SiteProduct>, Bootstrap)
                      >
                      snapshot,
                    ) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const LoadingView();
                      }
                      if (snapshot.hasError) {
                        return StateMessage(
                          icon: Icons.cloud_off_outlined,
                          title: 'تعذر تحميل المنتج',
                          body: 'تحقق من الاتصال ثم أعد المحاولة.',
                          actionLabel: 'إعادة المحاولة',
                          onAction: () => setState(() => _future = _load()),
                        );
                      }
                      final (
                        SiteProduct? product,
                        List<SiteProduct> products,
                        Bootstrap bootstrap,
                      ) = snapshot.data!;
                      if (product == null) {
                        return const StateMessage(
                          icon: Icons.inventory_2_outlined,
                          title: 'المنتج غير موجود',
                          body:
                              'ربما تم نقله أو إيقافه. تصفح المتجر لبقية المنتجات.',
                        );
                      }
                      final List<SiteProduct> related = products
                          .where(
                            (SiteProduct item) =>
                                item.categorySlug == product.categorySlug &&
                                item.slug != product.slug,
                          )
                          .take(4)
                          .toList(growable: false);

                      return ListView(
                        padding:
                            const EdgeInsets.only(bottom: AppSpacing.x6) +
                            bottomInset(context),
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.x4,
                              AppSpacing.x4,
                              AppSpacing.x4,
                              0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                _ProductShowcase(product: product),
                                const SizedBox(height: AppSpacing.x4),
                                _ProductTitle(product: product),
                                if (product.description.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: AppSpacing.x3),
                                  _DescriptionBlock(product: product),
                                ],
                                const SizedBox(height: AppSpacing.x4),
                                if (product.variants.isEmpty)
                                  Text(
                                    'لا توجد خيارات متاحة لهذا المنتج حالياً.',
                                    style: AppTypography.body.copyWith(
                                      color: palette.textSecondary,
                                    ),
                                  )
                                else
                                  _BuyBox(
                                    product: product,
                                    whatsappNumber: bootstrap.whatsappNumber,
                                  ),
                                const SizedBox(height: AppSpacing.x5),
                                const _Guarantees(),
                                if (product.variants.any(
                                  (SiteVariant item) =>
                                      item.wholesalePrice != null,
                                )) ...<Widget>[
                                  const SizedBox(height: AppSpacing.x5),
                                  _WholesaleSection(variants: product.variants),
                                ],
                                if (related.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: AppSpacing.x5),
                                  _RelatedProducts(products: related),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _ProductHeader extends StatelessWidget {
  const _ProductHeader({required this.onBack, required this.onShare});

  final VoidCallback onBack;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x4,
        vertical: AppSpacing.x3,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: Row(
        children: <Widget>[
          _CircleButton(icon: Icons.arrow_forward, onTap: onBack),
          Expanded(
            child: Text(
              'تفاصيل المنتج',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleLarge.copyWith(
                color: palette.textPrimary,
              ),
            ),
          ),
          _CircleButton(icon: Icons.share_outlined, onTap: onShare),
        ],
      ),
    );
  }
}

final class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Material(
      color: palette.surfaceRaised,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: palette.border),
          ),
          child: Icon(
            icon,
            size: AppSize.iconMedium,
            color: palette.textPrimary,
          ),
        ),
      ),
    );
  }
}

final class _ProductShowcase extends StatelessWidget {
  const _ProductShowcase({required this.product});

  final SiteProduct product;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Stack(
      children: <Widget>[
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: palette.surfaceRaised,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.sheet),
              border: Border.all(color: palette.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: product.image == null
                ? ProductArt(
                    palette: palette,
                    icon: categoryIcon(product.categorySlug),
                  )
                : BrandImage(product.image),
          ),
        ),
        Positioned(
          top: AppSpacing.x3,
          left: AppSpacing.x3,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.surfaceRaised,
              shape: BoxShape.circle,
              border: Border.all(color: palette.border),
            ),
            child: Icon(
              Icons.favorite_border,
              size: AppSize.iconMedium,
              color: palette.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

final class _ProductTitle extends StatelessWidget {
  const _ProductTitle({required this.product});

  final SiteProduct product;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          product.category,
          style: AppTypography.label.copyWith(color: palette.primary),
        ),
        const SizedBox(height: AppSpacing.x1),
        Text(
          product.nameAr,
          style: AppTypography.headline.copyWith(
            color: palette.textPrimary,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

final class _DescriptionBlock extends StatelessWidget {
  const _DescriptionBlock({required this.product});

  final SiteProduct product;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSpacing.x4,
            0,
            AppSpacing.x4,
            AppSpacing.x4,
          ),
          iconColor: palette.primary,
          collapsedIconColor: palette.textSecondary,
          title: Text(
            'تفاصيل المنتج',
            style: AppTypography.title.copyWith(color: palette.textPrimary),
          ),
          children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                product.description,
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                  height: 1.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _Guarantees extends StatelessWidget {
  const _Guarantees();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.x3),
      decoration: BoxDecoration(
        color: palette.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: palette.border),
      ),
      child: const Column(
        children: <Widget>[
          _Bullet(
            icon: Icons.local_shipping_outlined,
            text: 'توصيل 1-2 يوم داخل الرياض، وشحن لكل مناطق المملكة',
          ),
          _Bullet(
            icon: Icons.verified_user_outlined,
            text: 'ضمان استرجاع 7 أيام',
          ),
          _Bullet(
            icon: Icons.factory_outlined,
            text: 'تصنيع سعودي مرخص من مصنع راحتك',
          ),
        ],
      ),
    );
  }
}

final class _Bullet extends StatelessWidget {
  const _Bullet({required this.text, this.icon = Icons.check_circle_outline});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x1),
      child: Row(
        children: <Widget>[
          Icon(icon, size: AppSize.iconMedium, color: palette.primary),
          const SizedBox(width: AppSpacing.x2),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body.copyWith(color: palette.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

final class _BuyBox extends StatefulWidget {
  const _BuyBox({required this.product, required this.whatsappNumber});

  final SiteProduct product;
  final String whatsappNumber;

  @override
  State<_BuyBox> createState() => _BuyBoxState();
}

final class _BuyBoxState extends State<_BuyBox> {
  late String _size = widget.product.variants.first.size;
  late String _scent = widget.product.variants.first.scent ?? '';
  int _qty = 1;

  List<String> get _sizes => widget.product.variants
      .map((SiteVariant item) => item.size)
      .toSet()
      .toList();

  List<String> get _scents => widget.product.variants
      .where((SiteVariant item) => item.size == _size)
      .map((SiteVariant item) => item.scent ?? '')
      .toSet()
      .toList();

  SiteVariant get _variant {
    for (final SiteVariant item in widget.product.variants) {
      if (item.size == _size && (item.scent ?? '') == _scent) {
        return item;
      }
    }
    for (final SiteVariant item in widget.product.variants) {
      if (item.size == _size) {
        return item;
      }
    }
    return widget.product.variants.first;
  }

  void _selectSize(String size) {
    setState(() {
      _size = size;
      final List<String> scents = _scents;
      if (!scents.contains(_scent)) {
        _scent = scents.isEmpty ? '' : scents.first;
      }
      _qty = _qty.clamp(1, 20);
    });
  }

  void _add() {
    final SiteVariant variant = _variant;
    CartStore.add(
      CartLine(
        variantId: variant.id,
        productSlug: widget.product.slug,
        nameAr: widget.product.nameAr,
        sizeLabel: sizeLabel(variant.size),
        scentLabel: variant.scent == null ? null : scentLabel(variant.scent),
        unitPrice: variant.retailPrice,
        qty: _qty,
        imageUrl: widget.product.imageUrl,
      ),
    );
    showAppMessage(context, 'تمت إضافة ${widget.product.nameAr} للسلة');
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final SiteVariant variant = _variant;
    final int maxQty = variant.stock.clamp(1, 20);
    final bool inStock = variant.stock > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  PriceView(
                    halalas: variant.retailPrice,
                    size: PriceSize.large,
                  ),
                  Text(
                    'شامل الضريبة',
                    style: AppTypography.micro.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            AppBadge(
              inStock ? 'متوفر (${variant.stock} قطعة)' : 'غير متوفر حالياً',
              color: inStock ? palette.accent : palette.errorContainer,
              textColor: inStock ? palette.onAccent : palette.error,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x3),
        Container(height: 1, color: palette.border),
        const SizedBox(height: AppSpacing.x3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (_sizes.length > 1) ...<Widget>[
                    Text(
                      'الحجم',
                      style: AppTypography.label.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Wrap(
                      spacing: AppSpacing.x2,
                      runSpacing: AppSpacing.x2,
                      children: <Widget>[
                        for (final String size in _sizes)
                          AppChip(
                            label: sizeLabel(size),
                            selected: size == _size,
                            onTap: () => _selectSize(size),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x3),
                  ],
                  if (_scents.length > 1) ...<Widget>[
                    Text(
                      'الرائحة',
                      style: AppTypography.label.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Wrap(
                      spacing: AppSpacing.x2,
                      runSpacing: AppSpacing.x2,
                      children: <Widget>[
                        for (final String scent in _scents)
                          AppChip(
                            label: scentLabel(scent.isEmpty ? null : scent),
                            selected: scent == _scent,
                            onTap: () => setState(() => _scent = scent),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.x3),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  'الكمية',
                  style: AppTypography.micro.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x1),
                QtyStepper(
                  value: _qty,
                  max: maxQty,
                  onChanged: (int value) => setState(() => _qty = value),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                label: 'أضف للسلة',
                icon: Icons.shopping_bag_outlined,
                onPressed: inStock ? _add : null,
              ),
            ),
            const SizedBox(width: AppSpacing.x2),
            Expanded(
              child: AppButton(
                label: 'اطلب واتساب',
                icon: Icons.chat_bubble_outline,
                variant: AppButtonVariant.outline,
                onPressed: () => Links.whatsapp(
                  widget.whatsappNumber,
                  text:
                      'مرحباً، أرغب بطلب ${widget.product.nameAr} (${sizeLabel(variant.size)}) بكمية $_qty.',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

final class _WholesaleSection extends StatelessWidget {
  const _WholesaleSection({required this.variants});

  final List<SiteVariant> variants;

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
          Text(
            'أسعار الجملة',
            style: AppTypography.titleLarge.copyWith(
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          Text(
            'الحد الأدنى 10 كراتين، وتُعتمد أسعار الشركات بعد التسجيل',
            style: AppTypography.caption.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: AppSpacing.x3),
          _WholesaleTable(variants: variants),
        ],
      ),
    );
  }
}

final class _WholesaleTable extends StatelessWidget {
  const _WholesaleTable({required this.variants});

  final List<SiteVariant> variants;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final List<SiteVariant> rows = variants
        .where((SiteVariant item) => item.wholesalePrice != null)
        .toList(growable: false);
    return Table(
      columnWidths: const <int, TableColumnWidth>{
        0: FlexColumnWidth(0.9),
        1: FlexColumnWidth(1.1),
        2: FlexColumnWidth(1.1),
        3: FlexColumnWidth(1.2),
      },
      border: TableBorder(horizontalInside: BorderSide(color: palette.border)),
      children: <TableRow>[
        TableRow(
          children: <Widget>[
            _cell('الحجم', palette, bold: true),
            _cell('الرائحة', palette, bold: true),
            _cell('المفرد', palette, bold: true),
            _cell('الجملة', palette, bold: true, color: palette.primary),
          ],
        ),
        for (final SiteVariant row in rows)
          TableRow(
            children: <Widget>[
              _cell(sizeLabel(row.size), palette),
              _cell(scentLabel(row.scent), palette),
              _cell((row.retailPrice / 100).toStringAsFixed(2), palette),
              _cell(
                row.wholesalePrice == null
                    ? '—'
                    : (row.wholesalePrice! / 100).toStringAsFixed(2),
                palette,
                bold: true,
                color: palette.primary,
              ),
            ],
          ),
      ],
    );
  }

  Widget _cell(
    String text,
    RahtkPalette palette, {
    bool bold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.x2 + 2,
        horizontal: AppSpacing.x1,
      ),
      child: Text(
        text,
        style: AppTypography.body.copyWith(
          color: color ?? palette.textPrimary,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    );
  }
}

final class _RelatedProducts extends StatelessWidget {
  const _RelatedProducts({required this.products});

  final List<SiteProduct> products;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'منتجات مشابهة',
          style: AppTypography.titleLarge.copyWith(color: palette.textPrimary),
        ),
        const SizedBox(height: AppSpacing.x3),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.x3,
            crossAxisSpacing: AppSpacing.x3,
            childAspectRatio: 0.64,
          ),
          itemBuilder: (BuildContext context, int index) {
            final SiteProduct item = products[index];
            return ProductCard(
              product: item,
              onTap: () =>
                  context.pushReplacement(AppRoutes.product(item.slug)),
            );
          },
        ),
      ],
    );
  }
}
