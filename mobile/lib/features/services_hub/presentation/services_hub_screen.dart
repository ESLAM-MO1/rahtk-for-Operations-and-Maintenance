import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/components/section_header.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/localization/strings.dart';

final class ServicesHubScreen extends StatelessWidget {
  const ServicesHubScreen({super.key});

  static const List<({String title, String subtitle, IconData icon})>
  platforms = <({String title, String subtitle, IconData icon})>[
    (
      title: Strings.invoicing,
      subtitle: Strings.invoicingBrief,
      icon: Icons.receipt_long_outlined,
    ),
    (
      title: Strings.shipping,
      subtitle: Strings.shippingBrief,
      icon: Icons.local_shipping_outlined,
    ),
    (
      title: Strings.freelance,
      subtitle: Strings.freelanceBrief,
      icon: Icons.work_outline,
    ),
    (
      title: Strings.auctions,
      subtitle: Strings.auctionsBrief,
      icon: Icons.gavel_outlined,
    ),
    (
      title: Strings.delivery,
      subtitle: Strings.deliveryBrief,
      icon: Icons.delivery_dining_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader.nested(
        title: const Text(Strings.navServices),
        prefixes: <Widget>[FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: ListView(
        children: <Widget>[
          const SectionHeader(title: Strings.platforms),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FCard(
              child: Column(
                children: platforms
                    .map(
                      (platform) => ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryContainer,
                          child: Icon(platform.icon, color: AppColors.primary),
                        ),
                        title: Text(platform.title, style: AppTypography.title),
                        subtitle: Text(
                          platform.subtitle,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () {},
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
