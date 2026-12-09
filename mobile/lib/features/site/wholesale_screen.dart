import 'package:flutter/material.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/section_header.dart';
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
            padding:
                const EdgeInsets.only(top: AppSpacing.x2) +
                bottomInset(context),
            children: <Widget>[
              const SectionHeader(
                title: 'أسعار الجملة بالكرتون',
                subtitle:
                    'للمدارس والمساجد والفنادق والشركات: الحد الأدنى 10 كراتين، وتُعتمد أسعار الشركات بعد التسجيل.',
              ),
              if (products.isEmpty)
                const StateMessage(
                  icon: Icons.inventory_2_outlined,
                  title: 'لا توجد عروض جملة حالياً',
                  body: 'اطلب عرض سعر خاص لمنشأتك ونجهزه لك.',
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x4,
                  ),
                  child: AppCard(
                    padding: EdgeInsets.zero,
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
                ),
              const SizedBox(height: AppSpacing.x5),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
                child: AppButton(
                  label: 'اطلب عرض سعر جملة',
                  size: AppButtonSize.large,
                  expand: true,
                  onPressed: () => Links.whatsapp(
                    '966500000000',
                    text: 'مرحباً، أرغب بعرض سعر جملة لمنشأتي.',
                  ),
                ),
              ),
            ],
          );
        },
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x4,
        vertical: AppSpacing.x3,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.inventory_2_outlined,
              size: AppSize.iconMedium,
              color: palette.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.x3),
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
          const SizedBox(width: AppSpacing.x2),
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
    );
  }
}
