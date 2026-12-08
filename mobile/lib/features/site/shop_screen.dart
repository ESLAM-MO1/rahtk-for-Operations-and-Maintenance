import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';
import 'ui.dart';

final class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 2,
      title: Strings.store,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          const SizedBox(height: AppSpacing.x4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: GFSearchBar<String>(
              searchList: SiteData.categories,
              searchBoxInputDecoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surfaceRaised,
                prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.x4,
                  vertical: AppSpacing.x3,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              overlaySearchListItemBuilder: (String item) {
                return GFListTile(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x4,
                    vertical: AppSpacing.x3,
                  ),
                  titleText: item,
                );
              },
              searchQueryBuilder: (String query, List<String> list) {
                return list
                    .where((String item) => item.contains(query))
                    .toList();
              },
              onItemSelected: (String item) {},
            ),
          ),
          rahtkSectionTitle('تسوق حسب القسم'),
          rahtkCard(
            content: Column(
              children: <Widget>[
                for (final SiteCategory category in SiteData.shopCategories)
                  GFListTile(
                    avatar: GFAvatar(
                      size: 54,
                      shape: GFAvatarShape.square,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      backgroundColor: AppColors.primaryContainer,
                      backgroundImage: AssetImage(category.image),
                    ),
                    titleText: category.name,
                    subTitleText: category.tagline,
                    onTap: () =>
                        launchUrl(Uri.parse('${SiteData.baseUrl}/shop')),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x2,
                      vertical: AppSpacing.x2,
                    ),
                  ),
              ],
            ),
          ),
          rahtkSectionTitle('الأكثر مبيعاً'),
          rahtkCard(
            content: Column(
              children: <Widget>[
                for (final SiteProduct product in SiteData.bestSellers)
                  GFListTile(
                    avatar: GFAvatar(
                      size: 54,
                      shape: GFAvatarShape.square,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      backgroundImage: AssetImage(product.image),
                    ),
                    titleText: product.name,
                    subTitleText: '${product.category}  •  ${product.price}',
                    onTap: () =>
                        launchUrl(Uri.parse('${SiteData.baseUrl}/shop')),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x2,
                      vertical: AppSpacing.x2,
                    ),
                  ),
              ],
            ),
          ),
          rahtkCard(
            content: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'الشراء من المتجر',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSpacing.x2),
                Text(
                  'الأسعار تشمل ضريبة القيمة المضافة، والدفع متاح بمدى وفيزا وماستركارد والتحويل البنكي والدفع عند الاستلام.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              rahtkButton(
                'فتح المتجر',
                icon: Icons.shopping_bag_outlined,
                onPressed: () =>
                    launchUrl(Uri.parse('${SiteData.baseUrl}/shop')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
