import 'package:flutter_test/flutter_test.dart';
import 'package:rahtk_mobile/core/models/catalog.dart';

void main() {
  group('SitePackageItem.variantLabel', () {
    test('joins size and scent', () {
      const item = SitePackageItem(
        productName: 'صابون',
        qty: 2,
        size: 'medium',
        scent: 'oud',
      );
      expect(item.variantLabel, 'وسط / عود');
    });

    test('returns the size alone when scent is missing', () {
      const item = SitePackageItem(
        productName: 'صابون',
        qty: 1,
        size: 'small',
        scent: null,
      );
      expect(item.variantLabel, 'صغير');
    });
  });

  group('SiteVariant parsing', () {
    test('reads nullable wholesale price', () {
      final variant = SiteVariant.fromJson(<String, dynamic>{
        'id': 'v1',
        'size': 'large',
        'retailPrice': 2500,
        'stock': 7,
      });
      expect(variant.wholesalePrice, isNull);
      expect(variant.stock, 7);
    });
  });

  test('arabicCount wording', () {
    expect(arabicCountProducts(1), 'منتج واحد');
    expect(arabicCountProducts(2), 'منتجان');
    expect(arabicCountProducts(5), '5 منتجات');
  });
}
