import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

import '../../../core/design_system/components/section_header.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/localization/strings.dart';
import '../../../core/routing/app_router.dart';
import '../../wallet/presentation/wallet_balance_card.dart';

final class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

final class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  static const List<({IconData icon, String label})> services =
      <({IconData icon, String label})>[
        (icon: Icons.receipt_long_outlined, label: Strings.labelInvoicing),
        (icon: Icons.local_shipping_outlined, label: Strings.labelShipping),
        (icon: Icons.work_outline, label: Strings.labelFreelance),
        (icon: Icons.gavel_outlined, label: Strings.labelAuctions),
        (icon: Icons.delivery_dining_outlined, label: Strings.labelDelivery),
      ];

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader(
        title: const Text(Strings.appName),
        suffixes: <Widget>[
          FHeaderAction(
            icon: const Icon(Icons.support_agent_outlined),
            onPress: () => context.push(AppRoutes.chat),
          ),
          FHeaderAction(
            icon: const Icon(Icons.notifications_none),
            onPress: () {},
          ),
        ],
      ),
      footer: GNav(
        selectedIndex: _navIndex,
        onTabChange: (int index) {
          setState(() => _navIndex = index);
          if (index == 1) {
            context.go(AppRoutes.services);
          }
          if (index == 2) {
            context.go(AppRoutes.chat);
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
          GButton(icon: Icons.apps_outlined, text: Strings.navServices),
          GButton(icon: Icons.chat_bubble_outline, text: Strings.navChat),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x8),
        children: <Widget>[
          const _HeroCard(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: WalletBalanceCard(),
          ),
          SectionHeader(
            title: Strings.ourServices,
            actionLabel: Strings.viewAll,
            onAction: () => context.push(AppRoutes.services),
          ),
          const _ServiceList(),
        ],
      ),
    );
  }
}

final class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.x4),
      child: FCard(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[AppColors.primaryDeep, AppColors.brandBlue],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          padding: const EdgeInsets.all(AppSpacing.x5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                Strings.tagline,
                style: AppTypography.headline.copyWith(
                  color: AppColors.onPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                Strings.heroBrief,
                style: AppTypography.body.copyWith(
                  color: AppColors.onPrimary.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              FButton(
                onPress: () => context.go(AppRoutes.services),
                child: const Text(Strings.exploreServices),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ServiceList extends StatelessWidget {
  const _ServiceList();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
      child: FCard(
        child: Column(
          children: _HomeScreenState.services
              .map(
                (service) => FTile(
                  prefix: CircleAvatar(
                    backgroundColor: AppColors.primaryContainer,
                    child: Icon(service.icon, color: AppColors.primary),
                  ),
                  title: Text(service.label, style: AppTypography.title),
                  suffix: const Icon(Icons.chevron_left),
                  onPress: () => context.push(AppRoutes.services),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
