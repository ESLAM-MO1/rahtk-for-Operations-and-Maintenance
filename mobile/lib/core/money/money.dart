import 'package:intl/intl.dart';

import '../localization/strings.dart';

abstract final class Money {
  static const int halalaPerRiyal = 100;
  static const String currencySymbol = Strings.currencySymbol;

  static final NumberFormat _format = NumberFormat.decimalPattern('en');

  static int toHalala(String riyals) {
    final String normalized = riyals.replaceAll(',', '').trim();
    final List<String> parts = normalized.split('.');
    final int whole = int.tryParse(parts.first) ?? 0;
    final String fractionText = parts.length > 1
        ? parts[1].padRight(2, '0').substring(0, 2)
        : '00';
    final int fraction = int.tryParse(fractionText) ?? 0;
    return whole * halalaPerRiyal + fraction;
  }

  static String sar(int halalas) {
    final double value = halalas / halalaPerRiyal;
    final String amount = value == value.roundToDouble()
        ? _format.format(value.toInt())
        : _format.format(double.parse(value.toStringAsFixed(2)));
    return '$amount $currencySymbol';
  }

  static String format(int halala) => sar(halala);

  static int vatOf(int netHalala, {double rate = 0.15}) =>
      (netHalala * rate).round();

  static int totalWithVat(int netHalala, {double rate = 0.15}) =>
      netHalala + vatOf(netHalala, rate: rate);

  static int percentOff(int price, int comparePrice) {
    if (comparePrice <= price) {
      return 0;
    }
    return ((comparePrice - price) / comparePrice * 100).round();
  }
}
