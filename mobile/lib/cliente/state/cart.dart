import 'package:flutter/foundation.dart';

import '../../core/models/catalog.dart';
import '../../core/pricing.dart';

class Cart extends ChangeNotifier {
  Store? store;
  final Map<String, int> _qty = {};

  /// Abrir otra tienda vacía el carrito; volver a la misma lo conserva.
  void open(Store s) {
    if (store?.id != s.id) {
      store = s;
      _qty.clear();
    }
  }

  int qtyOf(Product p) => _qty[p.id] ?? 0;

  List<MapEntry<Product, int>> get lines {
    final s = store;
    if (s == null) return const [];
    return [
      for (final p in s.products)
        if (qtyOf(p) > 0) MapEntry(p, qtyOf(p)),
    ];
  }

  int get count => lines.fold(0, (a, e) => a + e.value);
  int get subtotal => lines.fold(0, (a, e) => a + e.key.price * e.value);
  double get weightKg => lines.fold(0.0, (a, e) => a + e.key.weightKg * e.value);
  bool get hasFragile => lines.any((e) => e.key.fragile);

  /// false si agregar el producto supera la capacidad del motocarro.
  bool add(Product p) {
    if (weightKg + p.weightKg > Pricing.maxWeightKg) return false;
    _qty[p.id] = qtyOf(p) + 1;
    notifyListeners();
    return true;
  }

  void remove(Product p) {
    final q = qtyOf(p);
    if (q <= 0) return;
    if (q == 1) {
      _qty.remove(p.id);
    } else {
      _qty[p.id] = q - 1;
    }
    notifyListeners();
  }

  void clear() {
    _qty.clear();
    notifyListeners();
  }
}
