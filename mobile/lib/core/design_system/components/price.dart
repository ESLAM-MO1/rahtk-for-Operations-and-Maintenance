import 'package:flutter/material.dart';

import '../../money/money.dart';
import '../tokens.dart';
import 'app_badge.dart';

final class PriceView extends StatelessWidget {
  const PriceView({
    required this.halalas,
    this.compareHalalas,
    this.size = PriceSize.medium,
    super.key,
  });

  final int halalas;
  final int? compareHalalas;
  final PriceSize size;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final TextStyle priceStyle = switch (size) {
      PriceSize.small => AppTypography.title.copyWith(
        color: palette.primary,
        fontSize: 15,
      ),
      PriceSize.medium => AppTypography.titleLarge.copyWith(
        color: palette.primary,
        fontSize: 20,
      ),
      PriceSize.large => AppTypography.headline.copyWith(
        color: palette.primary,
        fontSize: 26,
      ),
    };
    final TextStyle compareStyle = AppTypography.caption.copyWith(
      color: palette.textDisabled,
      decoration: TextDecoration.lineThrough,
    );

    final bool hasDiscount =
        compareHalalas != null && compareHalalas! > halalas;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.x2,
      runSpacing: AppSpacing.x1,
      children: <Widget>[
        Text(Money.sar(halalas), style: priceStyle),
        if (hasDiscount) ...<Widget>[
          Text(Money.sar(compareHalalas!), style: compareStyle),
          AppBadge(
            'وفّر ${Money.percentOff(halalas, compareHalalas!)}%',
            color: palette.gold.withValues(alpha: 0.18),
            textColor: palette.onAccent,
          ),
        ],
      ],
    );
  }
}

enum PriceSize { small, medium, large }
