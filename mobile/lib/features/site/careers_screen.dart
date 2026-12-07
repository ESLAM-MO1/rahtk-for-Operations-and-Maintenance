import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';

final class CareersScreen extends StatelessWidget {
  const CareersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 3,
      title: Strings.careers,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(AppSpacing.x4),
            padding: const EdgeInsets.all(AppSpacing.x5),
            decoration: BoxDecoration(
              color: AppColors.primaryDeep,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'انضم إلى فريق راحتك',
                  style: AppTypography.headline.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'نبحث عن أشخاص يؤمنون أن النظافة والتشغيل والصيانة مهنة تستحق الاحترام. تدريب مستمر، فريق داعم، وعمل واضح في مواقع حقيقية.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Text('الوظائف المتاحة', style: AppTypography.title),
          ),
          const SizedBox(height: AppSpacing.x3),
          for (final JobEntry job in SiteData.jobs)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x4,
                0,
                AppSpacing.x4,
                AppSpacing.x3,
              ),
              child: FCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(job.title, style: AppTypography.title),
                    const SizedBox(height: AppSpacing.x1),
                    Wrap(
                      spacing: AppSpacing.x2,
                      runSpacing: AppSpacing.x1,
                      children: <Widget>[
                        Chip(
                          label: Text(
                            job.department,
                            style: AppTypography.caption,
                          ),
                          backgroundColor: AppColors.primaryContainer,
                        ),
                        Chip(
                          label: Text(job.city, style: AppTypography.caption),
                          backgroundColor: AppColors.surfaceSunken,
                        ),
                        Chip(
                          label: Text(job.type, style: AppTypography.caption),
                          backgroundColor: AppColors.surfaceSunken,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Text(job.description, style: AppTypography.body),
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      'المتطلبات: ${job.requirements}',
                      style: AppTypography.body,
                    ),
                    const SizedBox(height: AppSpacing.x1),
                    Text('الراتب: ${job.salary}', style: AppTypography.caption),
                    const SizedBox(height: AppSpacing.x3),
                    FButton(
                      onPress: () {
                        final String text =
                            'أريد التقديم على وظيفة ${job.title}';
                        launchUrl(
                          Uri.parse(
                            '${SiteData.whatsapp}?text=${Uri.encodeComponent(text)}',
                          ),
                        );
                      },
                      child: const Text('تقديم عبر واتساب'),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FCard(
              child: Column(
                children: <Widget>[
                  const Text(
                    'ما لقيت وظيفة تناسبك؟',
                    style: AppTypography.title,
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  const Text(
                    'ابعث لنا نبذة عنك وسنعود إليك عند توفر فرصة مناسبة.',
                    textAlign: TextAlign.center,
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  FButton(
                    variant: FButtonVariant.outline,
                    onPress: () => launchUrl(Uri.parse(SiteData.whatsapp)),
                    child: const Text('تواصل معنا'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
