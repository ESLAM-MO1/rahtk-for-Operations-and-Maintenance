import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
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
      appBar: AppBar(title: Text(_name)),
      body: FutureBuilder<(SiteCategory?, List<SiteProduct>)>(
        future: _future,
        builder:
            (
              BuildContext context,
              AsyncSnapshot<(SiteCategory?, List<SiteProduct>)> snapshot,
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
              final (SiteCategory? category, List<SiteProduct> products) =
                  snapshot.data!;
              return ListView(
                padding:
                    const EdgeInsets.only(bottom: AppSpacing.x6) +
                    bottomInset(context),
                children: <Widget>[
                  AppCard(
                    margin: const EdgeInsets.all(AppSpacing.x4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text(
                              'قسم',
                              style: AppTypography.micro.copyWith(
                                color: palette.primary,
                                letterSpacing: 1.4,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${products.length} منتج في هذا القسم',
                              style: AppTypography.micro.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.x3),
                        Row(
                          children: <Widget>[
                            Container(
                              width: 52,
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: palette.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.card,
                                ),
                              ),
                              child: Text(
                                categoryIcon(category?.slug ?? widget.slug),
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.x3),
                            Expanded(
                              child: Text(
                                category?.nameAr ?? 'القسم',
                                style: AppTypography.headline.copyWith(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w300,
                                  color: palette.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if ((category?.tagline ?? '').isNotEmpty) ...<Widget>[
                          const SizedBox(height: AppSpacing.x3),
                          Text(
                            category!.tagline,
                            style: AppTypography.body.copyWith(
                              color: palette.textSecondary,
                              height: 1.8,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (products.isEmpty)
                    const StateMessage(
                      icon: Icons.inventory_2_outlined,
                      title: 'القسم فارغ حالياً',
                      body: 'نضيف منتجات جديدة قريباً.',
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x4,
                      ),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: products.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: AppSpacing.x3,
                              crossAxisSpacing: AppSpacing.x3,
                              childAspectRatio: 0.66,
                            ),
                        itemBuilder: (BuildContext context, int index) {
                          final SiteProduct product = products[index];
                          return ProductCard(
                            product: product,
                            onTap: () =>
                                context.push(AppRoutes.product(product.slug)),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
      ),
    );
  }
}
