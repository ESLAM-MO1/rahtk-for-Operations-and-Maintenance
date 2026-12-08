import 'package:flutter/foundation.dart';

final class CartLine {
  const CartLine({
    required this.variantId,
    required this.productSlug,
    required this.nameAr,
    required this.sizeLabel,
    required this.scentLabel,
    required this.unitPrice,
    required this.qty,
    this.imageUrl,
  });

  final String variantId;
  final String productSlug;
  final String nameAr;
  final String sizeLabel;
  final String? scentLabel;
  final int unitPrice;
  final int qty;
  final String? imageUrl;

  int get total => unitPrice * qty;

  CartLine copyWith({int? qty}) => CartLine(
    variantId: variantId,
    productSlug: productSlug,
    nameAr: nameAr,
    sizeLabel: sizeLabel,
    scentLabel: scentLabel,
    unitPrice: unitPrice,
    qty: qty ?? this.qty,
    imageUrl: imageUrl,
  );

  Map<String, dynamic> toOrderLine() => <String, dynamic>{
    'variantId': variantId,
    'nameAr': nameAr,
    'qty': qty,
    'unitPrice': unitPrice,
  };
}

final class CartStore {
  static final List<CartLine> lines = <CartLine>[];

  static final ValueNotifier<int> countNotifier = ValueNotifier<int>(0);

  static int get count =>
      lines.fold<int>(0, (int sum, CartLine line) => sum + line.qty);

  static int get subtotal =>
      lines.fold<int>(0, (int sum, CartLine line) => sum + line.total);

  static void add(CartLine line) {
    for (int index = 0; index < lines.length; index++) {
      if (lines[index].variantId == line.variantId) {
        final CartLine existing = lines[index];
        lines[index] = existing.copyWith(qty: existing.qty + line.qty);
        _publish();
        return;
      }
    }
    lines.add(line);
    _publish();
  }

  static void setQty(String variantId, int qty) {
    if (qty < 1) {
      remove(variantId);
      return;
    }
    for (int index = 0; index < lines.length; index++) {
      if (lines[index].variantId == variantId) {
        lines[index] = lines[index].copyWith(qty: qty);
        _publish();
        return;
      }
    }
  }

  static void remove(String variantId) {
    lines.removeWhere((CartLine line) => line.variantId == variantId);
    _publish();
  }

  static void clear() {
    lines.clear();
    _publish();
  }

  static void _publish() => countNotifier.value = count;
}
