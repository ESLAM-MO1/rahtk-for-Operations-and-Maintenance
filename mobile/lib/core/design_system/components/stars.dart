import 'package:flutter/material.dart';

import '../tokens.dart';

final class StarRating extends StatelessWidget {
  const StarRating({this.value = 0, this.size = 14, super.key});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int star = 1; star <= 5; star++)
          Icon(
            star <= value.round()
                ? Icons.star_rounded
                : Icons.star_outline_rounded,
            size: size,
            color: star <= value.round() ? palette.gold : palette.borderStrong,
          ),
      ],
    );
  }
}
