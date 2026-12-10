import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/brand_image.dart';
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
        padding:
            const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x6,
            ) +
            bottomInset(context),
        children: <Widget>[
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppRadius.card),
                  ),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: BrandImage('factory-illustration.webp'),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.x4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'الجودة ليست شعاراً، بل إجراءات',
                        style: AppTypography.headline.copyWith(
                          color: palette.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x2),
                      Text(
                        'كل دفعة إنتاج تمر بفحص المواد الخام، ضبط التركيبة، واختبار العبوة قبل التوزيع. ونحتفظ بسجل لكل دفعة يربطها بتاريخ الإنتاج والمواد المستخدمة.',
                        style: AppTypography.body.copyWith(
                          color: palette.textSecondary,
                          height: 1.7,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                const _Pillar(
                  icon: Icons.science_outlined,
                  title: 'فحص المواد الخام',
                  text: 'شهادة تحليل لكل مورد قبل الاستلام.',
                ),
                Divider(height: 1, color: palette.border),
                const _Pillar(
                  icon: Icons.fact_check_outlined,
                  title: 'ضبط التركيبة',
                  text: 'نسب مقاسة ومطابقة لبطاقة المنتج.',
                ),
                Divider(height: 1, color: palette.border),
                const _Pillar(
                  icon: Icons.verified_outlined,
                  title: 'اختبار العبوة',
                  text: 'تحقق من الإغلاق وسلامة الملصق.',
                ),
                Divider(height: 1, color: palette.border),
                const _Pillar(
                  icon: Icons.shield_outlined,
                  title: 'تتبع الدفعات',
                  text: 'رقم دفعة لكل منتج يسهل تتبعه.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          AppBand(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'أسئلة عن الجودة',
                  style: AppTypography.titleLarge.copyWith(
                    fontSize: 18,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),
                const _Qa(
                  question: 'هل المنتجات مسجلة؟',
                  answer:
                      'نعم، التسجيل يتم عبر الهيئة العامة للغذاء والدواء، وتُحدَّث البيانات دورياً.',
                ),
                Divider(height: 1, color: palette.border),
                const _Qa(
                  question: 'ماذا لو وصل منتج تالف؟',
                  answer:
                      'نستبدله أو نرجع المبلغ خلال 7 أيام، مع تصوير العبوة عند الاستلام.',
                ),
                Divider(height: 1, color: palette.border),
                const _Qa(
                  question: 'هل تتوفر بيانات سلامة المنتج (SDS)؟',
                  answer:
                      'نوفرها للعملاء المؤسسيين عند الطلب عبر صفحة التواصل.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'تحتاج ملف جودة لمنشأتك؟',
                  style: AppTypography.titleLarge.copyWith(
                    fontSize: 18,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'نرسل لك الشهادات وبيانات السلامة ومواصفات المنتجات بصيغة PDF لعرضها في المناقصات.',
                  style: AppTypography.caption.copyWith(
                    color: palette.textSecondary,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
                AppButton(
                  label: 'اطلب الملف',
                  variant: AppButtonVariant.outline,
                  expand: true,
                  onPressed: () => context.push(AppRoutes.contact),
                ),
                const SizedBox(height: AppSpacing.x2),
                AppButton(
                  label: 'عرض سعر',
                  size: AppButtonSize.large,
                  expand: true,
                  onPressed: () => context.push(AppRoutes.quote),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _Pillar extends StatelessWidget {
  const _Pillar({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.x3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: AppSize.touchTarget,
            height: AppSize.touchTarget,
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Icon(
              icon,
              size: AppSize.iconMedium,
              color: palette.onAccent,
            ),
          ),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTypography.title.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  text,
                  style: AppTypography.caption.copyWith(
                    color: palette.textSecondary,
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

final class _Qa extends StatelessWidget {
  const _Qa({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            question,
            style: AppTypography.title.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.x1),
          Text(
            answer,
            style: AppTypography.caption.copyWith(
              color: palette.textSecondary,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}
