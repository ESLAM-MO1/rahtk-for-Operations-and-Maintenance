import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/routing/app_routes.dart';
import 'widgets/product_card.dart';

final class CategoryScreen extends StatefulWidget {
  const CategoryScreen({required this.slug, super.key});

  final String slug;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

final class _CategoryScreenState extends State<CategoryScreen> {
  late Future<(SiteCategory?, List<SiteProduct>)> _future = _load();
  String _name = 'القسم';

  Future<(SiteCategory?, List<SiteProduct>)> _load() async {
    final Bootstrap bootstrap = await SiteRepository.bootstrap();
    final List<SiteProduct> products = await SiteRepository.products(
      category: widget.slug,
    );
    SiteCategory? category;
    for (final SiteCategory item in bootstrap.categories) {
      if (item.slug == widget.slug) {
        category = item;
      }
    }
    if (mounted && category != null) {
      setState(() => _name = category!.nameAr);
    }
    return (category, products);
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
            _ContextHeader(title: _name, onBack: () => context.pop()),
            Expanded(
              child: FutureBuilder<(SiteCategory?, List<SiteProduct>)>(
                future: _future,
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<(SiteCategory?, List<SiteProduct>)>
                      snapshot,
                    ) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const LoadingView(label: 'نجهز القسم');
                      }
                      if (snapshot.hasError) {
                        return StateMessage(
                          icon: Icons.cloud_off_outlined,
                          title: 'تعذر تحميل القسم',
                          body: 'تحقق من الاتصال ثم أعد المحاولة.',
                          actionLabel: 'إعادة المحاولة',
                          onAction: () => setState(() => _future = _load()),
                        );
                      }
                      final (
                        SiteCategory? category,
                        List<SiteProduct> products,
                      ) = snapshot.data!;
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
                                _CategoryHero(
                                  category: category,
                                  count: products.length,
                                  fallbackSlug: widget.slug,
                                ),
                                const SizedBox(height: AppSpacing.x4),
                                if (products.isEmpty)
                                  const StateMessage(
                                    icon: Icons.inventory_2_outlined,
                                    title: 'القسم فارغ حالياً',
                                    body: 'نضيف منتجات جديدة قريباً.',
                                  )
                                else
                                  GridView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: products.length,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          mainAxisSpacing: AppSpacing.x3,
                                          crossAxisSpacing: AppSpacing.x3,
                                          childAspectRatio: 0.64,
                                        ),
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                          final SiteProduct product =
                                              products[index];
                                          return ProductCard(
                                            product: product,
                                            onTap: () => context.push(
                                              AppRoutes.product(product.slug),
                                            ),
                                          );
                                        },
                                  ),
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

final class _ContextHeader extends StatelessWidget {
  const _ContextHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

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
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleLarge.copyWith(
                color: palette.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 40),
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

final class _CategoryHero extends StatelessWidget {
  const _CategoryHero({
    required this.category,
    required this.count,
    required this.fallbackSlug,
  });

  final SiteCategory? category;
  final int count;
  final String fallbackSlug;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final String name = category?.nameAr ?? 'القسم';
    final String tagline = category?.tagline ?? '';
    final String image = category?.imageUrl ?? '';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.x4),
      decoration: BoxDecoration(
        color: palette.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppBadge(
                  '${arabicCountProducts(count)} في القسم',
                  color: palette.primary,
                  textColor: palette.accent,
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  name,
                  style: AppTypography.headline.copyWith(
                    color: palette.onPrimaryContainer,
                  ),
                ),
                if (tagline.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    tagline,
                    style: AppTypography.caption.copyWith(
                      color: palette.onPrimaryContainer.withValues(alpha: 0.82),
                      height: 1.6,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.x3),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.control),
            child: SizedBox(
              width: 96,
              height: 96,
              child: image.isNotEmpty
                  ? BrandImage(image)
                  : ColoredBox(
                      color: palette.surfaceRaised.withValues(alpha: 0.14),
                      child: Center(
                        child: Text(
                          categoryIcon(category?.slug ?? fallbackSlug),
                          style: const TextStyle(fontSize: 34),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
