import 'package:flutter_test/flutter_test.dart';
import 'package:rahtk_mobile/features/site/data.dart';

void main() {
  test('bootstrap payload overrides bundled catalog', () {
    final List<SitePackage> originalPackages = SiteData.packages;
    final String originalWhatsapp = SiteData.whatsapp;
    addTearDown(() {
      SiteData.packages = originalPackages;
      SiteData.whatsapp = originalWhatsapp;
    });

    SiteData.applyBootstrap(<String, dynamic>{
      'whatsapp': 'https://wa.me/966511111111',
      'packages': <dynamic>[
        <String, dynamic>{
          'nameAr': 'باقة من الأدمن',
          'audience': 'home',
          'description': 'وصف محدث من الموقع',
          'price': 12345,
          'comparePrice': 20000,
          'itemsCount': 7,
          'imageUrl': '/brand/pkg-home.webp',
        },
      ],
    });

    expect(SiteData.whatsapp, 'https://wa.me/966511111111');
    expect(SiteData.packages, hasLength(1));
    expect(SiteData.packages.single.name, 'باقة من الأدمن');
    expect(SiteData.packages.single.price, '123.45 ر.س');
    expect(SiteData.packages.single.oldPrice, '200 ر.س');
    expect(SiteData.packages.single.image, 'assets/brand/pkg-home.webp');
  });
}
