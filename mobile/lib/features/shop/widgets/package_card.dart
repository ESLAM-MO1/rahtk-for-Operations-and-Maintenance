import 'package:flutter/material.dart';

import '../../../core/design_system/components/app_badge.dart';
import '../../../core/design_system/components/brand_image.dart';
import '../../../core/design_system/components/price.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/models/catalog.dart';

final class PackageCard extends StatelessWidget {
  const PackageCard({required this.item, required this.onTap, super.key});

  final SitePackage item;
  final VoidCallback onTap;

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
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: palette.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AspectRatio(
                aspectRatio: 16 / 10,
                child: ColoredBox(
                  color: palette.surfaceSunken,
                  child: BrandImage(item.imageUrl),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.x4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        AppBadge(
                          item.audienceLabel,
                          color: palette.accent,
                          textColor: palette.onAccent,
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
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      item.nameAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title.copyWith(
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
                    PriceView(
                      halalas: item.price,
                      compareHalalas: item.comparePrice,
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
