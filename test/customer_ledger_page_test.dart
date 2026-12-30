import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/database.dart' show AppDatabase;
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/mga_utang/customer_ledger_page.dart';

void main() {
  late int customerId;

  setUp(() async {
    setDatabaseForTesting(AppDatabase.forTesting(NativeDatabase.memory()));
    customerId = await insertCustomer(Customer(name: 'Aling Rosa'));
    await insertEntry(
        customerId: customerId, type: UtangType.debt, amount: 500);
  });
  tearDown(resetDatabaseForTesting);

  Future<void> openEntry(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CustomerLedgerPage(customerId: customerId),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+₱500.00'));
    await tester.pumpAndSettle();
  }

  testWidgets('a mistyped amount can be corrected', (tester) async {
    await openEntry(tester);
    await tester.enterText(find.byType(TextFormField).first, '50');
    await tester.tap(find.text('Save debt'));
    await tester.pumpAndSettle();

    expect(find.text('+₱50.00'), findsOneWidget);
    expect(balanceOf(await queryEntries(customerId)), 50);
  });

  testWidgets('a deleted entry comes back unchanged with undo', (tester) async {
    final before = (await queryEntries(customerId)).single;
    await openEntry(tester);
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(await queryEntries(customerId), isEmpty);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final after = (await queryEntries(customerId)).single;
    expect(after.id, before.id);
    expect(after.createdAt, before.createdAt);
    expect(after.amount, before.amount);
  });

  testWidgets('folds away entries from before the last settled balance',
      (tester) async {
    await insertEntry(
        customerId: customerId, type: UtangType.payment, amount: 500);
    await insertEntry(customerId: customerId, type: UtangType.debt, amount: 30);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CustomerLedgerPage(customerId: customerId),
    ));
    await tester.pumpAndSettle();
    expect(find.text('+₱30.00'), findsOneWidget);
    expect(find.text('+₱500.00'), findsNothing);

    await tester.tap(find.text('Show older entries (2)'));
    await tester.pumpAndSettle();
    expect(find.text('+₱500.00'), findsOneWidget);
  });
}
