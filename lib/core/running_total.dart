import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:sari_scan/models.dart';

typedef TotalLine = ({Product product, int count});

/// What one customer is buying, added up while scanning. Lives in memory only.
class RunningTotal extends ChangeNotifier {
  /// The most of one product, so that a typed count stays three digits.
  static const maxCount = 999;

  final _countById = <int, int>{};
  Map<int, Product> _productById = const {};

  List<TotalLine> get lines => [
        for (final MapEntry(key: id, value: count) in _countById.entries)
          (product: _productById[id]!, count: count),
      ];

  bool get isEmpty => _countById.isEmpty;

  int get itemCount => _countById.values.fold(0, (sum, count) => sum + count);

  double get amount => roundToCentavos(
      lines.fold(0.0, (sum, line) => sum + line.product.price * line.count));

  /// Names the items for a ledger note, e.g. "2 Kopiko, 1 Pancit".
  String get summary =>
      lines.map((line) => '${line.count} ${line.product.name}').join(', ');

  /// Takes on changed prices and drops products that no longer exist.
  void updateProducts(Iterable<Product> products) {
    _productById = {for (final product in products) product.id!: product};
    _countById.removeWhere((id, _) => !_productById.containsKey(id));
    notifyListeners();
  }

  int countOf(Product product) => _countById[product.id!] ?? 0;

  void addOne(Product product) => setCount(product, countOf(product) + 1);

  void removeOne(Product product) => setCount(product, countOf(product) - 1);

  void setCount(Product product, int count) {
    if (count <= 0) {
      _countById.remove(product.id!);
    } else {
      _countById[product.id!] = min(count, maxCount);
    }
    notifyListeners();
  }

  void clear() {
    _countById.clear();
    notifyListeners();
  }
}
