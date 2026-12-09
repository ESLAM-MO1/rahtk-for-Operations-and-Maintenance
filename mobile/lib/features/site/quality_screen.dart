import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/tokens.dart';
import '../../core/routing/app_routes.dart';

final class QualityScreen extends StatelessWidget {
  const QualityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(title: const Text('الجودة والشهادات')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
        children: <Widget>[
          Text(
            'الجودة ليست شعاراً، بل إجراءات',
            style: AppTypography.headline.copyWith(
              fontSize: 23,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          Text(
            'كل دفعة إنتاج تمر بفحص المواد الخام، ضبط التركيبة، واختبار العبوة قبل التوزيع. ونحتفظ بسجل لكل دفعة يربطها بتاريخ الإنتاج والمواد المستخدمة.',
            style: AppTypography.body.copyWith(
              color: palette.textSecondary,
              height: 1.9,
            ),
          ),
          const SizedBox(height: AppSpacing.x4),
          const _QualityCard(
            icon: Icons.science_outlined,
            title: 'فحص المواد الخام',
            text: 'شهادة تحليل لكل مورد قبل الاستلام.',
          ),
          const _QualityCard(
            icon: Icons.fact_check_outlined,
            title: 'ضبط التركيبة',
            text: 'نسب مقاسة ومطابقة لبطاقة المنتج.',
          ),
          const _QualityCard(
            icon: Icons.verified_outlined,
            title: 'اختبار العبوة',
            text: 'تحقق من الإغلاق وسلامة الملصق.',
          ),
          const _QualityCard(
            icon: Icons.shield_outlined,
            title: 'تتبع الدفعات',
            text: 'رقم دفعة لكل منتج يسهل تتبعه.',
          ),
          const SizedBox(height: AppSpacing.x4),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'أسئلة عن الجودة',
                  style: AppTypography.title.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),
                const _Qa(
                  question: 'هل المنتجات مسجلة؟',
                  answer:
                      'نعم، التسجيل يتم عبر الهيئة العامة للغذاء والدواء، وتُحدَّث البيانات دورياً.',
                ),
                const _Qa(
                  question: 'ماذا لو وصل منتج تالف؟',
                  answer:
                      'نستبدله أو نرجع المبلغ خلال 7 أيام، مع تصوير العبوة عند الاستلام.',
                ),
                const _Qa(
                  question: 'هل تتوفر بيانات سلامة المنتج (SDS)؟',
                  answer:
                      'نوفرها للعملاء المؤسسيين عند الطلب عبر صفحة التواصل.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x4),
          AppBand(
            child: Column(
              children: <Widget>[
                Text(
                  'تحتاج ملف جودة لمنشأتك؟',
                  style: AppTypography.title.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'نرسل لك الشهادات وبيانات السلامة ومواصفات المنتجات بصيغة PDF لعرضها في المناقصات.',
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    color: palette.textSecondary,
                    height: 1.8,
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppButton(
                        label: 'اطلب الملف',
                        variant: AppButtonVariant.outline,
                        onPressed: () => context.push(AppRoutes.contact),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.x2),
                    Expanded(
                      child: AppButton(
                        label: 'عرض سعر',
                        onPressed: () => context.push(AppRoutes.quote),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _QualityCard extends StatelessWidget {
  const _QualityCard({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
      child: AppCard(
        child: Row(
          children: <Widget>[
            Icon(icon, size: 26, color: palette.primary),
            const SizedBox(width: AppSpacing.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTypography.body.copyWith(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    text,
                    style: AppTypography.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _Qa extends StatelessWidget {
  const _Qa({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            question,
            style: AppTypography.body.copyWith(
              color: palette.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            answer,
            style: AppTypography.caption.copyWith(
              color: palette.textSecondary,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}
