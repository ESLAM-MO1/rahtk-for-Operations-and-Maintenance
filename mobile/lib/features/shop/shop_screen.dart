import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/routing/app_routes.dart';
import 'cart_store.dart';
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
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<(Bootstrap, List<SiteProduct>)>(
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

                return ListView(
                  padding:
                      const EdgeInsets.only(bottom: AppSpacing.x6) +
                      bottomInset(context),
                  children: <Widget>[
                    _StoreHeader(controller: _query, onSearch: _search),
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
                          if (bootstrap != null) ...<Widget>[
                            SizedBox(
                              height: 44,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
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
                            const SizedBox(height: AppSpacing.x4),
                          ],
                          _AvailabilityRow(
                            loading: loading,
                            count: products.length,
                          ),
                          const SizedBox(height: AppSpacing.x3),
                          if (snapshot.hasError)
                            StateMessage(
                              icon: Icons.cloud_off_outlined,
                              title: 'تعذر تحميل المتجر',
                              body: 'تحقق من الاتصال ثم أعد المحاولة.',
                              actionLabel: 'إعادة المحاولة',
                              onAction: () =>
                                  setState(() => _future = _load(_activeQuery)),
                            )
                          else if (loading)
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              mainAxisSpacing: AppSpacing.x3,
                              crossAxisSpacing: AppSpacing.x3,
                              childAspectRatio: 0.64,
                              children: const <Widget>[
                                ProductCardSkeleton(),
                                ProductCardSkeleton(),
                                ProductCardSkeleton(),
                                ProductCardSkeleton(),
                              ],
                            )
                          else if (products.isEmpty)
                            StateMessage(
                              icon: Icons.search_off,
                              title: 'لا توجد منتجات',
                              body: 'جرب كلمة بحث أخرى أو تصفح الأقسام.',
                              actionLabel: _activeQuery.isEmpty
                                  ? null
                                  : 'مسح البحث',
                              onAction: _activeQuery.isEmpty
                                  ? null
                                  : () {
                                      _query.clear();
                                      _search();
                                    },
                            )
                          else
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: products.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: AppSpacing.x3,
                                    crossAxisSpacing: AppSpacing.x3,
                                    childAspectRatio: 0.64,
                                  ),
                              itemBuilder: (BuildContext context, int index) {
                                final SiteProduct product = products[index];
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
    );
  }
}

final class _StoreHeader extends StatelessWidget {
  const _StoreHeader({required this.controller, required this.onSearch});

  final TextEditingController controller;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x4,
        AppSpacing.x4,
        AppSpacing.x4,
        AppSpacing.x5,
      ),
      decoration: BoxDecoration(
        color: palette.primaryContainer,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.sheet),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              _HeaderCircle(
                icon: Icons.person_outline,
                onTap: () => context.push(AppRoutes.account),
              ),
              Expanded(
                child: Text(
                  'متجر راحتك',
                  textAlign: TextAlign.center,
                  style: AppTypography.titleLarge.copyWith(
                    color: palette.onPrimaryContainer,
                  ),
                ),
              ),
              const _CartCircle(),
            ],
          ),
          const SizedBox(height: AppSpacing.x4),
          Text(
            'منتجات مصنعنا مباشرة إليك بأسعار المصنع. اختر من أقسام النظافة الثمانية، وأضف الكرتون لطلب الجملة.',
            style: AppTypography.body.copyWith(
              color: palette.onPrimaryContainer.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: AppSpacing.x4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3),
            decoration: BoxDecoration(
              color: palette.surfaceRaised,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              children: <Widget>[
                IconButton(
                  onPressed: onSearch,
                  tooltip: 'بحث',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.search,
                    size: AppSize.iconMedium,
                    color: palette.textSecondary,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => onSearch(),
                    style: AppTypography.body.copyWith(
                      color: palette.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن منتج...',
                      hintStyle: AppTypography.body.copyWith(
                        color: palette.textDisabled,
                      ),
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.x3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _HeaderCircle extends StatelessWidget {
  const _HeaderCircle({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Material(
      color: palette.primary,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: AppSize.iconMedium, color: palette.onPrimary),
        ),
      ),
    );
  }
}

final class _CartCircle extends StatelessWidget {
  const _CartCircle();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return ValueListenableBuilder<int>(
      valueListenable: CartStore.countNotifier,
      builder: (BuildContext context, int count, _) {
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            _HeaderCircle(
              icon: Icons.shopping_bag_outlined,
              onTap: () => context.push(AppRoutes.cart),
            ),
            if (count > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.accent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$count',
                    style: AppTypography.micro.copyWith(
                      color: palette.onAccent,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

final class _AvailabilityRow extends StatelessWidget {
  const _AvailabilityRow({required this.loading, required this.count});

  final bool loading;
  final int count;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Row(
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: palette.primaryContainer,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppSpacing.x2),
        Expanded(
          child: Text(
            loading
                ? 'جارٍ التحميل...'
                : '$count منتج متاح — الأسعار تشمل ضريبة القيمة المضافة',
            style: AppTypography.caption.copyWith(color: palette.textSecondary),
          ),
        ),
      ],
    );
  }
}
