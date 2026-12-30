import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/components/brand/record_row.dart';
import 'package:sari_scan/core/brand_theme.dart';
import 'package:sari_scan/database.dart' show AppDatabase;
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/mga_utang/customer_ledger_page.dart';
import 'package:sari_scan/pages/mga_utang/mga_utang_page.dart';
import 'package:sari_scan/pages/product_management/products_page.dart';

const _sidewaysTablet = Size(1280, 800);
const _sidewaysPhone = Size(914, 411);

Future<void> _open(WidgetTester tester, Widget page, {required Size on}) async {
  tester.view.physicalSize = on;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: BrandTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: page,
  ));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _inRow(String name, String text) => find.descendant(
      of: find.widgetWithText(RecordRow, name),
      matching: find.text(text),
    );

Finder _inLedger(String text) => find.descendant(
      of: find.byType(CustomerLedgerPage),
      matching: find.text(text),
    );

void main() {
  setUp(() {
    setDatabaseForTesting(AppDatabase.forTesting(NativeDatabase.memory()));
  });
  tearDown(resetDatabaseForTesting);

  group('Mga Utang on a tablet', () {
    setUp(() async {
      for (final (name, amount) in [
        ('Aling Rosa', 100.0),
        ('Mang Berto', 50.0)
      ]) {
        final id = await insertCustomer(Customer(name: name));
        await insertEntry(customerId: id, type: UtangType.debt, amount: amount);
      }
    });

    testWidgets('shows the tapped customer beside the list', (tester) async {
      await _open(tester, const MgaUtangPage(), on: _sidewaysTablet);
      expect(find.text('Tap a customer to see their debts'), findsOneWidget);

      await _tap(tester, find.text('Aling Rosa'));
      expect(_inLedger('Aling Rosa'), findsOneWidget);
      expect(find.widgetWithText(RecordRow, 'Mang Berto'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);

      await _tap(tester, find.widgetWithText(RecordRow, 'Mang Berto'));
      expect(_inLedger('Mang Berto'), findsOneWidget);
      expect(_inLedger('Aling Rosa'), findsNothing);
    });

    testWidgets('a payment and its undo show on both sides', (tester) async {
      await _open(tester, const MgaUtangPage(), on: _sidewaysTablet);
      await _tap(tester, find.text('Aling Rosa'));
      await _tap(tester, find.text('Payment'));
      await _tap(tester, find.text('Paid in full ₱100.00'));
      expect(_inRow('Aling Rosa', 'Settled'), findsOneWidget);
      expect(_inLedger('Settled'), findsWidgets);

      expect(find.text('Undo'), findsOneWidget);
      await _tap(tester, find.text('Undo'));
      expect(_inRow('Aling Rosa', '₱100.00'), findsOneWidget);
      expect(_inLedger('₱100.00'), findsOneWidget);
    });

    testWidgets('a debt added from the list shows in the open ledger',
        (tester) async {
      await _open(tester, const MgaUtangPage(), on: _sidewaysTablet);
      await _tap(tester, find.text('Aling Rosa'));
      await _tap(
        tester,
        find.descendant(
          of: find.widgetWithText(RecordRow, 'Aling Rosa'),
          matching: find.byIcon(Icons.add),
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, '25');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      if (find.byType(BottomSheet).evaluate().isNotEmpty) {
        await _tap(
          tester,
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(FilledButton),
          ),
        );
      }
      expect(_inLedger('₱125.00'), findsOneWidget);
      expect(_inRow('Aling Rosa', '₱125.00'), findsOneWidget);
    });

    testWidgets('moving to Trash clears the ledger, and undo brings them back',
        (tester) async {
      await _open(tester, const MgaUtangPage(), on: _sidewaysTablet);
      await _tap(tester, find.text('Aling Rosa'));
      await _tap(tester, find.byTooltip('Show menu'));
      await _tap(tester, find.text('Move to Trash'));
      expect(find.byType(CustomerLedgerPage), findsNothing);
      expect(find.widgetWithText(RecordRow, 'Aling Rosa'), findsNothing);

      await _tap(tester, find.text('Undo'));
      expect(find.widgetWithText(RecordRow, 'Aling Rosa'), findsOneWidget);
    });

    testWidgets('a phone held sideways still opens a full page',
        (tester) async {
      await _open(tester, const MgaUtangPage(), on: _sidewaysPhone);
      expect(find.text('Tap a customer to see their debts'), findsNothing);
      await tester.scrollUntilVisible(find.text('Aling Rosa'), 50,
          scrollable: find.byType(Scrollable).last);
      await _tap(tester, find.text('Aling Rosa'));
      expect(find.byType(BackButton), findsOneWidget);
    });
  });

  testWidgets('Products uses two columns on a tablet, and one on a phone',
      (tester) async {
    for (final name in ['Banana Chips', 'Canned Tuna', 'Dish Soap']) {
      await insertProduct(Product(name: name, price: 10, barcode: ''));
    }
    final page = ProductsPage(onScan: () {});
    Offset topLeft(String name) =>
        tester.getTopLeft(find.widgetWithText(RecordRow, name));

    await _open(tester, page, on: _sidewaysTablet);
    expect(topLeft('Canned Tuna').dy, topLeft('Banana Chips').dy);
    expect(topLeft('Dish Soap').dx, topLeft('Banana Chips').dx);
    expect(topLeft('Dish Soap').dy, greaterThan(topLeft('Banana Chips').dy));

    await _open(tester, page, on: const Size(411, 914));
    expect(topLeft('Canned Tuna').dx, topLeft('Banana Chips').dx);
  });
}
