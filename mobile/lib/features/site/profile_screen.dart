import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';
import 'ui.dart';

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
          const SizedBox(height: AppSpacing.x4),
          rahtkCard(
            color: AppColors.primary,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const GFTypography(
                  text: 'الملف التعريفي لمنظومة راحتك',
                  type: GFTypographyType.typo3,
                  showDivider: false,
                  textColor: AppColors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'تعرّف على منظومة راحتك: التصنيع، التشغيل والصيانة، المتجر، الفاتورة، والتدريب في ملف واحد.',
                  style: TextStyle(
                    color: AppColors.onPrimary.withValues(alpha: 0.9),
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
          rahtkCard(
            content: Column(
              children: <Widget>[
                rahtkButton(
                  'فتح الملف التعريفي (PDF)',
                  icon: Icons.picture_as_pdf_outlined,
                  onPressed: () => launchUrl(Uri.parse(SiteData.profilePdf)),
                ),
                const SizedBox(height: AppSpacing.x2),
                rahtkButton(
                  'اطلب نسخة عبر واتساب',
                  type: GFButtonType.outline,
                  icon: Icons.chat_outlined,
                  onPressed: () => launchUrl(Uri.parse(SiteData.whatsapp)),
                ),
              ],
            ),
          ),
          rahtkSectionTitle('ما تشمله المنظومة'),
          rahtkCard(
            content: Column(
              children: <Widget>[
                for (final String item in SiteData.stats)
                  rahtkRow(icon: Icons.verified_outlined, title: item),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
