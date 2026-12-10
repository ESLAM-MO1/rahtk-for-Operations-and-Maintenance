import 'package:flutter/material.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/utils/links.dart';

final class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

final class _DeliveryScreenState extends State<DeliveryScreen> {
  late final Future<Bootstrap> _future = SiteRepository.bootstrap();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      body: Column(
        children: <Widget>[
          Expanded(
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: <Color>[
                          palette.primaryContainer,
                          palette.surfaceSunken,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Icon(
                      Icons.map_outlined,
                      size: 160,
                      color: palette.primary.withValues(alpha: 0.25),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.x4),
                    child: Row(
                      children: <Widget>[
                        Material(
                          color: palette.surfaceRaised,
                          shape: const CircleBorder(),
                          child: IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_forward),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.x3,
                            vertical: AppSpacing.x2,
                          ),
                          decoration: BoxDecoration(
                            color: palette.surfaceRaised,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.timer_outlined,
                                size: 16,
                                color: palette.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '١٠ دقائق متبقية',
                                style: AppTypography.caption.copyWith(
                                  color: palette.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.x5) + bottomInset(context),
            decoration: BoxDecoration(
              color: palette.surfaceRaised,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.sheet * 1.5),
              ),
            ),
            child: FutureBuilder<Bootstrap>(
              future: _future,
              builder: (BuildContext context, AsyncSnapshot<Bootstrap> snapshot) {
                final SiteContact? contact = snapshot.data?.contact;
                final String phone = contact?.phone ?? '';
                final String address = contact?.address ?? '';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (address.isNotEmpty) ...<Widget>[
                      Text(
                        'التوصيل إلى: $address',
                        style: AppTypography.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x3),
                    ],
                    Row(
                      children: <Widget>[
                        for (int i = 0; i < 4; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(end: 4),
                              child: Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  color: i < 3
                                      ? palette.primary
                                      : palette.border,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x5),
                    AppBand(
                      color: palette.primaryContainer,
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: palette.primary,
                              borderRadius: BorderRadius.circular(
                                AppRadius.control,
                              ),
                            ),
                            child: Icon(
                              Icons.local_shipping_outlined,
                              color: palette.onPrimary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.x3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'تم تجهيز طلبك',
                                  style: AppTypography.title.copyWith(
                                    color: palette.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'المندوب في الطريق إليك، وسيصلك في أقرب وقت.',
                                  style: AppTypography.caption.copyWith(
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    Row(
                      children: <Widget>[
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: palette.primary,
                          child: Text(
                            'ر',
                            style: AppTypography.title.copyWith(
                              color: palette.onPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'مندوب راحتك',
                                style: AppTypography.label.copyWith(
                                  color: palette.textPrimary,
                                ),
                              ),
                              Text(
                                'التوصيل خلال ١٠ دقائق',
                                style: AppTypography.caption.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (phone.isNotEmpty)
                          IconButton(
                            onPressed: () => Links.phone(phone),
                            icon: const Icon(Icons.call_outlined),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
