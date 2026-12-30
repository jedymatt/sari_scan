import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/database.dart' show AppDatabase;
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/mga_utang/customer_ledger_page.dart';
import 'package:sari_scan/pages/mga_utang/mga_utang_page.dart';

import 'phone_screen.dart';

Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

Future<void> _open(WidgetTester tester) async {
  await tester.pumpWidget(_wrap(const MgaUtangPage()));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  usePhoneScreen();
  setUp(() {
    setDatabaseForTesting(AppDatabase.forTesting(NativeDatabase.memory()));
  });
  tearDown(resetDatabaseForTesting);

  testWidgets('a trashed customer shows only in Trash and can be restored',
      (tester) async {
    final id = await insertCustomer(Customer(name: 'Aling Rosa'));
    await insertCustomer(Customer(name: 'Mang Berto'));
    await setCustomerTrashed(id, true);

    await _open(tester);
    expect(find.text('Aling Rosa'), findsNothing);

    await _tap(tester, find.byTooltip('Trash'));
    expect(find.text('Aling Rosa'), findsOneWidget);
    expect(find.text('Mang Berto'), findsNothing);

    await _tap(tester, find.text('Aling Rosa'));
    await _tap(tester, find.text('Restore'));
    expect(find.text('Trash is empty'), findsOneWidget);

    await _tap(tester, find.byType(BackButton));
    expect(find.text('Aling Rosa'), findsOneWidget);
  });

  testWidgets('undo after move-to-trash restores the customer in the list',
      (tester) async {
    await insertCustomer(Customer(name: 'Aling Rosa'));
    await _open(tester);

    await _tap(tester, find.text('Aling Rosa'));
    await _tap(tester, find.byTooltip('Show menu'));
    await _tap(tester, find.text('Move to Trash'));

    expect(find.text('Aling Rosa'), findsNothing);
    expect(find.text('Aling Rosa moved to Trash. Deletes in 30 days.'),
        findsOneWidget);

    await _tap(tester, find.text('Undo'));
    expect(find.text('Aling Rosa'), findsOneWidget);
  });

  testWidgets('records an utang from the list and undoes it', (tester) async {
    final id = await insertCustomer(Customer(name: 'Aling Rosa'));
    await _open(tester);

    await _tap(tester, find.byTooltip('Debt: Aling Rosa'));
    await tester.enterText(find.byType(TextFormField).first, '50');
    await _tap(tester, find.text('Save debt'));
    expect(balanceOf(await queryEntries(id)), 50);

    await _tap(tester, find.text('Undo'));
    expect(await queryEntries(id), isEmpty);
  });

  testWidgets('the undo message goes away by itself', (tester) async {
    await insertCustomer(Customer(name: 'Aling Rosa'));
    await _open(tester);
    await _tap(tester, find.byTooltip('Debt: Aling Rosa'));
    await tester.enterText(find.byType(TextFormField).first, '50');
    await _tap(tester, find.text('Save debt'));
    expect(find.text('Undo'), findsOneWidget);

    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('a name with no match can be added and opens its ledger',
      (tester) async {
    await insertCustomer(Customer(name: 'Aling Rosa'));
    await _open(tester);

    await tester.enterText(find.byType(TextField), 'Kuya Jun ');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Add "Kuya Jun"'));
    await _tap(tester, find.text('Save customer'));

    expect(find.byType(CustomerLedgerPage), findsOneWidget);
    expect(find.text('Kuya Jun'), findsOneWidget);
  });

  testWidgets('a duplicate name offers to open the existing customer',
      (tester) async {
    await insertCustomer(Customer(name: 'Aling Rosa'));
    await _open(tester);
    await _tap(tester, find.text('Add customer'));
    await tester.enterText(find.byType(TextFormField).first, 'aling rosa');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Open aling rosa'));

    expect(find.byType(CustomerLedgerPage), findsOneWidget);
    expect(await queryCustomers(), hasLength(1));
  });

  testWidgets('says what the store owes instead of hiding an overpayment',
      (tester) async {
    final id = await insertCustomer(Customer(name: 'Aling Rosa'));
    await insertEntry(customerId: id, type: UtangType.payment, amount: 20);
    await _open(tester);
    expect(find.text('Store owes ₱20.00'), findsOneWidget);
  });
}
