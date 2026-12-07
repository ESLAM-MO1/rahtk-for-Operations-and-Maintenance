import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';

final class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 3,
      title: Strings.faq,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x5),
            child: Column(
              children: <Widget>[
                const Text('الأسئلة الشائعة', style: AppTypography.display),
                const SizedBox(height: AppSpacing.x2),
                const Text(
                  'راحتك للتشغيل والصيانة',
                  style: AppTypography.label,
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  'منظومة واحدة | علامة واحدة | وعد واحد: راحتك',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FAccordion(
              children: <FAccordionItem>[
                for (final FaqEntry entry in SiteData.faqs)
                  FAccordionItem(
                    title: Text(entry.question, style: AppTypography.label),
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.x2),
                      child: Text(entry.answer, style: AppTypography.body),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FCard(
              child: Column(
                children: <Widget>[
                  const Text('لم تجد إجابتك؟', style: AppTypography.title),
                  const SizedBox(height: AppSpacing.x1),
                  const Text(
                    'فريقنا يرد على واتساب خلال ساعات العمل، أو راسلنا من صفحة التواصل.',
                    textAlign: TextAlign.center,
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  FButton(
                    onPress: () => launchUrl(Uri.parse(SiteData.whatsapp)),
                    child: const Text('واتساب'),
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
