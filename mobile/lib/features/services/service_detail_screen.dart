import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/section_header.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/routing/app_routes.dart';
import '../forms/lead_form.dart';
import 'service_content.dart';

final class ServiceDetailScreen extends StatelessWidget {
  const ServiceDetailScreen({required this.kind, super.key});

  final String kind;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final ServiceContent? service = findService(kind);
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(title: Text(service?.title ?? 'الخدمة')),
      body: service == null
          ? const StateMessage(
              icon: Icons.build_outlined,
              title: 'الخدمة غير موجودة',
              body: 'تصفح بقية خدمات التشغيل والصيانة.',
            )
          : ListView(
              padding:
                  const EdgeInsets.only(bottom: AppSpacing.x6) +
                  bottomInset(context),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.x4,
                    AppSpacing.x3,
                    AppSpacing.x4,
                    0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.x5),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: <Color>[
                          palette.primaryContainer,
                          palette.surface,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(
                              AppRadius.control,
                            ),
                          ),
                          child: Icon(
                            service.icon,
                            size: 24,
                            color: palette.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x3),
                        Text(
                          service.title,
                          style: AppTypography.headline.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x1),
                        Text(
                          service.tagline,
                          style: AppTypography.caption.copyWith(
                            color: palette.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x3),
                        Text(
                          service.intro,
                          style: AppTypography.body.copyWith(
                            color: palette.textSecondary,
                            height: 1.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SectionHeader(title: 'ما يشمله العقد'),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x4,
                  ),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        for (final String bullet in service.bullets)
                          CheckLine(title: bullet),
                        const SizedBox(height: AppSpacing.x1),
                        Text(
                          'القطاعات',
                          style: AppTypography.label.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x2),
                        Wrap(
                          spacing: AppSpacing.x2,
                          runSpacing: AppSpacing.x2,
                          children: <Widget>[
                            for (final String sector in service.sectors)
                              AppBadge(sector),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SectionHeader(
                  title: 'اطلب ${service.title}',
                  subtitle: 'عبّي البيانات وبنتواصل معك لتأكيد المعاينة.',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x4,
                  ),
                  child: AppCard(
                    child: LeadForm(
                      source: 'services:${service.slug}',
                      messageLabel: 'تفاصيل المكان',
                      messageHint:
                          'نوع المنشأة، المساحة، وعدد الزيارات المطلوبة',
                      submitLabel: 'إرسال الطلب',
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x4,
                  ),
                  child: AppButton(
                    label: 'اطلب عرض سعر',
                    icon: Icons.request_quote_outlined,
                    variant: AppButtonVariant.outline,
                    expand: true,
                    onPressed: () => context.push(AppRoutes.quote),
                  ),
                ),
              ],
            ),
    );
  }
}
