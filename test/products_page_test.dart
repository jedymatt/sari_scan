import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/components/brand/record_row.dart';
import 'package:sari_scan/database.dart' show AppDatabase;
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/product_management/product_sheet.dart';
import 'package:sari_scan/pages/product_management/products_page.dart';

Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

void main() {
  setUp(() async {
    setDatabaseForTesting(AppDatabase.forTesting(NativeDatabase.memory()));
    await insertProduct(
        Product(name: 'Lucky Me Pancit Canton', price: 18, barcode: '111'));
  });
  tearDown(resetDatabaseForTesting);

  Future<void> openProduct(WidgetTester tester) async {
    await tester.pumpWidget(_wrap(ProductsPage(onScan: () {})));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lucky Me Pancit Canton'));
    await tester.pumpAndSettle();
  }

  testWidgets('changes a price and undoes it', (tester) async {
    await openProduct(tester);
    await tester.enterText(find.byType(TextFormField).last, '1,250.50');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect((await queryProducts()).single.price, 1250.5);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await queryProducts()).single.price, 18);
    expect(find.text('₱18.00'), findsOneWidget);
  });

  testWidgets('undo brings back a deleted product', (tester) async {
    await openProduct(tester);
    await tester.tap(find.byTooltip('Delete product'));
    await tester.pumpAndSettle();
    expect(await queryProducts(), isEmpty);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await queryProducts()).single.name, 'Lucky Me Pancit Canton');
  });

  testWidgets('the sort menu opens below its button and applies the choice',
      (tester) async {
    await insertProduct(Product(name: 'Zonrox', price: 25, barcode: '999'));
    await tester.pumpWidget(_wrap(ProductsPage(onScan: () {})));
    await tester.pumpAndSettle();
    final buttonBottom = tester.getBottomLeft(find.byTooltip('Sort')).dy;

    await tester.tap(find.byTooltip('Sort'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(
        tester.getTopLeft(find.text('Newest')).dy, greaterThan(buttonBottom));

    await tester.tap(find.text('Newest'));
    await tester.pumpAndSettle();
    expect(
        tester.widget<RecordRow>(find.byType(RecordRow).first).title, 'Zonrox');
  });

  testWidgets('adds a product without a barcode', (tester) async {
    await tester.pumpWidget(_wrap(ProductsPage(onScan: () {})));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add product'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Itlog');
    await tester.enterText(find.byType(TextFormField).last, '9');
    await tester.tap(find.text('Save product'));
    await tester.pumpAndSettle();
    expect(find.text('Itlog'), findsOneWidget);
    expect(find.text('No barcode'), findsOneWidget);
  });

  testWidgets('asks before discarding a typed change', (tester) async {
    await openProduct(tester);
    await tester.enterText(find.byType(TextFormField).last, '20');
    await tester.pump();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('20'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductForm), findsNothing);
    expect((await queryProducts()).single.price, 18);
  });

  test('a barcode can be saved once, but products without one do not clash',
      () async {
    await expectLater(
      insertProduct(Product(name: 'Copy', price: 1, barcode: '111')),
      throwsStateError,
    );
    await insertProduct(Product(name: 'Itlog', price: 9, barcode: ''));
    await insertProduct(Product(name: 'Sibuyas', price: 5, barcode: ''));
    expect(await queryProducts(), hasLength(3));
  });

  for (final price in ['0', '-5', 'NaN']) {
    testWidgets('rejects $price as a price', (tester) async {
      await tester
          .pumpWidget(_wrap(const Scaffold(body: ProductForm(barcode: '1'))));
      await tester.enterText(find.byType(TextFormField).first, 'Itlog');
      await tester.enterText(find.byType(TextFormField).last, price);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(find.text('Enter a price above zero'), findsOneWidget);
    });
  }
}
