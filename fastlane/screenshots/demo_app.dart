import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/database.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/main.dart' as app;
import 'package:sari_scan/models.dart' show UtangType;

/// The app with made-up products and customers, for the store screenshots.
///
/// The data is only held in memory, so it never mixes with real records. It
/// must match the packs and the names in `store_screenshots.rb`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  WidgetsApp.debugAllowBannerOverride = false;

  final database = AppDatabase.forTesting(NativeDatabase.memory());
  await _addProducts(database);
  await _addCustomers(database);
  setDatabaseForTesting(database);

  await app.main();
}

const _products = [
  (name: 'Banana Chips 100g', price: 35.0, barcode: '2048713650127'),
  (name: 'Canned Tuna 155g', price: 38.5, barcode: '2048713650295'),
  (name: 'Corned Beef 175g', price: 48.0, barcode: '2048713650363'),
  (name: 'Dish Soap 250ml', price: 32.75, barcode: '2048713650431'),
  (name: 'Eggs, medium (each)', price: 9.0, barcode: ''),
  (name: 'Instant Coffee 3-in-1', price: 8.5, barcode: '2048713650677'),
  (name: 'Instant Noodles, Chicken', price: 14.0, barcode: '2048713650745'),
  (name: 'Laundry Powder 70g', price: 12.0, barcode: '2048713650813'),
  (name: 'Powdered Milk 33g', price: 14.5, barcode: '2048713650981'),
  (name: 'Sardines 155g', price: 26.0, barcode: '2048713651049'),
  (name: 'Shampoo Sachet', price: 7.0, barcode: '2048713651117'),
  (name: 'Soy Sauce 200ml', price: 18.25, barcode: '2048713651285'),
];

Future<void> _addProducts(AppDatabase database) => database.batch((batch) {
      batch.insertAll(database.products, [
        for (final (:name, :price, :barcode) in _products)
          ProductsCompanion.insert(name: name, price: price, barcode: barcode),
      ]);
    });

typedef _Entry = ({
  int daysAgo,
  int hour,
  UtangType type,
  double amount,
  String? note,
});

_Entry _debt(double amount, String note,
        {required int daysAgo, required int hour}) =>
    (
      daysAgo: daysAgo,
      hour: hour,
      type: UtangType.debt,
      amount: amount,
      note: note,
    );

_Entry _payment(double amount, {required int daysAgo, required int hour}) => (
      daysAgo: daysAgo,
      hour: hour,
      type: UtangType.payment,
      amount: amount,
      note: null,
    );

final _ledgers = {
  'Aling Rosa': [
    _debt(250, 'Rice, 5 kilos', daysAgo: 7, hour: 9),
    _payment(100, daysAgo: 4, hour: 17),
    _debt(87.5, 'Coffee and sugar', daysAgo: 2, hour: 8),
    _debt(62, 'Sardines, noodles', daysAgo: 1, hour: 13),
  ],
  'Mang Berto': [
    _debt(480, 'Rice and canned goods', daysAgo: 13, hour: 10),
    _payment(200, daysAgo: 6, hour: 18),
  ],
  'Tita Baby': [
    _debt(135, 'Laundry powder', daysAgo: 9, hour: 11),
    _payment(135, daysAgo: 3, hour: 16),
  ],
  'Kuya Jun': [_debt(96.5, 'Snacks for the kids', daysAgo: 5, hour: 15)],
  'Ate Liza': [_debt(54, 'Shampoo, soap', daysAgo: 3, hour: 12)],
};

Future<void> _addCustomers(AppDatabase database) async {
  for (final MapEntry(key: name, value: entries) in _ledgers.entries) {
    final customerId = await database
        .into(database.customers)
        .insert(CustomersCompanion.insert(name: name));
    await _addEntries(database, customerId, entries);
  }
}

Future<void> _addEntries(
    AppDatabase database, int customerId, List<_Entry> entries) {
  final today = DateUtils.dateOnly(DateTime.now());
  return database.batch((batch) {
    batch.insertAll(database.utangEntries, [
      for (final (:daysAgo, :hour, :type, :amount, :note) in entries)
        UtangEntriesCompanion.insert(
          customerId: customerId,
          type: type,
          amount: amount,
          note: Value(note),
          createdAt: Value(
            DateTime(today.year, today.month, today.day - daysAgo, hour),
          ),
        ),
    ]);
  });
}
