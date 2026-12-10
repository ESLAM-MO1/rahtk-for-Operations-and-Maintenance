import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/routing/app_routes.dart';
import '../../core/utils/links.dart';

final class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

final class _MoreScreenState extends State<MoreScreen> {
  late Future<Bootstrap> _future = SiteRepository.bootstrap();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      body: FutureBuilder<Bootstrap>(
        future: _future,
        builder: (BuildContext context, AsyncSnapshot<Bootstrap> snapshot) {
          final String whatsapp =
              snapshot.data?.whatsappNumber ?? '966500000000';
          return ListView(
            padding:
                const EdgeInsets.only(bottom: AppSpacing.x6) +
                bottomInset(context),
            children: <Widget>[
              const _BrandHeader(),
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
                    _MenuSection(
                      title: 'المتجر',
                      children: <Widget>[
                        _Link(
                          icon: Icons.storefront_outlined,
                          label: 'المتجر',
                          onTap: () => context.go(AppRoutes.shop),
                        ),
                        _Link(
                          icon: Icons.inventory_2_outlined,
                          label: 'الباقات',
                          onTap: () => context.go(AppRoutes.packages),
                        ),
                        _Link(
                          icon: Icons.search,
                          label: 'البحث في المنتجات',
                          onTap: () => context.push(AppRoutes.search),
                        ),
                        _Link(
                          icon: Icons.shopping_bag_outlined,
                          label: 'السلة',
                          onTap: () => context.push(AppRoutes.cart),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x6),
                    _MenuSection(
                      title: 'راحتك',
                      children: <Widget>[
                        _Link(
                          icon: Icons.info_outline,
                          label: 'من نحن',
                          onTap: () => context.push(AppRoutes.about),
                        ),
                        _Link(
                          icon: Icons.verified_outlined,
                          label: 'الجودة والشهادات',
                          onTap: () => context.push(AppRoutes.quality),
                        ),
                        _Link(
                          icon: Icons.description_outlined,
                          label: 'الملف التعريفي',
                          onTap: () => context.push(AppRoutes.profile),
                        ),
                        _Link(
                          icon: Icons.work_outline,
                          label: 'الوظائف',
                          onTap: () => context.push(AppRoutes.careers),
                        ),
                        _Link(
                          icon: Icons.school_outlined,
                          label: 'التدريب والتأهيل',
                          onTap: () => context.push(AppRoutes.training),
                        ),
                        _Link(
                          icon: Icons.handshake_outlined,
                          label: 'عروض الجملة',
                          onTap: () => context.push(AppRoutes.wholesale),
                        ),
                        _Link(
                          icon: Icons.volunteer_activism_outlined,
                          label: 'رشّح عميلاً',
                          onTap: () => context.push(AppRoutes.referral),
                        ),
                        _Link(
                          icon: Icons.help_outline,
                          label: 'الأسئلة الشائعة',
                          onTap: () => context.push(AppRoutes.faq),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x6),
                    _MenuSection(
                      title: 'حسابك والدعم',
                      children: <Widget>[
                        _Link(
                          icon: Icons.account_circle_outlined,
                          label: 'حسابي',
                          onTap: () => context.push(AppRoutes.account),
                        ),
                        _Link(
                          icon: Icons.forum_outlined,
                          label: 'دردشة الدعم',
                          onTap: () => context.push(AppRoutes.chat),
                        ),
                        _Link(
                          icon: Icons.receipt_long_outlined,
                          label: 'طلب عرض سعر',
                          onTap: () => context.push(AppRoutes.quote),
                        ),
                        _Link(
                          icon: Icons.support_agent_outlined,
                          label: 'تواصل معنا',
                          onTap: () => context.push(AppRoutes.contact),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x6),
                    AppButton(
                      label: 'تواصل واتساب',
                      icon: Icons.chat_bubble_outline,
                      size: AppButtonSize.large,
                      expand: true,
                      onPressed: () => Links.whatsapp(whatsapp),
                    ),
                  ],
                ),
              ),
              if (snapshot.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.x3),
                  child: StateMessage(
                    icon: Icons.cloud_off_outlined,
                    title: 'بعض البيانات لم تُحمّل',
                    body: 'حدّث الاتصال وأعد فتح الصفحة.',
                    actionLabel: 'إعادة المحاولة',
                    onAction: () => setState(
                      () => _future = SiteRepository.bootstrap(refresh: true),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

final class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      decoration: BoxDecoration(
        color: palette.primaryContainer,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.sheet),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.x4,
            AppSpacing.x4,
            AppSpacing.x4,
            AppSpacing.x6,
          ),
          child: Column(
            children: <Widget>[
              Text(
                'المزيد',
                style: AppTypography.titleLarge.copyWith(
                  color: palette.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              Container(
                padding: const EdgeInsets.all(AppSpacing.x3),
                decoration: BoxDecoration(
                  color: palette.primary,
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                ),
                child: Row(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      child: Image.asset(
                        'assets/brand/logo.png',
                        width: 56,
                        height: 56,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.x3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'راحتك للتشغيل والصيانة',
                            style: AppTypography.title.copyWith(
                              fontFamily: AppTypography.displayFamily,
                              color: palette.onPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.x1),
                          Text(
                            'نظافة تريحك.. وصيانة تريح بالك',
                            style: AppTypography.caption.copyWith(
                              color: palette.onPrimary.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.x1,
            bottom: AppSpacing.x2,
          ),
          child: Text(
            title,
            style: AppTypography.titleLarge.copyWith(
              fontSize: 18,
              color: palette.primary,
            ),
          ),
        ),
        _MenuGroup(children: children),
      ],
    );
  }
}

final class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Material(
      color: palette.surfaceRaised,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        side: BorderSide(color: palette.border),
      ),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < children.length; index++) ...<Widget>[
            if (index > 0) Divider(color: palette.border, height: 1),
            children[index],
          ],
        ],
      ),
    );
  }
}

final class _Link extends StatelessWidget {
  const _Link({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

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
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: palette.surfaceSunken,
                borderRadius: BorderRadius.circular(AppRadius.control),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: AppSize.iconMedium,
                color: palette.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.x3),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyLarge.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.chevron_left,
              size: AppSize.iconMedium,
              color: palette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
