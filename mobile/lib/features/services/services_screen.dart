import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/components/section_header.dart';
import '../../core/design_system/tokens.dart';
import '../../core/routing/app_routes.dart';
import '../forms/lead_form.dart';
import 'service_content.dart';

final class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(title: const Text('التشغيل والصيانة')),
      body: ListView(
        padding:
            const EdgeInsets.only(bottom: AppSpacing.x6) + bottomInset(context),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              AppSpacing.x3,
              AppSpacing.x4,
              0,
            ),
            child: AppCard(
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: Stack(
                  children: <Widget>[
                    const AspectRatio(
                      aspectRatio: 16 / 11,
                      child: BrandImage('services-banner.webp'),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.centerStart,
                            end: AlignmentDirectional.centerEnd,
                            colors: <Color>[
                              palette.surface.withValues(alpha: 0.96),
                              palette.surface.withValues(alpha: 0.55),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.x5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'فريق داخلي، ليس وسيطاً',
                            style: AppTypography.micro.copyWith(
                              color: palette.primary,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.x2),
                          Text(
                            'تشغيل وصيانة تريح بالك',
                            style: AppTypography.headline.copyWith(
                              fontSize: 26,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.x3),
                          Text(
                            'عمال نظافة وصيانة بعقود واضحة، ومشرف واحد مسؤول عن منشأتك. نغطي الرياض والمنطقة الوسطى، ونخدم المدارس والمساجد والفنادق والشركات.',
                            style: AppTypography.body.copyWith(
                              color: palette.textSecondary,
                              height: 1.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SectionHeader(
            title: 'خدماتنا',
            subtitle: 'فريق واحد لكل احتياجات منشأتك',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Column(
              children: <Widget>[
                for (final ServiceContent service in servicePages)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.x3),
                    child: AppCard(
                      onTap: () =>
                          context.push(AppRoutes.service(service.slug)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: palette.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.control,
                                  ),
                                ),
                                child: Icon(
                                  service.icon,
                                  size: 22,
                                  color: palette.primary,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.x3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      service.title,
                                      style: AppTypography.title.copyWith(
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      service.tagline,
                                      style: AppTypography.micro.copyWith(
                                        color: palette.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_left,
                                size: 18,
                                color: palette.textDisabled,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.x3),
                          Text(
                            service.intro,
                            style: AppTypography.caption.copyWith(
                              color: palette.textSecondary,
                              height: 1.9,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.x3),
                          Wrap(
                            spacing: AppSpacing.x2,
                            runSpacing: AppSpacing.x2,
                            children: <Widget>[
                              for (final String sector in service.sectors)
                                AppBadge(sector),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.x4),
                          AppButton(
                            label: 'تفاصيل الخدمة',
                            size: AppButtonSize.small,
                            variant: AppButtonVariant.outline,
                            onPressed: () =>
                                context.push(AppRoutes.service(service.slug)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SectionHeader(
            title: 'كيف نبدأ؟',
            subtitle: 'أربع خطوات من المعاينة إلى المتابعة',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CheckLine(
                    title: 'معاينة مجانية',
                    text: 'نزور المكان ونحدد الاحتياج والمساحات.',
                  ),
                  CheckLine(
                    title: 'عرض سعر مكتوب',
                    text: 'تفصيل العمالة والمواد والمدة والسعر.',
                  ),
                  CheckLine(
                    title: 'بدء التشغيل',
                    text: 'فريق ومشرف وخطة عمل واضحة.',
                  ),
                  CheckLine(
                    title: 'متابعة شهرية',
                    text: 'تقرير واجتماع مراجعة مع المسؤول.',
                  ),
                ],
              ),
            ),
          ),
          const SectionHeader(
            title: 'اطلب خدمة',
            subtitle: 'عبّي البيانات وبنتواصل معك لتأكيد المعاينة.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: AppCard(
              child: LeadForm(
                source: 'services',
                messageLabel: 'تفاصيل المكان والخدمة',
                messageHint: 'نوع المنشأة، المساحة، عدد الأدوار، وأي ملاحظات',
                submitLabel: 'إرسال الطلب',
                extraFieldLabel: 'الخدمة المطلوبة',
                extraOptions: servicePages
                    .map((ServiceContent item) => item.title)
                    .toList(growable: false),
              ),
            ),
          ),
          const SectionHeader(
            title: 'قطاعات نخدمها',
            subtitle: 'عقود مصممة لحجم كل منشأة',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: AppCard(
              child: Column(
                children: <Widget>[
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.x2,
                    runSpacing: AppSpacing.x2,
                    children: <Widget>[
                      for (final String sector in <String>[
                        'مدارس',
                        'مستشفيات',
                        'مساجد',
                        'فنادق',
                        'مطاعم',
                        'شركات',
                        'منازل',
                      ])
                        AppBadge(sector),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x5),
                  AppButton(
                    label: 'اطلب عرض سعر لمنشأتك',
                    icon: Icons.apartment,
                    size: AppButtonSize.large,
                    expand: true,
                    onPressed: () => context.push(AppRoutes.quote),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x4),
        ],
      ),
    );
  }
}
