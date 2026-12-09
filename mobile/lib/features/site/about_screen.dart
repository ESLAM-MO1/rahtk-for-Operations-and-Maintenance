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
          Text(
            'من نحن',
            style: AppTypography.headline.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w300,
              color: palette.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          const _Paragraph(
            'راحتك للتشغيل والصيانة: مصنع منظفات سعودي وشركة تشغيل وصيانة في الرياض. صناعة واحدة وتشغيل واحد تحت علامة واحدة، حتى يصلك المنتج بسعر المصنع والخدمة بعقد واضح.',
          ),
          const _Paragraph(
            'نخدم البيوت والمدارس والمساجد والفنادق والشركات: منظفات بمواصفات معتمدة، وفرق تشغيل وصيانة بمشرف مسؤول، وفواتير ضريبية وتتبّع لكل دفعة إنتاج.',
          ),
          const SizedBox(height: AppSpacing.x4),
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
          const SizedBox(height: AppSpacing.x5),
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
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.soft,
      ),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const BrandImage('factory-banner.webp'),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: <Color>[
                    palette.surface.withValues(alpha: 0.95),
                    palette.surface.withValues(alpha: 0.35),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: AppSpacing.x5,
              end: AppSpacing.x5,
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
      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x4,
        vertical: AppSpacing.x3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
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
                const SizedBox(height: 2),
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
