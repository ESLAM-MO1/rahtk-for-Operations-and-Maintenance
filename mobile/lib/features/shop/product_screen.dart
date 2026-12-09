import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/components/price.dart';
import '../../core/design_system/components/qty_stepper.dart';
import '../../core/design_system/components/section_header.dart';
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

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_forward),
        ),
        title: const Text('تفاصيل المنتج'),
        actions: <Widget>[
          IconButton(
            onPressed: () =>
                Links.open('${AppConfig.siteBaseUrl}/shop/p/${widget.slug}'),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: FutureBuilder<(SiteProduct?, List<SiteProduct>, Bootstrap)>(
        future: _future,
        builder:
            (
              BuildContext context,
              AsyncSnapshot<(SiteProduct?, List<SiteProduct>, Bootstrap)>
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
                  body: 'ربما تم نقله أو إيقافه. تصفح المتجر لبقية المنتجات.',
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
                      AppSpacing.x2,
                      AppSpacing.x4,
                      0,
                    ),
                    child: Column(
                      children: <Widget>[
                        AspectRatio(
                          aspectRatio: 1.15,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppRadius.sheet,
                            ),
                            child: ColoredBox(
                              color: palette.surfaceSunken,
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.x4),
                                child: product.image == null
                                    ? ProductArt(
                                        palette: palette,
                                        icon: categoryIcon(
                                          product.categorySlug,
                                        ),
                                      )
                                    : BrandImage(product.image),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Container(
                              width: 16,
                              height: 4,
                              decoration: BoxDecoration(
                                color: palette.primary,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color: palette.border,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color: palette.border,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x4,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    product.nameAr,
                                    style: AppTypography.headline.copyWith(
                                      color: palette.textPrimary,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.x1),
                                  Text(
                                    product.category,
                                    style: AppTypography.body.copyWith(
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.favorite_border,
                              color: palette.textSecondary,
                            ),
                          ],
                        ),
                        if (product.description.isNotEmpty) ...<Widget>[
                          const SizedBox(height: AppSpacing.x3),
                          Container(height: 1, color: palette.border),
                          Theme(
                            data: Theme.of(
                              context,
                            ).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              childrenPadding: EdgeInsets.zero,
                              iconColor: palette.primary,
                              collapsedIconColor: palette.textSecondary,
                              title: Text(
                                'تفاصيل المنتج',
                                style: AppTypography.title.copyWith(
                                  color: palette.textPrimary,
                                ),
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
                        ],
                        const SizedBox(height: AppSpacing.x5),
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
                        const SizedBox(height: AppSpacing.x4),
                        Container(height: 1, color: palette.border),
                        const SizedBox(height: AppSpacing.x3),
                        const _Bullet(
                          text:
                              'توصيل 1-2 يوم داخل الرياض، وشحن لكل مناطق المملكة',
                        ),
                        const _Bullet(text: 'ضمان استرجاع 7 أيام'),
                        const _Bullet(text: 'تصنيع سعودي مرخص من مصنع راحتك'),
                      ],
                    ),
                  ),
                  if (product.variants.any(
                    (SiteVariant item) => item.wholesalePrice != null,
                  )) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x4,
                      ),
                      child: AppCard(
                        margin: const EdgeInsets.only(top: AppSpacing.x6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'أسعار الجملة',
                              style: AppTypography.title.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'الحد الأدنى 10 كراتين، وتُعتمد أسعار الشركات بعد التسجيل',
                              style: AppTypography.caption.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.x3),
                            _WholesaleTable(variants: product.variants),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (related.isNotEmpty) ...<Widget>[
                    const SectionHeader(title: 'منتجات مشابهة'),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x4,
                      ),
                      child: SizedBox(
                        height: 250,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: related.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: AppSpacing.x3),
                          itemBuilder: (BuildContext context, int index) {
                            final SiteProduct item = related[index];
                            return ProductRailCard(
                              product: item,
                              onTap: () => context.pushReplacement(
                                AppRoutes.product(item.slug),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
      ),
    );
  }
}

final class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: palette.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.x2),
          Expanded(
            child: Text(
              text,
              style: AppTypography.caption.copyWith(
                color: palette.textSecondary,
              ),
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
          children: <Widget>[
            QtyStepper(
              value: _qty,
              max: maxQty,
              onChanged: (int value) => setState(() => _qty = value),
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                PriceView(halalas: variant.retailPrice, size: PriceSize.large),
                Text(
                  'شامل الضريبة',
                  style: AppTypography.micro.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (_sizes.length > 1) ...<Widget>[
          const SizedBox(height: AppSpacing.x4),
          Text(
            'الحجم',
            style: AppTypography.label.copyWith(color: palette.textPrimary),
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
        ],
        if (_scents.length > 1) ...<Widget>[
          const SizedBox(height: AppSpacing.x4),
          Text(
            'الرائحة',
            style: AppTypography.label.copyWith(color: palette.textPrimary),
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
        const SizedBox(height: AppSpacing.x2),
        Text(
          inStock ? 'متوفر (${variant.stock} قطعة)' : 'غير متوفر حالياً',
          style: AppTypography.micro.copyWith(
            color: inStock ? palette.textSecondary : palette.error,
          ),
        ),
        const SizedBox(height: AppSpacing.x5),
        AppButton(
          label: 'أضف للسلة',
          icon: Icons.shopping_bag_outlined,
          expand: true,
          size: AppButtonSize.large,
          onPressed: inStock ? _add : null,
        ),
        const SizedBox(height: AppSpacing.x2),
        AppButton(
          label: 'اطلب واتساب',
          icon: Icons.chat_bubble_outline,
          variant: AppButtonVariant.outline,
          expand: true,
          onPressed: () => Links.whatsapp(
            widget.whatsappNumber,
            text:
                'مرحباً، أرغب بطلب ${widget.product.nameAr} (${sizeLabel(variant.size)}) بكمية $_qty.',
          ),
        ),
      ],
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
        style: AppTypography.caption.copyWith(
          color: color ?? palette.textPrimary,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    );
  }
}
