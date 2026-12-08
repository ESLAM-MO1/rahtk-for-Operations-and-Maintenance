import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';
import 'ui.dart';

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
          const SizedBox(height: AppSpacing.x4),
          rahtkCard(
            content: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'أي استفسار عن المنتجات أو الباقات أو عقود التشغيل والصيانة، فريق راحتك جاهز للرد.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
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
                rahtkRow(
                  icon: Icons.chat_outlined,
                  title: 'واتساب',
                  subtitle: 'رد سريع خلال ساعات العمل',
                  onTap: () => launchUrl(Uri.parse(SiteData.whatsapp)),
                ),
                rahtkRow(
                  icon: Icons.email_outlined,
                  title: email,
                  subtitle: 'البريد الإلكتروني',
                  onTap: () => launchUrl(Uri.parse('mailto:$email')),
                ),
                rahtkRow(
                  icon: Icons.phone_outlined,
                  title: phone,
                  subtitle: 'الاتصال المباشر',
                  onTap: () => launchUrl(Uri.parse('tel:$phone')),
                ),
              ],
            ),
          ),
          rahtkCard(
            content: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                GFTypography(
                  text: 'الموقع الرسمي',
                  type: GFTypographyType.typo5,
                  showDivider: false,
                  textColor: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                SizedBox(height: AppSpacing.x2),
                Text(
                  SiteData.baseUrl,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              rahtkButton(
                'فتح الموقع',
                type: GFButtonType.outline,
                icon: Icons.open_in_new,
                onPressed: () => launchUrl(Uri.parse(SiteData.baseUrl)),
              ),
            ],
          ),
          rahtkCard(
            content: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'أسئلة متكررة',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSpacing.x2),
                Text(
                  'إجابات عن التوصيل والدفع والعقود والمنتجات تجدها في صفحة الأسئلة الشائعة.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
