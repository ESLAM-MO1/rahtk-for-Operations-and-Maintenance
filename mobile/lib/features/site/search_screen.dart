import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_field.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/section_header.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/routing/app_routes.dart';
import '../shop/widgets/product_card.dart';

final class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

final class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _query = TextEditingController();
  List<SiteProduct>? _results;
  bool _loading = false;
  String? _error;

  Future<void> _search() async {
    final String query = _query.text.trim();
    if (query.isEmpty) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<SiteProduct> products = await SiteRepository.products(
        query: query,
      );
      if (mounted) {
        setState(() {
          _results = products;
          _loading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString().split(':').last.trim();
          _loading = false;
        });
      }
    }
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
      appBar: AppBar(title: const Text('البحث')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x2,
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
          Expanded(
            child: _loading
                ? const LoadingView()
                : _error != null
                ? StateMessage(
                    icon: Icons.cloud_off_outlined,
                    title: 'تعذر البحث',
                    body: _error!,
                    actionLabel: 'إعادة المحاولة',
                    onAction: _search,
                  )
                : _results == null
                ? const StateMessage(
                    icon: Icons.search,
                    title: 'ابحث في المتجر',
                    body: 'اكتب اسم المنتج أو نوعه: صابون، مطهر، معطر...',
                  )
                : _results!.isEmpty
                ? const StateMessage(
                    icon: Icons.search_off,
                    title: 'لا توجد نتائج',
                    body: 'جرب كلمة بحث أخرى.',
                  )
                : Column(
                    children: <Widget>[
                      SectionHeader(
                        title: 'نتائج البحث',
                        subtitle: arabicCountProducts(_results!.length),
                      ),
                      Expanded(
                        child: GridView.builder(
                          padding:
                              const EdgeInsets.fromLTRB(
                                AppSpacing.x4,
                                0,
                                AppSpacing.x4,
                                AppSpacing.x4,
                              ) +
                              bottomInset(context),
                          itemCount: _results!.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: AppSpacing.x3,
                                crossAxisSpacing: AppSpacing.x3,
                                childAspectRatio: 0.66,
                              ),
                          itemBuilder: (BuildContext context, int index) {
                            final SiteProduct product = _results![index];
                            return ProductCard(
                              product: product,
                              onTap: () =>
                                  context.push(AppRoutes.product(product.slug)),
                            );
                          },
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
