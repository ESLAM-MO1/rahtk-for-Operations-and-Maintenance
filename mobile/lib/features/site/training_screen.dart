import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';
import 'ui.dart';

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
          const SizedBox(height: AppSpacing.x4),
          rahtkCard(
            content: const Text(
              'أكاديمية راحتك تدرّب فرق التشغيل والصيانة على العلم والمنهج وأخلاق المهنة، وتفتح برامجها للمنشآت التي تريد رفع كفاءة فريقها.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.7,
              ),
            ),
          ),
          rahtkSectionTitle('البرامج المتاحة'),
          for (final CourseEntry course in SiteData.courses)
            rahtkCard(
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    course.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Wrap(
                    spacing: AppSpacing.x2,
                    runSpacing: AppSpacing.x2,
                    children: <Widget>[
                      GFBadge(
                        text: course.category,
                        color: AppColors.primaryContainer,
                        textColor: AppColors.primary,
                        size: GFSize.SMALL,
                      ),
                      GFBadge(
                        text: course.duration,
                        color: AppColors.surfaceSunken,
                        textColor: AppColors.textSecondary,
                        size: GFSize.SMALL,
                      ),
                      GFBadge(
                        text: course.mode,
                        color: AppColors.surfaceSunken,
                        textColor: AppColors.textSecondary,
                        size: GFSize.SMALL,
                      ),
                      GFBadge(
                        text: course.price,
                        color: AppColors.surfaceSunken,
                        textColor: AppColors.textSecondary,
                        size: GFSize.SMALL,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  Text(
                    course.description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'المقر: ${course.venue} — المقاعد: ${course.seats}',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                rahtkButton(
                  'احجز مقعدك',
                  icon: Icons.event_available_outlined,
                  size: GFSize.SMALL,
                  onPressed: () => launchUrl(
                    Uri.parse(
                      '${SiteData.whatsapp}?text=${Uri.encodeComponent('حجز برنامج تدريبي: ${course.title}')}',
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
