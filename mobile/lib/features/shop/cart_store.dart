import '../../core/network/site_api.dart';

final class CartStore {
  static final List<CartLine> lines = <CartLine>[];

  static int get count =>
      lines.fold<int>(0, (int sum, CartLine line) => sum + line.qty);

  static int get subtotal => lines.fold<int>(
    0,
    (int sum, CartLine line) => sum + line.unitPrice * line.qty,
  );

  static void add(CartLine line) {
    for (int index = 0; index < lines.length; index++) {
      if (lines[index].variantId == line.variantId) {
        lines[index] = CartLine(
          variantId: line.variantId,
          nameAr: line.nameAr,
          qty: lines[index].qty + 1,
          unitPrice: line.unitPrice,
        );
        return;
      }
    }
    lines.add(line);
  }

  static void setQty(String variantId, int qty) {
    if (qty < 1) {
      remove(variantId);
      return;
    }
    for (int index = 0; index < lines.length; index++) {
      if (lines[index].variantId == variantId) {
        final CartLine line = lines[index];
        lines[index] = CartLine(
          variantId: line.variantId,
          nameAr: line.nameAr,
          qty: qty,
          unitPrice: line.unitPrice,
        );
        return;
      }
    }
  }

  static void remove(String variantId) {
    lines.removeWhere((CartLine line) => line.variantId == variantId);
  }

  static void clear() {
    lines.clear();
  }
}
