import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';

final class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  static const String email = 'info@rahtk.sa';
  static const String phone = '+966500000000';

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 3,
      title: Strings.contact,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('تواصل معنا', style: AppTypography.display),
                SizedBox(height: AppSpacing.x2),
                Text(
                  'أي استفسار عن المنتجات أو الباقات أو عقود التشغيل والصيانة، فريق راحتك جاهز للرد.',
                  style: AppTypography.body,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FCard(
              child: Column(
                children: <Widget>[
                  FTile(
                    prefix: const CircleAvatar(
                      backgroundColor: AppColors.primaryContainer,
                      child: Icon(
                        Icons.chat_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    title: const Text('واتساب', style: AppTypography.label),
                    subtitle: const Text('رد سريع خلال ساعات العمل'),
                    suffix: const Icon(
                      Icons.chevron_left,
                      color: AppColors.textSecondary,
                    ),
                    onPress: () => launchUrl(Uri.parse(SiteData.whatsapp)),
                  ),
                  FTile(
                    prefix: const CircleAvatar(
                      backgroundColor: AppColors.primaryContainer,
                      child: Icon(
                        Icons.email_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    title: const Text(email, style: AppTypography.label),
                    subtitle: const Text('البريد الإلكتروني'),
                    suffix: const Icon(
                      Icons.chevron_left,
                      color: AppColors.textSecondary,
                    ),
                    onPress: () => launchUrl(Uri.parse('mailto:$email')),
                  ),
                  FTile(
                    prefix: const CircleAvatar(
                      backgroundColor: AppColors.primaryContainer,
                      child: Icon(
                        Icons.phone_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    title: const Text(phone, style: AppTypography.label),
                    subtitle: const Text('الاتصال المباشر'),
                    suffix: const Icon(
                      Icons.chevron_left,
                      color: AppColors.textSecondary,
                    ),
                    onPress: () => launchUrl(Uri.parse('tel:$phone')),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('الموقع الرسمي', style: AppTypography.title),
                  const SizedBox(height: AppSpacing.x1),
                  const Text(SiteData.baseUrl, style: AppTypography.body),
                  const SizedBox(height: AppSpacing.x3),
                  FButton(
                    variant: FButtonVariant.outline,
                    onPress: () => launchUrl(Uri.parse(SiteData.baseUrl)),
                    child: const Text('فتح الموقع'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('أسئلة متكررة', style: AppTypography.title),
                SizedBox(height: AppSpacing.x2),
                Text(
                  'إجابات عن التوصيل والدفع والعقود والمنتجات تجدها في صفحة الأسئلة الشائعة.',
                  style: AppTypography.body,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
