import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/routing/app_router.dart';
import 'app_shell.dart';
import 'data.dart';
import 'ui.dart';

final class PackagesScreen extends StatelessWidget {
  const PackagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 3,
      title: Strings.packages,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          const SizedBox(height: AppSpacing.x4),
          rahtkCard(
            content: const Text(
              'باقات جاهزة بسعر أوفر، تجمع احتياجات المكان الواحد في كرتون واحد، مع توصيل سريع وضمان استرجاع سبعة أيام.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.7,
              ),
            ),
          ),
          for (final SitePackage package in SiteData.packages)
            rahtkCard(
              padding: EdgeInsets.zero,
              image: rahtkImage(package.image, height: 160),
              content: Padding(
                padding: const EdgeInsets.all(AppSpacing.x4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      package.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x1),
                    Text(
                      package.audience,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      package.description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.7,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    GFBadge(
                      text: package.contents,
                      color: AppColors.primaryContainer,
                      textColor: AppColors.onPrimaryContainer,
                      size: GFSize.SMALL,
                    ),
                    const SizedBox(height: AppSpacing.x3),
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
                        rahtkButton(
                          'اطلب الباقة',
                          icon: Icons.shopping_bag_outlined,
                          size: GFSize.SMALL,
                          onPressed: () => context.push(AppRoutes.quote),
                        ),
                      ],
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
