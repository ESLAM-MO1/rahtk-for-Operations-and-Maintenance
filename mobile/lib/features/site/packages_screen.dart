import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/routing/app_router.dart';
import 'app_shell.dart';
import 'data.dart';

final class PackagesScreen extends StatelessWidget {
  const PackagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 0,
      title: Strings.packages,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(AppSpacing.x4),
            padding: const EdgeInsets.all(AppSpacing.x5),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'باقات راحتك الجاهزة',
                  style: AppTypography.headline.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'اخترنا لك المنتجات التي تحتاجها فعلاً في باقة واحدة بسعر أقل من شرائها مفردة. مناسبة للبيت والمدرسة والمسجد والفندق والسيارة.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          for (final SitePackage item in SiteData.packages)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x4,
                0,
                AppSpacing.x4,
                AppSpacing.x3,
              ),
              child: FCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      child: Image.network(
                        item.image,
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 150,
                          color: AppColors.cream,
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    Text(item.name, style: AppTypography.title),
                    Text(item.audience, style: AppTypography.caption),
                    const SizedBox(height: AppSpacing.x2),
                    Text(item.description, style: AppTypography.body),
                    const SizedBox(height: AppSpacing.x3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          item.price,
                          style: AppTypography.titleLarge.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        FButton(
                          onPress: () => context.push(AppRoutes.quote),
                          child: const Text(Strings.requestQuote),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FButton(
              variant: FButtonVariant.outline,
              onPress: () => context.push(AppRoutes.contact),
              child: const Text(Strings.contact),
            ),
          ),
        ],
      ),
    );
  }
}
