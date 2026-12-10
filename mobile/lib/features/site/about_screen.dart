import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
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
            const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x6,
            ) +
            bottomInset(context),
        children: <Widget>[
          const _Banner(),
          const SizedBox(height: AppSpacing.x6),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                const _Value(
                  icon: Icons.factory_outlined,
                  title: 'مصنع راحتك',
                  text:
                      'إنتاج الصابون والمطهرات ومنظفات المنزل والصناعة، بجودة ثابتة وتتبّع للدفعات.',
                ),
                Divider(height: 1, color: palette.border),
                const _Value(
                  icon: Icons.groups_outlined,
                  title: 'تشغيل وصيانة',
                  text:
                      'عمالة نظافة مدرّبة وفريق صيانة يغطي سباكة وكهرباء وتكييف، بعقود شهرية وسنوية.',
                ),
                Divider(height: 1, color: palette.border),
                const _Value(
                  icon: Icons.verified_outlined,
                  title: 'علامة واحدة',
                  text: 'منظومة واحدة، علامة واحدة، وعد واحد: راحتك.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          AppButton(
            label: 'الجودة والشهادات',
            variant: AppButtonVariant.outline,
            expand: true,
            onPressed: () => context.push(AppRoutes.quality),
          ),
          const SizedBox(height: AppSpacing.x3),
          AppButton(
            label: 'تواصل معنا',
            size: AppButtonSize.large,
            expand: true,
            onPressed: () => context.push(AppRoutes.contact),
          ),
        ],
      ),
    );
  }
}

final class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return AppCard(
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
              child: BrandImage('factory-banner.webp'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'صناعة سعودية',
                  style: AppTypography.label.copyWith(
                    fontSize: 12,
                    color: palette.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'راحتك للتشغيل والصيانة',
                  style: AppTypography.headline.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                const _Paragraph(
                  'راحتك للتشغيل والصيانة: مصنع منظفات سعودي وشركة تشغيل وصيانة في الرياض. صناعة واحدة وتشغيل واحد تحت علامة واحدة، حتى يصلك المنتج بسعر المصنع والخدمة بعقد واضح.',
                ),
                const _Paragraph(
                  'نخدم البيوت والمدارس والمساجد والفنادق والشركات: منظفات بمواصفات معتمدة، وفرق تشغيل وصيانة بمشرف مسؤول، وفواتير ضريبية وتتبّع لكل دفعة إنتاج.',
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
      padding: const EdgeInsets.only(top: AppSpacing.x2),
      child: Text(
        text,
        style: AppTypography.body.copyWith(
          color: palette.textSecondary,
          height: 1.7,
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
