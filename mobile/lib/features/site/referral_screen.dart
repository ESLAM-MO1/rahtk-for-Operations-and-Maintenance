import 'package:flutter/material.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/tokens.dart';
import '../../core/utils/links.dart';
import '../forms/lead_form.dart';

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
        padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
        children: <Widget>[
          Text(
            'رشّح عميلاً — واربح معاً',
            style: AppTypography.headline.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.x2),
          Text(
            'تعرف شخصاً يحتاج خدمات نظافة أو صيانة؟ رشّحه من هنا من جوالك، ونتواصل معه مباشرة لعرض خدماتنا. عميلك يحصل على عرض مميز، وأنت تستفيد من خصم على أول عقد لك.',
            style: AppTypography.body.copyWith(
              color: palette.textSecondary,
              height: 1.8,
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
          const SizedBox(height: AppSpacing.x4),
          const Row(
            children: <Widget>[
              Expanded(
                child: _StepCard(
                  step: 1,
                  text: 'عبّئ بياناتك وبيانات من ترشحهم.',
                ),
              ),
              SizedBox(width: AppSpacing.x2),
              Expanded(
                child: _StepCard(
                  step: 2,
                  text: 'نتواصل معهم مباشرة لعرض خدماتنا.',
                ),
              ),
              SizedBox(width: AppSpacing.x2),
              Expanded(
                child: _StepCard(
                  step: 3,
                  text: 'تبدأ التعامل معنا بخصم خاص على أول عقد.',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x4),
          const FormCard(
            title: 'استمارة الترشيح',
            subtitle: 'بياناتك وبيانات العميل الذي ترشحه.',
            child: LeadForm(
              source: 'referral',
              messageLabel: 'بيانات العميل المرشّح',
              messageHint: 'اسم العميل وجواله ونوع منشأته أو خدمته المطلوبة',
              submitLabel: 'إرسال الترشيح',
            ),
          ),
        ],
      ),
    );
  }
}

final class _StepCard extends StatelessWidget {
  const _StepCard({required this.step, required this.text});

  final int step;
  final String text;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.x3),
      child: Column(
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
          const SizedBox(height: AppSpacing.x2),
          Text(
            text,
            style: AppTypography.micro.copyWith(
              color: palette.textSecondary,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}
