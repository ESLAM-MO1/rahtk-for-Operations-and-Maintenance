import 'package:flutter/material.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/money/money.dart';
import '../../core/utils/links.dart';

final class WholesaleScreen extends StatefulWidget {
  const WholesaleScreen({super.key});

  @override
  State<WholesaleScreen> createState() => _WholesaleScreenState();
}

final class _WholesaleScreenState extends State<WholesaleScreen> {
  late Future<List<SiteProduct>> _future = _load();

  Future<List<SiteProduct>> _load() async {
    final List<SiteProduct> products = await SiteRepository.products();
    return products
        .where((SiteProduct item) => item.wholesalePrice != null)
        .toList(growable: false);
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
          child: Center(
            child: Material(
              color: palette.surfaceRaised,
              clipBehavior: Clip.antiAlias,
              shape: CircleBorder(side: BorderSide(color: palette.border)),
              child: InkWell(
                onTap: () => Navigator.of(context).maybePop(),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.arrow_back,
                    size: AppSize.iconMedium,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
        actions: const <Widget>[SizedBox(width: 56)],
        title: Text(
          'عروض الجملة',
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
      body: FutureBuilder<List<SiteProduct>>(
        future: _future,
        builder: (BuildContext context, AsyncSnapshot<List<SiteProduct>> snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return StateMessage(
              icon: Icons.cloud_off_outlined,
              title: 'تعذر تحميل الأسعار',
              body: 'تحقق من الاتصال ثم أعد المحاولة.',
              actionLabel: 'إعادة المحاولة',
              onAction: () => setState(() => _future = _load()),
            );
          }
          final List<SiteProduct> products = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.x4),
            children: <Widget>[
              Text(
                'أسعار الجملة بالكرتون',
                style: AppTypography.headline.copyWith(color: palette.primary),
              ),
              const SizedBox(height: AppSpacing.x1),
              Text(
                'للمدارس والمساجد والفنادق والشركات: الحد الأدنى 10 كراتين، وتُعتمد أسعار الشركات بعد التسجيل.',
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.x6),
              if (products.isEmpty)
                const StateMessage(
                  icon: Icons.inventory_2_outlined,
                  title: 'لا توجد عروض جملة حالياً',
                  body: 'اطلب عرض سعر خاص لمنشأتك ونجهزه لك.',
                )
              else
                Material(
                  color: palette.surfaceRaised,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sheet),
                    side: BorderSide(color: palette.border),
                  ),
                  child: Column(
                    children: <Widget>[
                      for (
                        int index = 0;
                        index < products.length;
                        index++
                      ) ...<Widget>[
                        if (index > 0)
                          Divider(color: palette.border, height: 1),
                        _WholesaleRow(product: products[index]),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: palette.surfaceRaised,
          border: Border(top: BorderSide(color: palette.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: AppButton(
              label: 'اطلب عرض سعر جملة',
              size: AppButtonSize.large,
              expand: true,
              onPressed: () async {
                final Bootstrap bootstrap = await SiteRepository.bootstrap();
                if (context.mounted) {
                  await Links.whatsapp(
                    bootstrap.whatsappNumber,
                    text: 'مرحباً، أرغب بعرض سعر جملة لمنشأتي.',
                  );
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

final class _WholesaleRow extends StatelessWidget {
  const _WholesaleRow({required this.product});

  final SiteProduct product;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.x3),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.control),
            child: SizedBox(
              width: 48,
              height: 48,
              child: product.image == null
                  ? ColoredBox(
                      color: palette.surfaceSunken,
                      child: Icon(
                        Icons.inventory_2_outlined,
                        size: AppSize.iconMedium,
                        color: palette.primary,
                      ),
                    )
                  : BrandImage(product.image),
            ),
          ),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  product.nameAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title.copyWith(
                    fontFamily: AppTypography.displayFamily,
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  product.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.x2),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                'جملة: ${Money.sar(product.wholesalePrice ?? 0)}',
                style: AppTypography.title.copyWith(
                  fontFamily: AppTypography.displayFamily,
                  color: palette.primary,
                ),
              ),
              Text(
                'مفرد: ${Money.sar(product.cheapestPrice)}',
                style: AppTypography.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
