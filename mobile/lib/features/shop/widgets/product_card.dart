import 'package:flutter/material.dart';

import '../../../core/design_system/components/brand_image.dart';
import '../../../core/design_system/components/price.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/models/catalog.dart';

final class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, required this.onTap, super.key});

  final SiteProduct product;
  final VoidCallback onTap;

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
                    PriceView(
                      halalas: product.cheapestPrice,
                      size: PriceSize.small,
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
