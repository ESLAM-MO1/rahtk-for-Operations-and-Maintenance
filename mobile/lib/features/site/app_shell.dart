import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:go_router/go_router.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/routing/app_router.dart';
import 'data.dart';
import 'ui.dart';

final class SiteShell extends StatelessWidget {
  const SiteShell({
    required this.tab,
    required this.title,
    required this.child,
    super.key,
  });

  final int tab;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceSunken,
      appBar: GFAppBar(
        backgroundColor: AppColors.primaryDeep,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: <Widget>[
            GFAvatar(
              size: 34,
              shape: GFAvatarShape.square,
              borderRadius: BorderRadius.circular(AppRadius.control),
              backgroundColor: AppColors.surfaceRaised,
              child: rahtkImage(
                SiteData.logo,
                height: 26,
                width: 26,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: AppSpacing.x3),
            Expanded(
              child: GFTypography(
                text: title,
                type: GFTypographyType.typo5,
                showDivider: false,
                textColor: AppColors.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          GFIconButton(
            icon: const Icon(
              Icons.chat_bubble_outline,
              color: AppColors.onPrimary,
              size: 20,
            ),
            type: GFButtonType.transparent,
            onPressed: () => context.push(AppRoutes.chat),
          ),
          const SizedBox(width: AppSpacing.x2),
        ],
      ),
      bottomNavigationBar: GNav(
        selectedIndex: tab,
        onTabChange: (int index) {
          switch (index) {
            case 0:
              context.go(AppRoutes.home);
            case 1:
              context.go(AppRoutes.services);
            case 2:
              context.go(AppRoutes.shop);
            case 3:
              context.go(AppRoutes.more);
          }
        },
        gap: AppSpacing.x2,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.x4,
          AppSpacing.x3,
          AppSpacing.x4,
          AppSpacing.x8,
        ),
        color: AppColors.textSecondary,
        activeColor: AppColors.primary,
        tabBackgroundColor: AppColors.primaryContainer,
        tabBorderRadius: AppRadius.container,
        backgroundColor: AppColors.surfaceRaised,
        tabs: const <GButton>[
          GButton(icon: Icons.home_outlined, text: Strings.navHome),
          GButton(icon: Icons.build_outlined, text: Strings.navServices),
          GButton(icon: Icons.shopping_bag_outlined, text: Strings.store),
          GButton(icon: Icons.grid_view_outlined, text: Strings.more),
        ],
      ),
      body: SafeArea(top: false, child: child),
    );
  }
}
