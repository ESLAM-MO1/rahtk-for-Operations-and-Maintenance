import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/network/site_api.dart';
import '../../core/routing/app_router.dart';
import '../site/app_shell.dart';
import '../site/ui.dart';
import 'cart_store.dart';

final class ProductScreen extends StatelessWidget {
  const ProductScreen({required this.product, super.key});

  final Map<String, dynamic> product;

  @override
  Widget build(BuildContext context) {
    final List<Object?> variants =
        product['variants'] as List<Object?>? ?? const <Object?>[];
    return SiteShell(
      tab: 2,
      title: Strings.store,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x2,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sheet),
              child: rahtkNetworkImage(
                product['imageUrl'] as String? ?? '',
                height: 220,
              ),
            ),
          ),
          rahtkCard(
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                GFTypography(
                  text: product['nameAr'] as String? ?? '',
                  type: GFTypographyType.typo4,
                  showDivider: false,
                  textColor: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  product['category'] as String? ?? '',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  product['description'] as String? ?? '',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
          rahtkSectionTitle('اختر المقاس'),
          rahtkCard(
            content: Column(
              children: <Widget>[
                for (final Object? entry in variants)
                  if (entry is Map<String, dynamic>)
                    GFListTile(
                      avatar: const GFAvatar(
                        size: 38,
                        backgroundColor: AppColors.primaryContainer,
                        foregroundColor: AppColors.primary,
                        child: Icon(Icons.inventory_2_outlined, size: 18),
                      ),
                      titleText:
                          '${entry['size'] ?? ''}${entry['scent'] != null && entry['scent'] != '' ? ' / ${entry['scent']}' : ''}',
                      subTitleText: '${entry['retailPrice'] ?? 0} ر.س',
                      icon: GFButton(
                        text: 'إضافة',
                        size: GFSize.SMALL,
                        shape: GFButtonShape.pills,
                        onPressed: () {
                          CartStore.add(
                            CartLine(
                              variantId: '${entry['id'] ?? ''}',
                              nameAr: '${product['nameAr'] ?? ''}',
                              qty: 1,
                              unitPrice:
                                  (entry['retailPrice'] as num?)?.toInt() ?? 0,
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تمت الإضافة إلى السلة'),
                            ),
                          );
                        },
                      ),
                    ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: rahtkButton(
              'السلة (${CartStore.count})',
              icon: Icons.shopping_cart_outlined,
              onPressed: () => context.push(AppRoutes.cart),
            ),
          ),
        ],
      ),
    );
  }
}
