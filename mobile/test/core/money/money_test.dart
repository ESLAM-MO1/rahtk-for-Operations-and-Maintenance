import 'package:flutter_test/flutter_test.dart';
import 'package:rahtk_mobile/core/localization/strings.dart';
import 'package:rahtk_mobile/core/money/money.dart';

void main() {
  group('Money.toHalala', () {
    test('parses a whole riyal amount', () {
      expect(Money.toHalala('120'), 12000);
    });

    test('parses two decimal places', () {
      expect(Money.toHalala('120.50'), 12050);
    });

    test('pads a single decimal place', () {
      expect(Money.toHalala('120.5'), 12050);
    });

    test('ignores digit grouping', () {
      expect(Money.toHalala('1,250.75'), 125075);
    });
  });

  group('Money.sar', () {
    test('formats whole amounts without decimals', () {
      expect(Money.sar(12000), '120 ${Strings.currencySymbol}');
    });

    test('keeps fraction digits for halves', () {
      expect(Money.sar(125050), '1,250.5 ${Strings.currencySymbol}');
    });
  });

  group('Money.vatOf', () {
    test('applies the standard rate', () {
      expect(Money.vatOf(10000), 1500);
    });

    test('rounds to the nearest halala', () {
      expect(Money.vatOf(999), 150);
    });
  });

  group('Money.totalWithVat', () {
    test('adds vat on top of the net amount', () {
      expect(Money.totalWithVat(10000), 11500);
    });
  });

  test('round trips through formatting', () {
    const value = 987654;

    expect(Money.toHalala(Money.sar(value)), value);
  });
}
