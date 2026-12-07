import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';

final class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 3,
      title: Strings.profile,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(AppSpacing.x4),
            padding: const EdgeInsets.all(AppSpacing.x5),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'الملف التعريفي لمنظومة راحتك',
                  style: AppTypography.headline.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'تعرّف على منظومة راحتك: التصنيع، التشغيل والصيانة، المتجر، الفاتورة، والتدريب في ملف واحد.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FCard(
              child: FButton(
                onPress: () => launchUrl(Uri.parse(SiteData.profilePdf)),
                child: const Text('فتح الملف التعريفي (PDF)'),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Text('ما تشمله المنظومة', style: AppTypography.title),
          ),
          const SizedBox(height: AppSpacing.x3),
          for (final String item in SiteData.stats)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x4,
                0,
                AppSpacing.x4,
                AppSpacing.x2,
              ),
              child: FCard(
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.verified_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.x3),
                    Expanded(child: Text(item, style: AppTypography.label)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.x4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FButton(
              variant: FButtonVariant.outline,
              onPress: () => launchUrl(Uri.parse(SiteData.whatsapp)),
              child: const Text('اطلب نسخة عبر واتساب'),
            ),
          ),
        ],
      ),
    );
  }
}
