import 'package:flutter/material.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/section_header.dart';
import '../../core/design_system/tokens.dart';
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
      appBar: AppBar(title: const Text('رشّح عميلاً')),
      body: ListView(
        padding:
            const EdgeInsets.only(top: AppSpacing.x2) + bottomInset(context),
        children: <Widget>[
          const SectionHeader(
            title: 'رشّح عميلاً — واربح معاً',
            subtitle:
                'تعرف شخصاً يحتاج خدمات نظافة أو صيانة؟ رشّحه من هنا من جوالك، ونتواصل معه مباشرة لعرض خدماتنا. عميلك يحصل على عرض مميز، وأنت تستفيد من خصم على أول عقد لك.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    label: 'شارك واتساب',
                    icon: Icons.chat_bubble_outline,
                    size: AppButtonSize.small,
                    onPressed: () =>
                        Links.whatsapp('', text: '$shareText $shareUrl'),
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: AppButton(
                    label: 'شارك بالبريد',
                    icon: Icons.mail_outline,
                    size: AppButtonSize.small,
                    variant: AppButtonVariant.outline,
                    onPressed: () => Links.mail(
                      'info@rahtk.sa?subject=${Uri.encodeComponent('ترشيح عميل — راحتك')}&body=${Uri.encodeComponent('$shareText $shareUrl')}',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: AppCard(
              padding: EdgeInsets.zero,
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
          const SizedBox(height: AppSpacing.x5),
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x4,
        vertical: AppSpacing.x3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: palette.primaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$step',
              style: AppTypography.caption.copyWith(
                color: palette.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body.copyWith(
                color: palette.textSecondary,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
