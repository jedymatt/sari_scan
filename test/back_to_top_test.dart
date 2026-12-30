import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/database.dart'
    show AppDatabase, CustomersCompanion, ProductsCompanion;
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/pages/mga_utang/mga_utang_page.dart';
import 'package:sari_scan/pages/product_management/products_page.dart';

const _rowCount = 100;
final _button = find.byTooltip('Back to top');

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    setDatabaseForTesting(db);
  });
  tearDown(resetDatabaseForTesting);

  String nameAt(int index) => 'Item ${index.toString().padLeft(3, '0')}';

  Future<void> open(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: page,
    ));
    await tester.pumpAndSettle();
  }

  Future<void> openProducts(WidgetTester tester) async {
    await db.batch((batch) => batch.insertAll(db.products, [
          for (var i = 0; i < _rowCount; i++)
            ProductsCompanion.insert(name: nameAt(i), price: 5, barcode: ''),
        ]));
    await open(tester, ProductsPage(onScan: () {}));
  }

  Future<void> scrollFarDown(WidgetTester tester, Type list) async {
    await tester.drag(find.byType(list), const Offset(0, -2000));
    await tester.pumpAndSettle();
  }

  testWidgets('products keep the count and sort in view while scrolling',
      (tester) async {
    await openProducts(tester);
    final before = tester.getTopLeft(find.text('A-Z'));
    await scrollFarDown(tester, ListView);

    expect(find.text(nameAt(0)), findsNothing);
    expect(tester.getTopLeft(find.text('A-Z')), before);
  });

  testWidgets('the button appears far down the products and returns to the top',
      (tester) async {
    await openProducts(tester);
    expect(_button, findsNothing);

    await scrollFarDown(tester, ListView);
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.text(nameAt(0)), findsOneWidget);
    expect(_button, findsNothing);
  });

  testWidgets('searching from far down shows the first match', (tester) async {
    await openProducts(tester);
    await scrollFarDown(tester, ListView);
    await tester.enterText(find.byType(TextField), 'item');
    await tester.pumpAndSettle();
    expect(find.text(nameAt(0)), findsOneWidget);
  });

  testWidgets('sorting from far down shows the newest product', (tester) async {
    await openProducts(tester);
    await scrollFarDown(tester, ListView);
    await tester.tap(find.text('A-Z'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Newest').last);
    await tester.pumpAndSettle();
    expect(find.text(nameAt(_rowCount - 1)), findsOneWidget);
  });

  testWidgets('the button returns to the top of the debts', (tester) async {
    await db.batch((batch) => batch.insertAll(db.customers, [
          for (var i = 0; i < _rowCount; i++)
            CustomersCompanion.insert(id: Value(i + 1), name: nameAt(i)),
        ]));
    await open(tester, const MgaUtangPage());
    await scrollFarDown(tester, CustomScrollView);
    expect(find.text('Add customer'), findsNothing);

    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.text('Add customer'), findsOneWidget);
  });
}
