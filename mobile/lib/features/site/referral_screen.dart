import 'package:flutter/material.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/utils/links.dart';
import '../forms/lead_form.dart';

const List<String> _steps = <String>[
  'عبّئ بياناتك وبيانات من ترشحهم.',
  'نتواصل معهم مباشرة لعرض خدماتنا.',
  'تبدأ التعامل معنا بخصم خاص على أول عقد.',
];

final class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    const String shareText =
        'خدمات راحتك للتشغيل والصيانة — نظافة وصيانة احترافية. رشح عميلاً واستفد من خصم أول عقد.';
    const String shareUrl = 'https://rahatk.sa/referral';
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(
        centerTitle: true,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.x4),
          child: Center(
            child: Material(
              color: palette.surfaceRaised,
              clipBehavior: Clip.antiAlias,
              shape: CircleBorder(side: BorderSide(color: palette.border)),
              child: InkWell(
                onTap: () => Navigator.of(context).maybePop(),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.arrow_back,
                    size: AppSize.iconMedium,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
        actions: const <Widget>[SizedBox(width: 56)],
        title: Text(
          'رشّح عميلاً',
          style: AppTypography.titleLarge.copyWith(
            fontSize: 18,
            color: palette.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: palette.border),
        ),
      ),
      body: ListView(
        padding:
            const EdgeInsets.only(bottom: AppSpacing.x6) + bottomInset(context),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x4,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'رشّح عميلاً — واربح معاً',
                  style: AppTypography.headline.copyWith(
                    color: palette.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  'تعرف شخصاً يحتاج خدمات نظافة أو صيانة؟ رشّحه من هنا من جوالك، ونتواصل معه مباشرة لعرض خدماتنا. عميلك يحصل على عرض مميز، وأنت تستفيد من خصم على أول عقد لك.',
                  style: AppTypography.body.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppButton(
                        label: 'شارك واتساب',
                        icon: Icons.chat_bubble_outline,
                        size: AppButtonSize.small,
                        onPressed: () async {
                          final Bootstrap bootstrap =
                              await SiteRepository.bootstrap();
                          if (!context.mounted) return;
                          await Links.whatsapp(
                            bootstrap.whatsappNumber,
                            text: '$shareText $shareUrl',
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.x2),
                    Expanded(
                      child: AppButton(
                        label: 'شارك بالبريد',
                        icon: Icons.mail_outline,
                        size: AppButtonSize.small,
                        variant: AppButtonVariant.outline,
                        onPressed: () async {
                          final Bootstrap bootstrap =
                              await SiteRepository.bootstrap();
                          if (!context.mounted) return;
                          await Links.mail(
                            '${bootstrap.contact.email}?subject=${Uri.encodeComponent('ترشيح عميل — راحتك')}&body=${Uri.encodeComponent('$shareText $shareUrl')}',
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Material(
              color: palette.surfaceSunken,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sheet),
                side: BorderSide(color: palette.border),
              ),
              child: Column(
                children: <Widget>[
                  for (
                    int index = 0;
                    index < _steps.length;
                    index++
                  ) ...<Widget>[
                    if (index > 0) Divider(color: palette.border, height: 1),
                    _StepRow(step: index + 1, text: _steps[index]),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FormCard(
              title: 'استمارة الترشيح',
              subtitle: 'بياناتك وبيانات العميل الذي ترشحه.',
              child: LeadForm(
                source: 'referral',
                messageLabel: 'بيانات العميل المرشّح',
                messageHint: 'اسم العميل وجواله ونوع منشأته أو خدمته المطلوبة',
                submitLabel: 'إرسال الترشيح',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.text});

  final int step;
  final String text;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.x3),
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: palette.accent,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$step',
              style: AppTypography.label.copyWith(
                color: palette.onAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body.copyWith(color: palette.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
