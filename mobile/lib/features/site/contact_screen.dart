import 'package:flutter/material.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/utils/links.dart';
import '../forms/lead_form.dart';

final class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(title: const Text('تواصل معنا')),
      body: FutureBuilder<Bootstrap>(
        future: SiteRepository.bootstrap(),
        builder: (BuildContext context, AsyncSnapshot<Bootstrap> snapshot) {
          final String whatsapp =
              snapshot.data?.whatsappNumber ?? '966500000000';
          final SiteContact contact =
              snapshot.data?.contact ??
              const SiteContact(
                whatsapp: '',
                phone: '',
                email: '',
                address: '',
              );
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
                'خدمة العملاء',
                style: AppTypography.label.copyWith(
                  fontSize: 12,
                  color: palette.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                'تواصل معنا',
                style: AppTypography.headline.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                'عندك سؤال عن منتج أو خدمة؟ فريقنا يرد على الجوال والواتساب في ساعات العمل، أو اكتب لنا هنا ونتواصل معك.',
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: AppSpacing.x6),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    _ContactRow(
                      icon: Icons.phone_outlined,
                      title: 'الهاتف',
                      value: contact.phone,
                      onTap: () => Links.phone(contact.phone),
                    ),
                    Divider(height: 1, color: palette.border),
                    _ContactRow(
                      icon: Icons.chat_bubble_outline,
                      title: 'واتساب',
                      value: 'تواصل فوري',
                      onTap: () => Links.whatsapp(whatsapp),
                    ),
                    Divider(height: 1, color: palette.border),
                    _ContactRow(
                      icon: Icons.mail_outline,
                      title: 'البريد',
                      value: contact.email,
                      onTap: () => Links.mail(contact.email),
                    ),
                    Divider(height: 1, color: palette.border),
                    _ContactRow(
                      icon: Icons.place_outlined,
                      title: 'الموقع',
                      value: contact.address,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              AppBand(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.x4,
                  vertical: AppSpacing.x3,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.schedule,
                      size: AppSize.iconMedium,
                      color: palette.primary,
                    ),
                    const SizedBox(width: AppSpacing.x3),
                    Expanded(
                      child: Text(
                        'ساعات العمل: من 9 صباحاً إلى 6 مساءً، السبت إلى الخميس.',
                        style: AppTypography.body.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x6),
              const FormCard(
                title: 'أرسل رسالة',
                subtitle: 'نرد على الرسائل خلال ساعات العمل.',
                child: LeadForm(
                  source: 'contact',
                  messageLabel: 'رسالتك',
                  messageHint: 'اكتب سؤالك أو طلبك هنا',
                  submitLabel: 'إرسال',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

final class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x3),
        child: Row(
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
                    style: AppTypography.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: AppTypography.title.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_left, size: 18, color: palette.textSecondary),
          ],
        ),
      ),
    );
  }
}
