import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens.dart';

final class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surfaceSunken,
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: palette.surfaceRaised,
          border: Border(top: BorderSide(color: palette.border)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (int index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          height: AppSize.navbarHeight,
          indicatorColor: palette.primaryContainer,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          labelTextStyle: WidgetStatePropertyAll<TextStyle>(
            AppTypography.micro.copyWith(color: palette.textSecondary),
          ),
          destinations: <NavigationDestination>[
            _destination(
              palette,
              Icons.home_outlined,
              Icons.home_rounded,
              'الرئيسية',
            ),
            _destination(
              palette,
              Icons.storefront_outlined,
              Icons.storefront,
              'المتجر',
            ),
            _destination(
              palette,
              Icons.inventory_2_outlined,
              Icons.inventory_2,
              'الباقات',
            ),
            _destination(
              palette,
              Icons.grid_view_outlined,
              Icons.grid_view_rounded,
              'المزيد',
            ),
          ],
        ),
      ),
    );
  }

  NavigationDestination _destination(
    RahtkPalette palette,
    IconData icon,
    IconData activeIcon,
    String label,
  ) {
    return NavigationDestination(
      icon: Icon(icon, color: palette.textSecondary),
      selectedIcon: Icon(activeIcon, color: palette.primary),
      label: label,
    );
  }
}
