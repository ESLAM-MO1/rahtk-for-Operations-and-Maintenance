import 'package:flutter/material.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/section_header.dart';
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
          return ListView(
            padding:
                const EdgeInsets.only(bottom: AppSpacing.x6) +
                bottomInset(context),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x4,
                  AppSpacing.x4,
                  AppSpacing.x4,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'تواصل معنا',
                      style: AppTypography.headline.copyWith(
                        fontWeight: FontWeight.w300,
                        color: palette.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      'عندك سؤال عن منتج أو خدمة؟ فريقنا يرد على الجوال والواتساب في ساعات العمل، أو اكتب لنا هنا ونتواصل معك.',
                      style: AppTypography.body.copyWith(
                        color: palette.textSecondary,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: <Widget>[
                      _ContactRow(
                        icon: Icons.phone_outlined,
                        title: 'الهاتف',
                        value: '0555555555',
                        onTap: () => Links.phone('0555555555'),
                      ),
                      Divider(
                        height: 1,
                        indent: AppSpacing.x4,
                        endIndent: AppSpacing.x4,
                        color: palette.border,
                      ),
                      _ContactRow(
                        icon: Icons.chat_bubble_outline,
                        title: 'واتساب',
                        value: 'تواصل فوري',
                        onTap: () => Links.whatsapp(whatsapp),
                      ),
                      Divider(
                        height: 1,
                        indent: AppSpacing.x4,
                        endIndent: AppSpacing.x4,
                        color: palette.border,
                      ),
                      _ContactRow(
                        icon: Icons.mail_outline,
                        title: 'البريد',
                        value: 'info@rahtk.sa',
                        onTap: () => Links.mail('info@rahtk.sa'),
                      ),
                      Divider(
                        height: 1,
                        indent: AppSpacing.x4,
                        endIndent: AppSpacing.x4,
                        color: palette.border,
                      ),
                      const _ContactRow(
                        icon: Icons.place_outlined,
                        title: 'الموقع',
                        value: 'الرياض، السعودية',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.x3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
                child: AppBand(
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.schedule, size: 18, color: palette.primary),
                      const SizedBox(width: AppSpacing.x2),
                      Expanded(
                        child: Text(
                          'ساعات العمل: من 9 صباحاً إلى 6 مساءً، السبت إلى الخميس.',
                          style: AppTypography.caption.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SectionHeader(
                title: 'أرسل رسالة',
                subtitle: 'نرد على الرسائل خلال ساعات العمل.',
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
                child: AppCard(
                  child: LeadForm(
                    source: 'contact',
                    messageLabel: 'رسالتك',
                    messageHint: 'اكتب سؤالك أو طلبك هنا',
                    submitLabel: 'إرسال',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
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
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x4,
          vertical: AppSpacing.x3 + 2,
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: palette.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.control),
              ),
              child: Icon(icon, size: 18, color: palette.primary),
            ),
            const SizedBox(width: AppSpacing.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTypography.micro.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: AppTypography.body.copyWith(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_left, size: 18, color: palette.textDisabled),
          ],
        ),
      ),
    );
  }
}
