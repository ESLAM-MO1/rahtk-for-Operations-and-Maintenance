import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/routing/app_router.dart';
import 'app_shell.dart';
import 'data.dart';

final class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  static IconData iconFor(String key) {
    return switch (key) {
      'cleaning' => Icons.cleaning_services_outlined,
      'maintenance' => Icons.build_outlined,
      _ => Icons.auto_awesome_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 1,
      title: Strings.navServices,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          const _Banner(),
          const SizedBox(height: AppSpacing.x6),
          for (final SiteService service in SiteData.services)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x4,
                0,
                AppSpacing.x4,
                AppSpacing.x3,
              ),
              child: FCard(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.x4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          CircleAvatar(
                            backgroundColor: AppColors.primaryContainer,
                            child: Icon(
                              iconFor(service.icon),
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.x3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(service.title, style: AppTypography.title),
                                Text(
                                  service.tagline,
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.x3),
                      Text(service.intro, style: AppTypography.body),
                      const SizedBox(height: AppSpacing.x2),
                      for (final String bullet in service.bullets)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.x1,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Icon(
                                Icons.check,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpacing.x2),
                              Expanded(
                                child: Text(
                                  bullet,
                                  style: AppTypography.caption,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.x2),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Text('كيف نبدأ؟', style: AppTypography.titleLarge),
          ),
          const SizedBox(height: AppSpacing.x2),
          const _Steps(),
          const SizedBox(height: AppSpacing.x5),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Text('قطاعات نخدمها', style: AppTypography.titleLarge),
          ),
          const SizedBox(height: AppSpacing.x2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Wrap(
              spacing: AppSpacing.x2,
              runSpacing: AppSpacing.x1,
              children: <Widget>[
                for (final String sector in SiteData.sectors)
                  Chip(
                    label: Text(sector),
                    backgroundColor: AppColors.cream,
                    side: BorderSide.none,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FButton(
              onPress: () => context.push(AppRoutes.quote),
              child: const Text(Strings.requestQuote),
            ),
          ),
        ],
      ),
    );
  }
}

final class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Image.network(
          SiteData.servicesImage,
          height: 170,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Container(height: 170, color: AppColors.cream),
        ),
        Container(
          height: 170,
          color: AppColors.primaryDeep.withValues(alpha: 0.72),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.x5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  Strings.servicesTitle,
                  style: AppTypography.headline.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'فريق داخلي، وليس وسيطاً. عقود واضحة ومشرف مسؤول.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

final class _Steps extends StatelessWidget {
  const _Steps();

  static const List<({String title, String text})> steps =
      <({String title, String text})>[
        (title: 'معاينة مجانية', text: 'نزور المكان ونحدد الاحتياج والمساحات.'),
        (title: 'عرض سعر مكتوب', text: 'تفصيل العمالة والمواد والمدة والسعر.'),
        (title: 'بدء التشغيل', text: 'فريق ومشرف وخطة عمل واضحة.'),
        (title: 'متابعة شهرية', text: 'تقرير واجتماع مراجعة مع المسؤول.'),
      ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
      child: FCard(
        child: Column(
          children: <Widget>[
            for (final step in steps)
              FTile(
                prefix: const CircleAvatar(
                  backgroundColor: AppColors.primaryContainer,
                  child: Icon(Icons.check, color: AppColors.primary, size: 18),
                ),
                title: Text(step.title, style: AppTypography.label),
                subtitle: Text(step.text, style: AppTypography.caption),
              ),
          ],
        ),
      ),
    );
  }
}
