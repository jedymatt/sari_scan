import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sari_scan/components/product_detail_overlay_content.dart';
import 'package:sari_scan/core/brand_theme.dart';
import 'package:sari_scan/database.dart' show AppDatabase;
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/main.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/home_page.dart';
import 'package:sari_scan/pages/mga_utang/add_entry_sheet.dart';
import 'package:sari_scan/pages/mga_utang/customer_ledger_page.dart';
import 'package:sari_scan/pages/mga_utang/mga_utang_page.dart';
import 'package:sari_scan/pages/product_management/products_page.dart';
import 'package:sari_scan/pages/product_management/product_sheet.dart';

const _smallPhone = Size(320, 640);
const _largeText = TextScaler.linear(1.5);

/// Pumps [page] on a small phone with large text. An overflow fails the test.
Future<void> _pumpCramped(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = _smallPhone;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(MaterialApp(
    theme: BrandTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: _largeText),
      child: child!,
    ),
    home: page,
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    setDatabaseForTesting(AppDatabase.forTesting(NativeDatabase.memory()));
  });
  tearDown(resetDatabaseForTesting);

  testWidgets('home fits a small phone with large text', (tester) async {
    await _pumpCramped(tester, const HomePage());
  });

  testWidgets('home fits a small phone with large text in Cebuano',
      (tester) async {
    // Only the real app has the Material fallbacks that Cebuano needs.
    SharedPreferences.setMockInitialValues({'locale': 'ceb'});
    tester.view.physicalSize = _smallPhone;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('I-scan'), findsOneWidget);

    await tester.tap(find.text('Mga Utang'));
    await tester.pumpAndSettle();
    expect(find.text('Wala pay suki'), findsOneWidget);
  });

  testWidgets('product list fits a small phone with large text',
      (tester) async {
    await insertProduct(Product(
      name: 'Argentina Corned Beef 175g',
      price: 1048.75,
      barcode: '748485800011',
    ));
    await _pumpCramped(tester, ProductsPage(onScan: () {}));
    expect(find.text('₱1,048.75'), findsOneWidget);
  });

  testWidgets('customer list fits a small phone with large text',
      (tester) async {
    final id = await insertCustomer(Customer(name: 'Aling Rosa'));
    await insertEntry(customerId: id, type: UtangType.debt, amount: 12800);
    await _pumpCramped(tester, const MgaUtangPage());
    expect(find.text('Aling Rosa'), findsOneWidget);
  });

  testWidgets('ledger fits a small phone with large text', (tester) async {
    final id = await insertCustomer(Customer(name: 'Aling Rosa'));
    await insertEntry(
      customerId: id,
      type: UtangType.debt,
      amount: 12800,
      note: 'Bigas, 5 kilo',
    );
    await _pumpCramped(tester, CustomerLedgerPage(customerId: id));
    expect(find.text('+₱12,800.00'), findsOneWidget);
  });

  testWidgets('product and entry sheets fit a small phone with large text',
      (tester) async {
    await _pumpCramped(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              ProductForm(
                barcode: '4807770270017',
                product: Product(
                    id: 1, name: 'Kopiko', price: 16, barcode: '4807770270017'),
              ),
              AddEntryForm(
                type: UtangType.payment,
                customerName: 'Aling Rosa',
                balance: 12800,
                onSave: (_) async {},
              ),
            ],
          ),
        ),
      ),
    );
  });

  testWidgets('scan result shows the price and an edit action', (tester) async {
    await _pumpCramped(
      tester,
      Scaffold(
        body: ProductDetailOverlayContent(
          productName: 'Lucky Me Pancit Canton',
          price: 18,
          count: 0,
          onAdd: () {},
          onRemove: () {},
          onTypeCount: () {},
          onEdit: () {},
          onClose: () {},
        ),
      ),
    );
    expect(find.text('₱18.00'), findsOneWidget);
    expect(find.byTooltip('Edit product'), findsOneWidget);
  });
}
