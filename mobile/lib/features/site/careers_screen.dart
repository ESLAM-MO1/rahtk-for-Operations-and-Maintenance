import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';
import 'ui.dart';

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
          const SizedBox(height: AppSpacing.x4),
          rahtkCard(
            content: const Text(
              'انضم لفريق راحتك. نبحث عن أشخاص يلتزمون بالجودة ويحبون العمل الميداني، وندربهم في أكاديمية راحتك قبل أول يوم.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.7,
              ),
            ),
          ),
          rahtkSectionTitle('الوظائف المتاحة'),
          for (final JobEntry job in SiteData.jobs)
            rahtkCard(
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    job.title,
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
                        text: job.department,
                        color: AppColors.primaryContainer,
                        textColor: AppColors.primary,
                        size: GFSize.SMALL,
                      ),
                      GFBadge(
                        text: job.city,
                        color: AppColors.surfaceSunken,
                        textColor: AppColors.textSecondary,
                        size: GFSize.SMALL,
                      ),
                      GFBadge(
                        text: job.type,
                        color: AppColors.surfaceSunken,
                        textColor: AppColors.textSecondary,
                        size: GFSize.SMALL,
                      ),
                      GFBadge(
                        text: job.salary,
                        color: AppColors.surfaceSunken,
                        textColor: AppColors.textSecondary,
                        size: GFSize.SMALL,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  Text(
                    job.description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'المتطلبات: ${job.requirements}',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                rahtkButton(
                  'تقديم على الوظيفة',
                  icon: Icons.send_outlined,
                  size: GFSize.SMALL,
                  onPressed: () => launchUrl(
                    Uri.parse(
                      '${SiteData.whatsapp}?text=${Uri.encodeComponent('تقديم على وظيفة: ${job.title}')}',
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
