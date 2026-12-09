import 'package:flutter/material.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/utils/links.dart';
import '../forms/lead_form.dart';

final class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

final class _TrainingScreenState extends State<TrainingScreen> {
  late final Future<Bootstrap> _future = SiteRepository.bootstrap();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(title: const Text('التدريب والتأهيل')),
      body: FutureBuilder<Bootstrap>(
        future: _future,
        builder: (BuildContext context, AsyncSnapshot<Bootstrap> snapshot) {
          final Bootstrap? bootstrap = snapshot.data;
          final List<SiteCourse> courses =
              bootstrap?.courses ?? const <SiteCourse>[];
          final bool loading = snapshot.connectionState != ConnectionState.done;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
            children: <Widget>[
              Text(
                'التدريب والتأهيل',
                style: AppTypography.headline.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                'دورات راحتك العملية في النظافة والصيانة والسلامة وإدارة الفرق — شرح موجز وتطبيق هو الأساس.',
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              if (loading)
                const LoadingView(label: 'نحمل الدورات')
              else if (courses.isEmpty)
                const StateMessage(
                  icon: Icons.school_outlined,
                  title: 'لا توجد دورات معلنة حالياً',
                  body:
                      'سجّل اهتمامك من الاستمارة ونبلغك عند إطلاق الدورة القادمة.',
                )
              else
                Column(
                  children: <Widget>[
                    for (final SiteCourse course in courses)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.x3),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      course.title,
                                      style: AppTypography.label.copyWith(
                                        color: palette.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  AppBadge(course.category),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.x2),
                              Text(
                                course.description,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption.copyWith(
                                  color: palette.textSecondary,
                                  height: 1.8,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.x2),
                              Wrap(
                                spacing: AppSpacing.x4,
                                runSpacing: AppSpacing.x1,
                                children: <Widget>[
                                  _Meta(
                                    icon: Icons.schedule,
                                    text: course.duration,
                                  ),
                                  _Meta(
                                    icon: Icons.online_prediction,
                                    text: course.mode,
                                  ),
                                  _Meta(
                                    icon: Icons.place_outlined,
                                    text: course.venue,
                                  ),
                                  _Meta(
                                    icon: Icons.payments_outlined,
                                    text: course.price,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: AppSpacing.x2),
              FormCard(
                title: 'سجّل اهتمامك',
                subtitle: 'نؤكد لك الموعد والمكان قبل الحضور.',
                child: LeadForm(
                  source: 'training',
                  messageLabel: 'تفاصيل التسجيل',
                  messageHint: 'اختصاصك الحالي أو ما تحب تعلمه',
                  submitLabel: 'إرسال التسجيل',
                  extraFieldLabel: 'الدورة المطلوبة',
                  extraOptions: courses.isEmpty
                      ? const <String>['دورة عامة']
                      : courses
                            .map((SiteCourse course) => course.title)
                            .toList(growable: false),
                ),
              ),
              const SizedBox(height: AppSpacing.x3),
              AppButton(
                label: 'استفسار واتساب',
                icon: Icons.chat_bubble_outline,
                variant: AppButtonVariant.outline,
                expand: true,
                onPressed: () => Links.whatsapp(
                  '966500000000',
                  text: 'مرحباً، أرغب بالاستفسار عن دورات التدريب.',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

final class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13, color: palette.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTypography.micro.copyWith(color: palette.textSecondary),
        ),
      ],
    );
  }
}
