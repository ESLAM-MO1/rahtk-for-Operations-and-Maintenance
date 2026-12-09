import 'package:flutter/material.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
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
      appBar: AppBar(title: const Text('عروض الجملة')),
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
            padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
            children: <Widget>[
              Text(
                'أسعار الجملة بالكرتون',
                style: AppTypography.headline.copyWith(
                  fontSize: 23,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                'للمدارس والمساجد والفنادق والشركات: الحد الأدنى 10 كراتين، وتُعتمد أسعار الشركات بعد التسجيل.',
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              if (products.isEmpty)
                const StateMessage(
                  icon: Icons.inventory_2_outlined,
                  title: 'لا توجد عروض جملة حالياً',
                  body: 'اطلب عرض سعر خاص لمنشأتك ونجهزه لك.',
                )
              else
                for (final SiteProduct product in products)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.x3),
                    child: AppCard(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  product.nameAr,
                                  style: AppTypography.label.copyWith(
                                    color: palette.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  product.category,
                                  style: AppTypography.micro.copyWith(
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Text(
                                'جملة: ${Money.sar(product.wholesalePrice ?? 0)}',
                                style: AppTypography.label.copyWith(
                                  color: palette.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'مفرد: ${Money.sar(product.cheapestPrice)}',
                                style: AppTypography.micro.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: AppSpacing.x2),
              AppButton(
                label: 'اطلب عرض سعر جملة',
                expand: true,
                onPressed: () => Links.whatsapp(
                  '966500000000',
                  text: 'مرحباً، أرغب بعرض سعر جملة لمنشأتي.',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
