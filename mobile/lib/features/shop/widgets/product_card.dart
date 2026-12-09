import 'package:flutter/material.dart';

import '../../../core/design_system/components/app_scaffold.dart';
import '../../../core/design_system/components/brand_image.dart';
import '../../../core/design_system/components/price.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/models/catalog.dart';
import '../cart_store.dart';

final class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, required this.onTap, super.key});

  final SiteProduct product;
  final VoidCallback onTap;

  void _addCheapest(BuildContext context) {
    final SiteVariant variant = product.variants.reduce(
      (SiteVariant a, SiteVariant b) => a.retailPrice <= b.retailPrice ? a : b,
    );
    CartStore.add(
      CartLine(
        variantId: variant.id,
        productSlug: product.slug,
        nameAr: product.nameAr,
        sizeLabel: sizeLabel(variant.size),
        scentLabel: variant.scent == null ? null : scentLabel(variant.scent),
        unitPrice: variant.retailPrice,
        qty: 1,
        imageUrl: product.imageUrl,
      ),
    );
    showAppMessage(context, 'تمت إضافة ${product.nameAr} للسلة');
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Material(
      color: palette.surfaceRaised,
      borderRadius: BorderRadius.circular(AppRadius.container),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.container),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.container),
            border: Border.all(color: palette.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AspectRatio(
                aspectRatio: 1,
                child: product.image == null
                    ? ProductArt(
                        palette: palette,
                        icon: categoryIcon(product.categorySlug),
                      )
                    : BrandImage(product.image),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.x3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      product.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.micro.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x1),
                    Text(
                      product.nameAr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: PriceView(
                            halalas: product.cheapestPrice,
                            size: PriceSize.small,
                          ),
                        ),
                        if (product.variants.isNotEmpty)
                          Material(
                            color: palette.primary,
                            borderRadius: BorderRadius.circular(
                              AppRadius.control,
                            ),
                            child: InkWell(
                              onTap: () => _addCheapest(context),
                              borderRadius: BorderRadius.circular(
                                AppRadius.control,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.x1),
                                child: Icon(
                                  Icons.add,
                                  size: 18,
                                  color: palette.onPrimary,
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

final class ProductRailCard extends StatelessWidget {
  const ProductRailCard({
    required this.product,
    required this.onTap,
    super.key,
  });

  final SiteProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 168,
      child: ProductCard(product: product, onTap: onTap),
    );
  }
}

final class ProductArt extends StatelessWidget {
  const ProductArt({required this.palette, required this.icon, super.key});

  final RahtkPalette palette;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[Color(0xFFF4F1E8), Color(0xFFE9EEF5)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              icon,
              style: const TextStyle(fontSize: 34, color: Color(0xFF171717)),
            ),
            const SizedBox(height: AppSpacing.x1),
            Text(
              'راحتك',
              style: AppTypography.micro.copyWith(
                color: const Color(0xFF71717A),
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
