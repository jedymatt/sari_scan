import 'package:drift/drift.dart';
import 'package:sari_scan/database.dart';
import 'package:sari_scan/models.dart' as models;
import 'package:sari_scan/core/trash.dart';

// Singleton database instance
AppDatabase? _database;

AppDatabase _getDatabase() {
  _database ??= AppDatabase();
  return _database!;
}

/// Overrides the database instance for tests.
void setDatabaseForTesting(AppDatabase db) {
  _database = db;
}

/// Clears the test database override.
void resetDatabaseForTesting() {
  _database = null;
}

Future<List<models.Product>> queryProducts() async {
  final db = _getDatabase();
  final results = await (db.select(db.products)
        ..orderBy([(p) => OrderingTerm.asc(p.name.collate(Collate.noCase))]))
      .get();

  return results
      .map((row) => models.Product(
            id: row.id,
            name: row.name,
            price: row.price,
            barcode: row.barcode,
          ))
      .toList();
}

/// Adds a product. Throws if its barcode is already taken; products without
/// one have an empty barcode and never clash.
Future<void> insertProduct(models.Product product) async {
  final db = _getDatabase();

  await db.transaction(() async {
    if (product.barcode.isNotEmpty) {
      final taken = await (db.select(db.products)
            ..where((p) => p.barcode.equals(product.barcode))
            ..limit(1))
          .getSingleOrNull();
      if (taken != null) {
        throw StateError('Barcode ${product.barcode} is already saved');
      }
    }
    await db.into(db.products).insert(ProductsCompanion.insert(
          name: product.name,
          price: product.price.toDouble(),
          barcode: product.barcode,
        ));
  });
}

Future<void> updateProduct(models.Product product) async {
  final db = _getDatabase();

  await (db.update(db.products)..where((p) => p.id.equals(product.id!)))
      .write(ProductsCompanion(
    name: Value(product.name),
    price: Value(product.price.toDouble()),
    barcode: Value(product.barcode),
  ));
}

Future<void> deleteProduct(int id) async {
  final db = _getDatabase();

  await (db.delete(db.products)..where((p) => p.id.equals(id))).go();
}

Future<List<models.CustomerWithBalance>> queryCustomers(
    {bool trashed = false}) async {
  final db = _getDatabase();
  final customers = db.customers;
  final entries = db.utangEntries;

  final debtSum = entries.amount
      .sum(filter: entries.type.equalsValue(models.UtangType.debt));
  final paymentSum = entries.amount
      .sum(filter: entries.type.equalsValue(models.UtangType.payment));
  final balance = coalesce([debtSum, const Constant(0.0)]) -
      coalesce([paymentSum, const Constant(0.0)]);

  final lastEntryAt = entries.createdAt.max();

  final query = db.select(customers).join([
    leftOuterJoin(entries, entries.customerId.equalsExp(customers.id),
        useColumns: false),
  ])
    ..where(trashed
        ? customers.deletedAt.isNotNull()
        : customers.deletedAt.isNull())
    ..groupBy([customers.id])
    ..orderBy([OrderingTerm.asc(customers.name.collate(Collate.noCase))])
    ..addColumns([balance, lastEntryAt]);

  final rows = await query.get();
  final owingSince = await _queryOwingSince();
  return rows.map((row) {
    final customer = _toCustomer(row.readTable(customers));
    return models.CustomerWithBalance(
      customer: customer,
      balance: models.roundToCentavos(row.read(balance) ?? 0),
      lastEntryAt: row.read(lastEntryAt),
      owingSince: owingSince[customer.id],
    );
  }).toList();
}

/// When each customer's current debt began, by customer id. Customers who owe
/// nothing are left out.
///
/// Mirrors [models.currentEntryCount] in SQL so that the customer list does
/// not have to load every entry.
Future<Map<int, DateTime>> _queryOwingSince() async {
  final rows = await _getDatabase().customSelect('''
    WITH running AS (
      SELECT
        customer_id,
        created_at,
        ROW_NUMBER() OVER oldest_first AS position,
        SUM(CASE type WHEN 'debt' THEN amount ELSE -amount END)
          OVER oldest_first AS balance
      FROM utang_entries
      WINDOW oldest_first AS (
        PARTITION BY customer_id ORDER BY created_at, id
        ROWS UNBOUNDED PRECEDING
      )
    ),
    last_settled AS (
      SELECT customer_id, MAX(position) AS position
      FROM running
      WHERE ROUND(balance, 2) <= 0
      GROUP BY customer_id
    )
    SELECT running.customer_id, MIN(running.created_at) AS owing_since
    FROM running
    LEFT JOIN last_settled ON last_settled.customer_id = running.customer_id
    WHERE running.position > COALESCE(last_settled.position, 0)
    GROUP BY running.customer_id
  ''').get();
  return {
    for (final row in rows)
      row.read<int>('customer_id'): row.read<DateTime>('owing_since'),
  };
}

/// Looks up a single customer by id, whether active or trashed.
Future<models.Customer?> getCustomer(int id) async {
  final db = _getDatabase();
  final row = await (db.select(db.customers)..where((c) => c.id.equals(id)))
      .getSingleOrNull();
  return row == null ? null : _toCustomer(row);
}

Future<int> insertCustomer(models.Customer customer) {
  final db = _getDatabase();
  return db.into(db.customers).insert(CustomersCompanion.insert(
        name: customer.name,
        phone: Value(customer.phone),
      ));
}

Future<void> updateCustomer(models.Customer customer) async {
  final db = _getDatabase();
  await (db.update(db.customers)..where((c) => c.id.equals(customer.id!)))
      .write(CustomersCompanion(
    name: Value(customer.name),
    phone: Value(customer.phone),
  ));
}

Future<void> deleteCustomer(int id) async {
  final db = _getDatabase();
  await db.transaction(() async {
    await (db.delete(db.utangEntries)..where((e) => e.customerId.equals(id)))
        .go();
    await (db.delete(db.customers)..where((c) => c.id.equals(id))).go();
  });
}

/// Permanently deletes customers (and their entries) that have been in the
/// trash longer than [retention]. Returns the number of customers purged.
Future<int> purgeExpiredTrash({Duration retention = trashRetention}) async {
  final db = _getDatabase();
  final cutoff = DateTime.now().subtract(retention);
  return db.transaction(() async {
    final expiredIds = db.selectOnly(db.customers)
      ..addColumns([db.customers.id])
      ..where(db.customers.deletedAt.isSmallerThanValue(cutoff));
    await (db.delete(db.utangEntries)
          ..where((e) => e.customerId.isInQuery(expiredIds)))
        .go();
    return (db.delete(db.customers)
          ..where((c) => c.deletedAt.isSmallerThanValue(cutoff)))
        .go();
  });
}

Future<void> setCustomerTrashed(int id, bool trashed) async {
  final db = _getDatabase();
  await (db.update(db.customers)..where((c) => c.id.equals(id))).write(
    CustomersCompanion(
      deletedAt: Value(trashed ? DateTime.now() : null),
    ),
  );
}

Future<List<models.UtangEntry>> queryEntries(int customerId) async {
  final db = _getDatabase();
  final rows = await (db.select(db.utangEntries)
        ..where((e) => e.customerId.equals(customerId))
        ..orderBy([
          (e) => OrderingTerm.desc(e.createdAt),
          (e) => OrderingTerm.desc(e.id),
        ]))
      .get();
  return rows.map(_toEntry).toList();
}

/// Adds an entry and returns its id.
Future<int> insertEntry({
  required int customerId,
  required models.UtangType type,
  required double amount,
  String? note,
}) async {
  final db = _getDatabase();
  return db.into(db.utangEntries).insert(UtangEntriesCompanion.insert(
        customerId: customerId,
        type: type,
        amount: models.roundToCentavos(amount),
        note: Value(note),
      ));
}

Future<void> updateEntry(models.UtangEntry entry) async {
  final db = _getDatabase();
  await (db.update(db.utangEntries)..where((e) => e.id.equals(entry.id!)))
      .write(UtangEntriesCompanion(
    type: Value(entry.type),
    amount: Value(models.roundToCentavos(entry.amount)),
    note: Value(entry.note),
  ));
}

Future<void> deleteEntry(int id) async {
  final db = _getDatabase();
  await (db.delete(db.utangEntries)..where((e) => e.id.equals(id))).go();
}

/// Puts a deleted entry back in its original place in the ledger.
Future<void> restoreEntry(models.UtangEntry entry) async {
  final db = _getDatabase();
  await db.into(db.utangEntries).insert(UtangEntriesCompanion.insert(
        id: Value(entry.id!),
        customerId: entry.customerId,
        type: entry.type,
        amount: entry.amount,
        note: Value(entry.note),
        createdAt: Value(entry.createdAt!),
      ));
}

models.Customer _toCustomer(Customer row) => models.Customer(
      id: row.id,
      name: row.name,
      phone: row.phone,
      deletedAt: row.deletedAt,
      createdAt: row.createdAt,
    );

models.UtangEntry _toEntry(UtangEntry row) => models.UtangEntry(
      id: row.id,
      customerId: row.customerId,
      type: row.type,
      amount: row.amount,
      note: row.note,
      createdAt: row.createdAt,
    );
