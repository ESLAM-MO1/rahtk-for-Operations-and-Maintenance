import 'package:flutter/material.dart';

import '../tokens.dart';

final class BrandImage extends StatelessWidget {
  const BrandImage(
    this.url, {
    this.fit = BoxFit.cover,
    this.borderRadius,
    super.key,
  });

  final String? url;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  static const Set<String> _bundled = <String>{
    'pkg-home.webp',
    'pkg-school.webp',
    'pkg-mosque.webp',
    'pkg-hotel.webp',
    'pkg-car.webp',
    'factory-banner.webp',
    'factory-illustration.webp',
    'services-banner.webp',
    'hero-delivery.webp',
    'logo.png',
    'vision2030.png',
  };

  static String? assetFor(String? url) {
    if (url == null || url.isEmpty) {
      return null;
    }
    final String name = url.split('/').last.split('?').first;
    return _bundled.contains(name) ? 'assets/brand/$name' : null;
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final String? asset = assetFor(url);

    final Widget image;
    if (asset != null) {
      image = Image.asset(asset, fit: fit);
    } else if (url != null && url!.startsWith('http')) {
      image = Image.network(
        url!,
        fit: fit,
        loadingBuilder:
            (BuildContext context, Widget child, ImageChunkEvent? progress) {
              if (progress == null || progress.expectedTotalBytes == null) {
                return child;
              }
              return ColoredBox(
                color: palette.surfaceSunken,
                child: const SizedBox.expand(),
              );
            },
        errorBuilder: (_, _, _) => _placeholder(palette),
      );
    } else {
      image = _placeholder(palette);
    }

    if (borderRadius == null) {
      return image;
    }
    return ClipRRect(borderRadius: borderRadius!, child: image);
  }

  Widget _placeholder(RahtkPalette palette) {
    return Container(
      color: palette.surfaceSunken,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.local_laundry_service_outlined,
            size: 34,
            color: palette.textDisabled,
          ),
          const SizedBox(height: AppSpacing.x1),
          Text(
            'راحتك',
            style: AppTypography.micro.copyWith(color: palette.textDisabled),
          ),
        ],
      ),
    );
  }
}
