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
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.x2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: palette.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  child: SizedBox.expand(
                    child: product.image == null
                        ? ProductArt(
                            palette: palette,
                            icon: categoryIcon(product.categorySlug),
                          )
                        : BrandImage(product.image),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x1),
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
                      style: AppTypography.title.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x1),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: PriceView(
                        halalas: product.cheapestPrice,
                        size: PriceSize.small,
                      ),
                    ),
                    if (product.variants.isNotEmpty)
                      Material(
                        color: palette.primaryContainer,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () => _addCheapest(context),
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: Icon(
                              Icons.add,
                              size: 18,
                              color: palette.onPrimaryContainer,
                            ),
                          ),
                        ),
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
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            palette.surfaceSunken,
            palette.accent.withValues(alpha: 0.55),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(icon, style: TextStyle(fontSize: 34, color: palette.primary)),
            const SizedBox(height: AppSpacing.x1),
            Text(
              'راحتك',
              style: AppTypography.micro.copyWith(
                color: palette.textSecondary,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
