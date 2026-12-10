import 'package:flutter/material.dart';

import '../../core/data/site_repository.dart';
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
            padding:
                const EdgeInsets.fromLTRB(
                  AppSpacing.x4,
                  AppSpacing.x4,
                  AppSpacing.x4,
                  AppSpacing.x6,
                ) +
                bottomInset(context),
            children: <Widget>[
              Text(
                'الوظائف والتوظيف',
                style: AppTypography.headline.copyWith(color: palette.primary),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                'قدّم سيرتك الذاتية وتعرّف على المطلوب والراتب قبل التقديم. نبلّغك بالقرار دون انتظار طويل.',
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: AppSpacing.x6),
              AppBand(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    const _Step(
                      icon: Icons.description_outlined,
                      title: 'إرسال السيرة الذاتية',
                      text:
                          'أرفق ملفك من الاستمارة أدناه، واذكر أعمالك السابقة.',
                    ),
                    Divider(height: 1, color: palette.border),
                    const _Step(
                      icon: Icons.call_outlined,
                      title: 'مكالمة قصيرة',
                      text: 'نتحدث نحو عشر دقائق عن خبرتك ونظام العمل المناسب.',
                    ),
                    Divider(height: 1, color: palette.border),
                    const _Step(
                      icon: Icons.mark_email_read_outlined,
                      title: 'رد واضح',
                      text: 'نُبلّغك بالقرار، ونحدد مقابلة الموقع إن لزم.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x6),
              if (loading)
                const LoadingView(label: 'نحمل الوظائف المتاحة')
              else if (jobs.isEmpty)
                const StateMessage(
                  icon: Icons.work_off_outlined,
                  title: 'لا توجد وظائف معلنة حالياً',
                  body:
                      'أرسل سيرتك الذاتية من الاستمارة وسنعاود التواصل معك عند توفر وظيفة.',
                )
              else ...<Widget>[
                Text(
                  'الوظائف المتاحة',
                  style: AppTypography.titleLarge.copyWith(
                    fontSize: 18,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: <Widget>[
                      for (final (int index, SiteJob job)
                          in jobs.indexed) ...<Widget>[
                        if (index > 0)
                          Divider(height: 1, color: palette.border),
                        _JobRow(job: job),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.x6),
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
              _LinkRow(
                icon: Icons.chat_bubble_outline,
                label: 'استفسار واتساب',
                onTap: () => Links.whatsapp(
                  bootstrap?.whatsappNumber ?? '',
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

final class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.title, required this.text});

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
            width: AppSpacing.x10,
            height: AppSpacing.x10,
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
        padding: const EdgeInsets.all(AppSpacing.x3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: AppSpacing.x10,
                  height: AppSpacing.x10,
                  decoration: BoxDecoration(
                    color: palette.surfaceSunken,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  child: Icon(
                    Icons.work_outline,
                    size: AppSize.iconMedium,
                    color: palette.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.x3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        job.title,
                        style: AppTypography.title.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x1),
                      Text(
                        '${job.department} • ${job.city} • ${job.type}',
                        style: AppTypography.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x1),
                      Text(
                        'الراتب: ${job.salary}',
                        style: AppTypography.label.copyWith(
                          fontSize: 12,
                          color: palette.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _open ? Icons.expand_less : Icons.expand_more,
                  size: AppSize.iconMedium,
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
                  height: 1.7,
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                'المطلوب: ${job.requirements}',
                style: AppTypography.caption.copyWith(
                  color: palette.textSecondary,
                  height: 1.7,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x4,
          vertical: AppSpacing.x3 + 2,
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: AppSize.iconMedium, color: palette.primary),
            const SizedBox(width: AppSpacing.x3),
            Expanded(
              child: Text(
                label,
                style: AppTypography.body.copyWith(color: palette.textPrimary),
              ),
            ),
            Icon(Icons.chevron_left, size: 18, color: palette.textDisabled),
          ],
        ),
      ),
    );
  }
}
