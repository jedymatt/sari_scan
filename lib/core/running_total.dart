import 'package:flutter/foundation.dart';
import 'package:sari_scan/models.dart';

typedef TotalLine = ({Product product, int count});

/// What one customer is buying, added up while scanning. Lives in memory only.
class RunningTotal extends ChangeNotifier {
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

  void addOne(Product product) {
    _countById.update(product.id!, (count) => count + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  void removeOne(Product product) {
    final count = _countById[product.id!] ?? 0;
    if (count <= 1) {
      _countById.remove(product.id!);
    } else {
      _countById[product.id!] = count - 1;
    }
    notifyListeners();
  }

  void clear() {
    _countById.clear();
    notifyListeners();
  }
}
