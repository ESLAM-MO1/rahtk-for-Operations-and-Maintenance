import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/tokens.dart';
import '../../core/routing/app_routes.dart';

final class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(title: const Text('من نحن')),
      body: ListView(
        padding:
            const EdgeInsets.only(bottom: AppSpacing.x6) + bottomInset(context),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sheet),
              child: Stack(
                children: <Widget>[
                  const AspectRatio(
                    aspectRatio: 16 / 9,
                    child: BrandImage('factory-banner.webp'),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.centerStart,
                          end: AlignmentDirectional.centerEnd,
                          colors: <Color>[
                            palette.surface.withValues(alpha: 0.95),
                            palette.surface.withValues(alpha: 0.5),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: AppSpacing.x5,
                    bottom: AppSpacing.x5,
                    child: Text(
                      'راحتك للتشغيل والصيانة',
                      style: AppTypography.headline.copyWith(
                        fontSize: 24,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'من نحن',
                  style: AppTypography.headline.copyWith(
                    fontSize: 22,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                const _Paragraph(
                  'راحتك للتشغيل والصيانة: مصنع منظفات سعودي وشركة تشغيل وصيانة في الرياض. صناعة واحدة وتشغيل واحد تحت علامة واحدة، حتى يصلك المنتج بسعر المصنع والخدمة بعقد واضح.',
                ),
                const _Paragraph(
                  'نخدم البيوت والمدارس والمساجد والفنادق والشركات: منظفات بمواصفات معتمدة، وفرق تشغيل وصيانة بمشرف مسؤول، وفواتير ضريبية وتتبّع لكل دفعة إنتاج.',
                ),
                const SizedBox(height: AppSpacing.x4),
                const _Value(
                  icon: Icons.factory_outlined,
                  title: 'مصنع راحتك',
                  text:
                      'إنتاج الصابون والمطهرات ومنظفات المنزل والصناعة، بجودة ثابتة وتتبّع للدفعات.',
                ),
                const _Value(
                  icon: Icons.groups_outlined,
                  title: 'تشغيل وصيانة',
                  text:
                      'عمالة نظافة مدرّبة وفريق صيانة يغطي سباكة وكهرباء وتكييف، بعقود شهرية وسنوية.',
                ),
                const _Value(
                  icon: Icons.verified_outlined,
                  title: 'علامة واحدة',
                  text: 'منظومة واحدة، علامة واحدة، وعد واحد: راحتك.',
                ),
                const SizedBox(height: AppSpacing.x5),
                AppButton(
                  label: 'الجودة والشهادات',
                  variant: AppButtonVariant.outline,
                  expand: true,
                  onPressed: () => context.push(AppRoutes.quality),
                ),
                const SizedBox(height: AppSpacing.x2),
                AppButton(
                  label: 'تواصل معنا',
                  variant: AppButtonVariant.outline,
                  expand: true,
                  onPressed: () => context.push(AppRoutes.contact),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x2),
      child: Text(
        text,
        style: AppTypography.body.copyWith(
          color: palette.textSecondary,
          height: 1.9,
        ),
      ),
    );
  }
}

final class _Value extends StatelessWidget {
  const _Value({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: palette.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Icon(icon, size: 20, color: palette.primary),
          ),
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
