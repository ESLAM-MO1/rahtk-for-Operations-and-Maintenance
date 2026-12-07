import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';

final class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 3,
      title: Strings.training,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(AppSpacing.x4),
            padding: const EdgeInsets.all(AppSpacing.x5),
            decoration: BoxDecoration(
              color: AppColors.brandBlue,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'أكاديمية راحتك',
                  style: AppTypography.headline.copyWith(
                    color: AppColors.onBrandBlue,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'علم ومنهج وأخلاق مهنة. ندرّب فرقنا ومن يرغب بالانضمام إلينا على النظافة المهنية والسلامة وإدارة فرق التشغيل.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.onBrandBlue,
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Text('الدورات المتاحة', style: AppTypography.title),
          ),
          const SizedBox(height: AppSpacing.x3),
          for (final CourseEntry course in SiteData.courses)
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
                    Text(course.title, style: AppTypography.title),
                    const SizedBox(height: AppSpacing.x1),
                    Wrap(
                      spacing: AppSpacing.x2,
                      runSpacing: AppSpacing.x1,
                      children: <Widget>[
                        Chip(
                          label: Text(
                            course.category,
                            style: AppTypography.caption,
                          ),
                          backgroundColor: AppColors.primaryContainer,
                        ),
                        Chip(
                          label: Text(
                            course.duration,
                            style: AppTypography.caption,
                          ),
                          backgroundColor: AppColors.surfaceSunken,
                        ),
                        Chip(
                          label: Text(
                            course.mode,
                            style: AppTypography.caption,
                          ),
                          backgroundColor: AppColors.surfaceSunken,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Text(course.description, style: AppTypography.body),
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      'المقاعد: ${course.seats} | المكان: ${course.venue} | السعر: ${course.price}',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    FButton(
                      onPress: () {
                        final String text =
                            'أريد التسجيل في دورة ${course.title}';
                        launchUrl(
                          Uri.parse(
                            '${SiteData.whatsapp}?text=${Uri.encodeComponent(text)}',
                          ),
                        );
                      },
                      child: const Text('التسجيل عبر واتساب'),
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
