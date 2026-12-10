import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_scaffold.dart';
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
      appBar: AppBar(
        centerTitle: true,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.x4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _CircleBack(palette: palette),
          ),
        ),
        actions: const <Widget>[SizedBox(width: 56)],
        title: Text(
          'البحث',
          style: AppTypography.titleLarge.copyWith(
            fontSize: 18,
            color: palette.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: palette.border),
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x2,
            ),
            child: TextField(
              controller: _query,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              style: AppTypography.body.copyWith(color: palette.textPrimary),
              decoration: InputDecoration(
                hintText: 'ابحث عن منتج...',
                hintStyle: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                ),
                filled: true,
                fillColor: palette.surfaceRaised,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.x4,
                  vertical: AppSpacing.x3,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  size: AppSize.iconMedium,
                  color: palette.primary,
                ),
                suffixIcon: IconButton(
                  onPressed: _search,
                  tooltip: 'بحث',
                  icon: Icon(
                    Icons.arrow_back,
                    size: AppSize.iconMedium,
                    color: palette.textSecondary,
                  ),
                ),
                border: _border(palette.border),
                enabledBorder: _border(palette.border),
                focusedBorder: _border(palette.primary),
                disabledBorder: _border(palette.border),
                errorBorder: _border(palette.error),
                focusedErrorBorder: _border(palette.error),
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
                ? const _SearchIntro()
                : _results!.isEmpty
                ? const StateMessage(
                    icon: Icons.search_off,
                    title: 'لا توجد نتائج',
                    body: 'جرب كلمة بحث أخرى.',
                  )
                : Column(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.x4,
                          AppSpacing.x2,
                          AppSpacing.x4,
                          AppSpacing.x3,
                        ),
                        child: Row(
                          children: <Widget>[
                            Text(
                              'نتائج البحث',
                              style: AppTypography.titleLarge.copyWith(
                                fontSize: 18,
                                color: palette.primary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              arabicCountProducts(_results!.length),
                              style: AppTypography.caption.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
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

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      borderSide: BorderSide(color: color),
    );
  }
}

final class _CircleBack extends StatelessWidget {
  const _CircleBack({required this.palette});

  final RahtkPalette palette;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Material(
        color: palette.surfaceRaised,
        clipBehavior: Clip.antiAlias,
        shape: CircleBorder(side: BorderSide(color: palette.border)),
        child: InkWell(
          onTap: () => Navigator.of(context).maybePop(),
          child: Icon(
            Icons.arrow_back,
            size: AppSize.iconMedium,
            color: palette.textPrimary,
          ),
        ),
      ),
    );
  }
}

final class _SearchIntro extends StatelessWidget {
  const _SearchIntro();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.x4),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.x6),
          decoration: BoxDecoration(
            color: palette.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadius.sheet),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: palette.accent,
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                ),
                child: Icon(Icons.search, size: 32, color: palette.onAccent),
              ),
              const SizedBox(height: AppSpacing.x3),
              Text(
                'ابحث في المتجر',
                style: AppTypography.titleLarge.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.x1),
              Text(
                'اكتب اسم المنتج أو نوعه: صابون، مطهر، معطر...',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
