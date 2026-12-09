import 'package:flutter/material.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/utils/links.dart';
import '../forms/lead_form.dart';

final class CareersScreen extends StatefulWidget {
  const CareersScreen({super.key});

  @override
  State<CareersScreen> createState() => _CareersScreenState();
}

final class _CareersScreenState extends State<CareersScreen> {
  late final Future<Bootstrap> _future = SiteRepository.bootstrap();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(title: const Text('الوظائف والتوظيف')),
      body: FutureBuilder<Bootstrap>(
        future: _future,
        builder: (BuildContext context, AsyncSnapshot<Bootstrap> snapshot) {
          final Bootstrap? bootstrap = snapshot.data;
          final List<SiteJob> jobs = bootstrap?.jobs ?? const <SiteJob>[];
          final bool loading = snapshot.connectionState != ConnectionState.done;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
            children: <Widget>[
              Text(
                'الوظائف والتوظيف',
                style: AppTypography.headline.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                'قدّم سيرتك الذاتية وتعرّف على المطلوب والراتب قبل التقديم. نبلّغك بالقرار دون انتظار طويل.',
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              const CheckLine(
                title: 'إرسال السيرة الذاتية',
                text: 'أرفق ملفك من الاستمارة أدناه، واذكر أعمالك السابقة.',
              ),
              const CheckLine(
                title: 'مكالمة قصيرة',
                text: 'نتحدث نحو عشر دقائق عن خبرتك ونظام العمل المناسب.',
              ),
              const CheckLine(
                title: 'رد واضح',
                text: 'نُبلّغك بالقرار، ونحدد مقابلة الموقع إن لزم.',
              ),
              const SizedBox(height: AppSpacing.x2),
              if (loading)
                const LoadingView(label: 'نحمل الوظائف المتاحة')
              else if (jobs.isEmpty)
                const StateMessage(
                  icon: Icons.work_off_outlined,
                  title: 'لا توجد وظائف معلنة حالياً',
                  body:
                      'أرسل سيرتك الذاتية من الاستمارة وسنعاود التواصل معك عند توفر وظيفة.',
                )
              else
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: <Widget>[
                      for (final SiteJob job in jobs) _JobRow(job: job),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.x4),
              FormCard(
                title: 'استمارة التقديم',
                subtitle: 'أرسل بياناتك وسيرة أعمالك، ونتواصل معك.',
                child: LeadForm(
                  source: 'careers',
                  messageLabel: 'خبراتك وأعمالك السابقة',
                  messageHint:
                      'اذكر خبرتك، وأعمالك السابقة، والمنطقة المناسبة لك',
                  submitLabel: 'إرسال التقديم',
                  extraFieldLabel: 'الوظيفة المطلوبة',
                  extraOptions: jobs.isEmpty
                      ? const <String>['وظيفة عامة']
                      : jobs
                            .map((SiteJob job) => job.title)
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
                  text: 'مرحباً، أرغب بالاستفسار عن الوظائف المتاحة.',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

final class _JobRow extends StatefulWidget {
  const _JobRow({required this.job});

  final SiteJob job;

  @override
  State<_JobRow> createState() => _JobRowState();
}

final class _JobRowState extends State<_JobRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final SiteJob job = widget.job;
    return InkWell(
      onTap: () => setState(() => _open = !_open),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        job.title,
                        style: AppTypography.label.copyWith(
                          color: palette.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${job.department} • ${job.city} • ${job.type}',
                        style: AppTypography.micro.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                      Text(
                        'الراتب: ${job.salary}',
                        style: AppTypography.micro.copyWith(
                          color: palette.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _open ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                  color: palette.textSecondary,
                ),
              ],
            ),
            if (_open) ...<Widget>[
              const SizedBox(height: AppSpacing.x3),
              Text(
                job.description,
                style: AppTypography.caption.copyWith(
                  color: palette.textSecondary,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                'المطلوب: ${job.requirements}',
                style: AppTypography.caption.copyWith(
                  color: palette.textSecondary,
                  height: 1.8,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
