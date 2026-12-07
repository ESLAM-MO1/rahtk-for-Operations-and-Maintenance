import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/routing/app_router.dart';
import 'data.dart';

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
    return FScaffold(
      header: FHeader(
        title: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.control),
              child: Image.network(
                SiteData.logo,
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.storefront_outlined),
              ),
            ),
            const SizedBox(width: AppSpacing.x3),
            Expanded(
              child: Text(
                title,
                style: AppTypography.title,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        suffixes: <Widget>[
          FHeaderAction(
            icon: const Icon(Icons.chat_bubble_outline),
            onPress: () => context.push(AppRoutes.chat),
          ),
        ],
      ),
      footer: GNav(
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
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x4,
          vertical: AppSpacing.x3,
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
      child: child,
    );
  }
}
