import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/components/brand/record_row.dart';
import 'package:sari_scan/database.dart'
    show AppDatabase, CustomersCompanion, UtangEntriesCompanion;
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/mga_utang/customer_ledger_page.dart';
import 'package:sari_scan/pages/mga_utang/mga_utang_page.dart';
import 'package:sari_scan/pages/mga_utang/pick_customer_sheet.dart';

const _manyRows = 500;
const _mostRowsOnScreen = 40;

Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    setDatabaseForTesting(db);
  });
  tearDown(resetDatabaseForTesting);

  Future<void> addCustomers(int count, {DateTime? deletedAt}) =>
      db.batch((batch) => batch.insertAll(db.customers, [
            for (var id = 1; id <= count; id++)
              CustomersCompanion.insert(
                id: Value(id),
                name: 'Customer $id',
                deletedAt: Value(deletedAt),
              ),
          ]));

  /// Small amounts on few dates, so that debts often settle and dates repeat.
  Future<void> addRandomEntries({required int customers, required int count}) {
    final random = Random(1);
    return db.batch((batch) => batch.insertAll(db.utangEntries, [
          for (var i = 0; i < count; i++)
            UtangEntriesCompanion.insert(
              customerId: 1 + random.nextInt(customers),
              type: random.nextBool() ? UtangType.debt : UtangType.payment,
              amount: (1 + random.nextInt(5)) / 10,
              createdAt: Value(DateTime(2026, 1, 1 + random.nextInt(60))),
            ),
        ]));
  }

  test('the customer list and the ledger agree on when a debt began', () async {
    await addCustomers(200);
    await addRandomEntries(customers: 200, count: 3000);

    final customers = await queryCustomers();
    expect(customers.where((item) => item.owingSince != null), isNotEmpty);
    expect(customers.where((item) => item.owingSince == null), isNotEmpty);
    for (final item in customers) {
      final entries = await queryEntries(item.customer.id!);
      final expected = balanceOf(entries) > 0
          ? entries[currentEntryCount(entries) - 1].createdAt
          : null;
      expect(item.owingSince, expected, reason: item.customer.name);
    }
  });

  test('purges more expired customers than SQLite allows variables', () async {
    const count = 40000;
    await addCustomers(count, deletedAt: DateTime(2020));
    await insertEntry(customerId: 1, type: UtangType.debt, amount: 5);

    expect(await purgeExpiredTrash(), count);
    expect(await queryEntries(1), isEmpty);
  });

  testWidgets('the debts list only builds the rows on screen', (tester) async {
    await addCustomers(_manyRows);
    await tester.pumpWidget(_wrap(const MgaUtangPage()));
    await tester.pumpAndSettle();

    expect(tester.widgetList(find.byType(RecordRow)).length,
        inInclusiveRange(1, _mostRowsOnScreen));
  });

  testWidgets('a long ledger only builds the entries on screen',
      (tester) async {
    await addCustomers(1);
    await db.batch((batch) => batch.insertAll(db.utangEntries, [
          for (var i = 0; i < _manyRows; i++)
            UtangEntriesCompanion.insert(
                customerId: 1, type: UtangType.debt, amount: 5),
        ]));
    await tester.pumpWidget(_wrap(const CustomerLedgerPage(customerId: 1)));
    await tester.pumpAndSettle();

    expect(tester.widgetList(find.textContaining('+₱5.00')).length,
        inInclusiveRange(1, _mostRowsOnScreen));
  });

  testWidgets('the customer picker stays quick and can reach every customer',
      (tester) async {
    await addCustomers(_manyRows);
    Customer? picked;
    await tester.pumpWidget(_wrap(Builder(
      builder: (context) => TextButton(
        onPressed: () async => picked = await showPickCustomerSheet(context),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.widgetList(find.byType(RecordRow)).length,
        inInclusiveRange(1, _mostRowsOnScreen));

    await tester.enterText(find.byType(TextField), 'customer 487');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Customer 487'));
    await tester.pumpAndSettle();
    expect(picked?.id, 487);
  });

  testWidgets('the customer picker offers to add an unknown name',
      (tester) async {
    await addCustomers(3);
    await tester.pumpWidget(_wrap(Builder(
      builder: (context) => TextButton(
        onPressed: () => showPickCustomerSheet(context),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Aling Nena');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    final names = (await queryCustomers()).map((item) => item.customer.name);
    expect(names, contains('Aling Nena'));
  });
}
