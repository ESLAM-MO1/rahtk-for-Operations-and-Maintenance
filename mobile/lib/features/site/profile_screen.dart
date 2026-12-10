import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/tokens.dart';
import '../../core/utils/links.dart';

final class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const String pdfUrl = 'https://rahatk.sa/rahtk-profile.pdf';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

final class _ProfileScreenState extends State<ProfileScreen> {
  bool _opening = false;

  Future<void> _openPdf() async {
    if (_opening) {
      return;
    }
    setState(() => _opening = true);
    bool opened = false;
    try {
      opened = await Links.open(
        ProfileScreen.pdfUrl,
      ).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      opened = false;
    }
    if (!mounted) {
      return;
    }
    setState(() => _opening = false);
    if (!opened) {
      showAppMessage(
        context,
        'تعذر فتح الملف — تأكد من تثبيت عارض PDF أو المتصفح',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(bottom: BorderSide(color: palette.border)),
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.x4),
          child: IconButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              }
            },
            tooltip: 'رجوع',
            icon: const Icon(Icons.arrow_forward),
            style: IconButton.styleFrom(
              backgroundColor: palette.surfaceRaised,
              foregroundColor: palette.textPrimary,
              side: BorderSide(color: palette.border),
              minimumSize: const Size(40, 40),
              maximumSize: const Size(40, 40),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
        title: Text(
          'الملف التعريفي',
          style: AppTypography.titleLarge.copyWith(
            fontSize: 18,
            color: palette.textPrimary,
          ),
        ),
        actions: const <Widget>[SizedBox(width: 64)],
      ),
      body: ListView(
        padding:
            const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              AppSpacing.x4,
              AppSpacing.x4,
              0,
            ) +
            bottomInset(context),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.x6),
            decoration: BoxDecoration(
              color: palette.surfaceRaised,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
              border: Border.all(
                color: palette.borderStrong.withValues(alpha: 0.6),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: palette.gold,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.description_outlined,
                        size: 28,
                        color: palette.onAccent,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x3,
                        vertical: AppSpacing.x1,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surfaceSunken,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: palette.border),
                      ),
                      child: Text(
                        'PDF · 4 MB',
                        style: AppTypography.micro.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.x4),
                Text(
                  'الملف التعريفي',
                  style: AppTypography.headline.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'منظومة راحتك لخدمات الأعمال — منظومة واحدة | علامة واحدة | وعد واحد: راحتك',
                  style: AppTypography.body.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x5),
                AppButton(
                  label: 'فتح ملف PDF',
                  busyLabel: 'جاري الفتح...',
                  icon: Icons.open_in_new,
                  expand: true,
                  size: AppButtonSize.large,
                  busy: _opening,
                  onPressed: _openPdf,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          Text(
            'ماذا يشمل الملف؟',
            style: AppTypography.titleLarge.copyWith(color: palette.primary),
          ),
          const SizedBox(height: AppSpacing.x3),
          Container(
            padding: const EdgeInsets.all(AppSpacing.x4),
            decoration: BoxDecoration(
              color: palette.surfaceSunken,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: palette.border),
            ),
            child: const Column(
              children: <Widget>[
                _IncludedRow(
                  icon: Icons.factory_outlined,
                  text: 'نبذة عن المصنع وخدمات التشغيل والصيانة.',
                ),
                SizedBox(height: AppSpacing.x3),
                _IncludedRow(
                  icon: Icons.verified_outlined,
                  text: 'تراخيص وشهادات الجودة.',
                ),
                SizedBox(height: AppSpacing.x3),
                _IncludedRow(
                  icon: Icons.inventory_2_outlined,
                  text: 'قوائم المنتجات والأسعار.',
                ),
                SizedBox(height: AppSpacing.x3),
                _IncludedRow(
                  icon: Icons.call_outlined,
                  text: 'معلومات التواصل الرسمية.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          Text(
            'حجم الملف حوالي 4MB، وقد يتأخر فتحه قليلاً على الاتصال البطيء. إذا لم يفتح، تأكد من وجود عارض PDF مثبت على الجهاز.',
            style: AppTypography.caption.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: AppSpacing.x6),
        ],
      ),
    );
  }
}

final class _IncludedRow extends StatelessWidget {
  const _IncludedRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: AppSize.iconMedium, color: palette.primary),
        const SizedBox(width: AppSpacing.x3),
        Expanded(
          child: Text(
            text,
            style: AppTypography.body.copyWith(color: palette.textPrimary),
          ),
        ),
      ],
    );
  }
}
