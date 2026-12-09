import 'package:flutter/material.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/tokens.dart';
import '../../core/utils/links.dart';

final class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const String pdfUrl = 'https://rahatk.sa/rahtk-profile.pdf';

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(title: const Text('الملف التعريفي')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
        children: <Widget>[
          AppPrimaryPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.description_outlined, size: 36, color: palette.gold),
                const SizedBox(height: AppSpacing.x3),
                Text(
                  'الملف التعريفي',
                  style: AppTypography.headline.copyWith(
                    color: palette.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'منظومة راحتك لخدمات الأعمال — منظومة واحدة | علامة واحدة | وعد واحد: راحتك',
                  style: AppTypography.body.copyWith(
                    color: palette.onPrimary.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
                AppButton(
                  label: 'فتح ملف PDF',
                  icon: Icons.open_in_new,
                  variant: AppButtonVariant.gold,
                  onPressed: () async {
                    final bool opened = await Links.open(pdfUrl);
                    if (!opened && context.mounted) {
                      showAppMessage(
                        context,
                        'تعذر فتح الملف — تأكد من تثبيت عارض PDF',
                        error: true,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x4),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'ماذا يشمل الملف؟',
                  style: AppTypography.title.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),
                Text(
                  'نبذة عن المصنع وخدمات التشغيل والصيانة، تراخيص وشهادات الجودة، قوائم المنتجات والأسعار، ومعلومات التواصل الرسمية.',
                  style: AppTypography.body.copyWith(
                    color: palette.textSecondary,
                    height: 1.9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          Text(
            'إذا لم يفتح الملف على جوالك، تأكد من وجود عارض PDF مثبت على الجهاز.',
            style: AppTypography.micro.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}
