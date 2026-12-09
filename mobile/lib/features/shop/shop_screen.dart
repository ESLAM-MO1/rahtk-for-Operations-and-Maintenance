import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_field.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/section_header.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/routing/app_routes.dart';
import '../site/app_actions.dart';
import 'widgets/product_card.dart';

final class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

final class _ShopScreenState extends State<ShopScreen> {
  final TextEditingController _query = TextEditingController();
  String _activeQuery = '';
  late Future<(Bootstrap, List<SiteProduct>)> _future = _load('');

  Future<(Bootstrap, List<SiteProduct>)> _load(String query) async {
    final Bootstrap bootstrap = await SiteRepository.bootstrap();
    final List<SiteProduct> products = await SiteRepository.products(
      query: query,
    );
    return (bootstrap, products);
  }

  void _search() {
    setState(() {
      _activeQuery = _query.text.trim();
      _future = _load(_activeQuery);
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(
        title: const Text('المتجر'),
        actions: const <Widget>[AppActions(showSearch: false)],
      ),
      body: FutureBuilder<(Bootstrap, List<SiteProduct>)>(
        future: _future,
        builder:
            (
              BuildContext context,
              AsyncSnapshot<(Bootstrap, List<SiteProduct>)> snapshot,
            ) {
              final bool loading =
                  snapshot.connectionState != ConnectionState.done;
              final Bootstrap? bootstrap = snapshot.data?.$1;
              final List<SiteProduct> products =
                  snapshot.data?.$2 ?? const <SiteProduct>[];

              if (snapshot.hasError) {
                return StateMessage(
                  icon: Icons.cloud_off_outlined,
                  title: 'تعذر تحميل المتجر',
                  body: 'تحقق من الاتصال ثم أعد المحاولة.',
                  actionLabel: 'إعادة المحاولة',
                  onAction: () => setState(() => _future = _load(_activeQuery)),
                );
              }

              return ListView(
                padding:
                    const EdgeInsets.only(bottom: AppSpacing.x6) +
                    bottomInset(context),
                children: <Widget>[
                  SectionHeader(
                    title: _activeQuery.isEmpty
                        ? 'متجر راحتك'
                        : 'نتائج البحث عن «$_activeQuery»',
                    subtitle:
                        'منتجات مصنعنا مباشرة إليك بأسعار المصنع. اختر من أقسام النظافة الثمانية، وأضف الكرتون لطلب الجملة.',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x4,
                    ),
                    child: AppTextField(
                      controller: _query,
                      hint: 'ابحث عن منتج...',
                      prefixIcon: Icons.search,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _search(),
                      suffix: IconButton(
                        onPressed: _search,
                        tooltip: 'بحث',
                        icon: Icon(
                          Icons.arrow_back,
                          size: AppSize.iconMedium,
                          color: palette.primary,
                        ),
                      ),
                    ),
                  ),
                  if (bootstrap != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.x4),
                      child: SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.x4,
                          ),
                          itemCount: bootstrap.categories.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: AppSpacing.x2),
                          itemBuilder: (BuildContext context, int index) {
                            final SiteCategory category =
                                bootstrap.categories[index];
                            return AppChip(
                              label: category.nameAr,
                              selected: false,
                              onTap: () => context.push(
                                AppRoutes.category(category.slug),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.x4,
                      AppSpacing.x5,
                      AppSpacing.x4,
                      AppSpacing.x3,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: palette.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Expanded(
                          child: Text(
                            loading
                                ? 'جارٍ التحميل...'
                                : '${products.length} منتج متاح — الأسعار تشمل ضريبة القيمة المضافة',
                            style: AppTypography.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (loading)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x4,
                      ),
                      child: GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: AppSpacing.x3,
                        crossAxisSpacing: AppSpacing.x3,
                        childAspectRatio: 0.66,
                        children: const <Widget>[
                          ProductCardSkeleton(),
                          ProductCardSkeleton(),
                          ProductCardSkeleton(),
                          ProductCardSkeleton(),
                        ],
                      ),
                    )
                  else if (products.isEmpty)
                    StateMessage(
                      icon: Icons.search_off,
                      title: 'لا توجد منتجات',
                      body: 'جرب كلمة بحث أخرى أو تصفح الأقسام.',
                      actionLabel: _activeQuery.isEmpty ? null : 'مسح البحث',
                      onAction: _activeQuery.isEmpty
                          ? null
                          : () {
                              _query.clear();
                              _search();
                            },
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
