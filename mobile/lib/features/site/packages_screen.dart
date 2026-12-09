import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/routing/app_routes.dart';
import '../shop/widgets/package_card.dart';
import 'app_actions.dart';

final class PackagesScreen extends StatefulWidget {
  const PackagesScreen({super.key});

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

final class _PackagesScreenState extends State<PackagesScreen> {
  late Future<Bootstrap> _future = SiteRepository.bootstrap();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(
        title: const Text('الباقات'),
        actions: const <Widget>[AppActions()],
      ),
      body: FutureBuilder<Bootstrap>(
        future: _future,
        builder: (BuildContext context, AsyncSnapshot<Bootstrap> snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView(label: 'نجهز الباقات');
          }
          if (snapshot.hasError) {
            return StateMessage(
              icon: Icons.cloud_off_outlined,
              title: 'تعذر تحميل الباقات',
              body: 'تحقق من الاتصال ثم أعد المحاولة.',
              actionLabel: 'إعادة المحاولة',
              onAction: () => setState(
                () => _future = SiteRepository.bootstrap(refresh: true),
              ),
            );
          }
          final List<SitePackage> packages = snapshot.data!.packages;
          return ListView(
            padding:
                const EdgeInsets.only(bottom: AppSpacing.x6) +
                bottomInset(context),
            children: <Widget>[
              Container(
                margin: const EdgeInsets.all(AppSpacing.x4),
                padding: const EdgeInsets.all(AppSpacing.x5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: <Color>[
                      palette.surfaceSunken,
                      palette.primaryContainer,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'الباقات الجاهزة',
                      style: AppTypography.micro.copyWith(
                        color: palette.primary,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      'باقات راحتك الجاهزة',
                      style: AppTypography.headline.copyWith(
                        fontSize: 26,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    Text(
                      'اخترنا لك المنتجات التي تحتاجها فعلاً في باقة واحدة بسعر أقل من شرائها مفردة. مناسبة للبيت والمدرسة والمسجد والفندق والسيارة.',
                      style: AppTypography.body.copyWith(
                        color: palette.textSecondary,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
              for (final SitePackage item in packages)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.x4,
                    0,
                    AppSpacing.x4,
                    AppSpacing.x4,
                  ),
                  child: PackageCard(
                    item: item,
                    onTap: () => context.push(AppRoutes.package(item.slug)),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
                child: AppBand(
                  child: Column(
                    children: <Widget>[
                      Text(
                        'تحتاج باقة مخصصة؟',
                        style: AppTypography.title.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x2),
                      Text(
                        'نبني لك باقة على مقاس منشأتك: عدد الموظفين، المساحات، ومعدل الاستهلاك الشهري. توصيل مجاني فوق 300 ر.س، وفاتورة ضريبية معتمدة.',
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(
                          color: palette.textSecondary,
                          height: 1.8,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x4),
                      AppButton(
                        label: 'اطلب عرض سعر',
                        expand: true,
                        onPressed: () => context.push(AppRoutes.quote),
                      ),
                      const SizedBox(height: AppSpacing.x2),
                      AppButton(
                        label: 'تواصل معنا',
                        variant: AppButtonVariant.outline,
                        expand: true,
                        onPressed: () => context.push(AppRoutes.contact),
                      ),
                    ],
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
