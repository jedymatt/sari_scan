import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/components/brand/record_row.dart';
import 'package:sari_scan/components/back_to_top_button.dart';
import 'package:sari_scan/components/change_highlight.dart';
import 'package:sari_scan/components/changing_figure.dart';
import 'package:sari_scan/components/delayed_spinner.dart';
import 'package:sari_scan/components/product_detail_overlay_content.dart';
import 'package:sari_scan/components/running_total_bar.dart';
import 'package:sari_scan/core/brand_theme.dart';
import 'package:sari_scan/core/running_total.dart';
import 'package:sari_scan/database.dart' show AppDatabase;
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/mga_utang/add_entry_sheet.dart';
import 'package:sari_scan/pages/mga_utang/customer_ledger_page.dart';
import 'package:sari_scan/pages/mga_utang/mga_utang_page.dart';
import 'package:sari_scan/pages/mga_utang/pick_customer_sheet.dart';

import 'phone_screen.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: BrandTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

Future<void> _addDebt(int customerId, double amount) => insertEntry(
      customerId: customerId,
      type: UtangType.debt,
      amount: amount,
    );

void main() {
  usePhoneScreen();
  setUp(() {
    setDatabaseForTesting(AppDatabase.forTesting(NativeDatabase.memory()));
  });
  tearDown(resetDatabaseForTesting);

  group('running total bar', () {
    final kopiko = Product(id: 1, name: 'Kopiko', price: 16, barcode: '1');
    late RunningTotal total;
    late int editCount;
    late int openCount;

    Future<void> openCard(WidgetTester tester) async {
      total = RunningTotal()..updateProducts([kopiko]);
      editCount = 0;
      openCount = 0;
      await tester.pumpWidget(_wrap(Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ListenableBuilder(
              listenable: total,
              builder: (context, _) => ProductDetailOverlayContent(
                productName: kopiko.name,
                price: kopiko.price,
                count: total.countOf(kopiko),
                onAdd: () => total.addOne(kopiko),
                onRemove: () => total.removeOne(kopiko),
                onTypeCount: () {},
                onEdit: () => editCount++,
                onClose: () {},
              ),
            ),
            RunningTotalBar(total: total, onTap: () => openCount++),
          ],
        ),
      )));
    }

    testWidgets('a quick second tap adds again instead of opening the editor',
        (tester) async {
      await openCard(tester);
      final addButton = tester.getCenter(find.byIcon(Icons.add));
      await tester.tapAt(addButton);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(addButton);
      await tester.pumpAndSettle();

      expect(total.itemCount, 2);
      expect(editCount, 0);
      expect(find.text('₱32.00'), findsOneWidget);
    });

    testWidgets('keeps its place, and only opens once it has items',
        (tester) async {
      await openCard(tester);
      final before = tester.getRect(find.byType(RunningTotalBar));
      expect(find.text('₱0.00'), findsOneWidget);
      await tester.tap(find.byType(RunningTotalBar));
      expect(openCount, 0);

      total.addOne(kopiko);
      await tester.pumpAndSettle();
      expect(find.text('1 item'), findsOneWidget);
      expect(tester.getRect(find.byType(RunningTotalBar)), before);
      await tester.tap(find.byType(RunningTotalBar));
      expect(openCount, 1);
    });
  });

  testWidgets('a changed figure shows only the new amount from the first frame',
      (tester) async {
    Widget figure(double value) =>
        _wrap(ChangingFigure(value: value, child: Text('$value')));
    await tester.pumpWidget(figure(500));
    await tester.pumpWidget(figure(50));
    await tester.pump(const Duration(milliseconds: 1));

    expect(find.text('500.0'), findsNothing);
    expect(find.text('50.0'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  group('ledger', () {
    late int customerId;
    setUp(() async {
      customerId = await insertCustomer(Customer(name: 'Aling Rosa'));
    });

    Future<void> openLedger(WidgetTester tester) async {
      await tester
          .pumpWidget(_wrap(CustomerLedgerPage(customerId: customerId)));
      await tester.pumpAndSettle();
    }

    testWidgets('celebrates a settled debt but not a new customer',
        (tester) async {
      await openLedger(tester);
      expect(find.byIcon(Icons.check_circle), findsNothing);

      await tester.tap(find.text('Debt'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '50');
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle), findsNothing);

      await tester.tap(find.text('Payment'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('an entry can be opened while it is still highlighted',
        (tester) async {
      await openLedger(tester);
      await tester.tap(find.text('Debt'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '50');
      await tester.tap(find.byType(FilledButton).last);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.text('+₱50.00'));
      await tester.pumpAndSettle();
      expect(find.text('Edit entry'), findsOneWidget);
    });
  });

  group('opening a customer', () {
    late int customerId;
    setUp(() async {
      customerId = await insertCustomer(Customer(name: 'Aling Rosa'));
      await _addDebt(customerId, 500);
      await insertCustomer(Customer(name: 'Mang Berto'));
    });

    Future<void> openLedger(WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const MgaUtangPage()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aling Rosa'));
      await tester.pumpAndSettle();
      expect(find.byType(CustomerLedgerPage), findsOneWidget);
    }

    testWidgets('never shows the old balance once it has started to appear',
        (tester) async {
      await openLedger(tester);
      await _addDebt(customerId, 50);
      await tester.pageBack();

      // The first 50 ms are left out: the row is still invisible.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      for (var i = 0; i < 20; i++) {
        final oldBalance = find.descendant(
          of: find.byType(RecordRow),
          matching: find.text('₱500.00'),
        );
        expect(oldBalance, findsNothing);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      expect(find.text('₱550.00'), findsWidgets);
      expect(find.byType(CustomerLedgerPage), findsNothing);
    });

    testWidgets('closes safely when the customer was moved to trash',
        (tester) async {
      await openLedger(tester);
      final customer = (await getCustomer(customerId))!;
      await setCustomerTrashed(customerId, true);
      Navigator.of(tester.element(find.byType(CustomerLedgerPage)))
          .pop(customer);
      await tester.pumpAndSettle();

      expect(find.widgetWithText(RecordRow, 'Aling Rosa'), findsNothing);
      expect(find.text('Mang Berto'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
    });

    testWidgets('going back right after a tap keeps the row', (tester) async {
      await tester.pumpWidget(_wrap(const MgaUtangPage()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aling Rosa'));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      // The first press came before the ledger had moved, so it is still open.
      if (find.byType(CustomerLedgerPage).evaluate().isNotEmpty) {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      expect(find.text('Aling Rosa').hitTestable(), findsOneWidget);
    });

    testWidgets('a double tap opens the ledger once', (tester) async {
      await tester.pumpWidget(_wrap(const MgaUtangPage()));
      await tester.pumpAndSettle();
      final row = tester.getCenter(find.text('Aling Rosa'));
      await tester.tapAt(row);
      await tester.tapAt(row);
      await tester.pumpAndSettle();
      expect(
          find.byType(CustomerLedgerPage, skipOffstage: false), findsOneWidget);
    });

    testWidgets('opens and closes at once when animations are turned off',
        (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(_wrap(const MgaUtangPage()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aling Rosa'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));

      final ledger = find.byType(CustomerLedgerPage);
      expect(tester.getSize(ledger), tester.getSize(find.byType(MaterialApp)));

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Aling Rosa').hitTestable(), findsOneWidget);
    });
  });

  testWidgets('an invalid amount keeps the keyboard open', (tester) async {
    await tester.pumpWidget(_wrap(Scaffold(
      body: AddEntryForm(type: UtangType.debt, onSave: (_) async {}),
    )));
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Enter an amount greater than zero'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('the picker search stays in place as names narrow down',
      (tester) async {
    for (final name in ['Rosa', 'Berto', 'Nena']) {
      await insertCustomer(Customer(name: name));
    }
    await tester.pumpWidget(_wrap(Builder(
      builder: (context) => TextButton(
        onPressed: () => showPickCustomerSheet(context),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(find.text('Berto')).dy;
    final search = tester.getTopLeft(find.byType(TextField));

    await tester.enterText(find.byType(TextField), 'berto');
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(TextField)), search);
    expect(tester.getTopLeft(find.text('Berto')).dy, before);
  });

  testWidgets('a quick load never shows the spinner', (tester) async {
    double opacity() => tester.widget<Opacity>(find.byType(Opacity)).opacity;
    await tester.pumpWidget(_wrap(const DelayedSpinner()));
    await tester.pump(const Duration(milliseconds: 250));
    expect(opacity(), 0);
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacity(), 1);
  });

  testWidgets('nothing moves when the phone has animations turned off',
      (tester) async {
    final controller = ScrollController(initialScrollOffset: 2000);
    addTearDown(controller.dispose);
    await tester.pumpWidget(_wrap(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Scaffold(
        body: ListView.builder(
          controller: controller,
          itemExtent: 50,
          itemBuilder: (context, index) => Text('$index'),
        ),
        floatingActionButton: BackToTopButton(controller: controller),
      ),
    )));
    controller.jumpTo(2100);
    await tester.pump();
    await tester.tap(find.byType(FloatingActionButton));
    expect(controller.offset, 0);
  });

  group('findOnlyChange', () {
    int? changed(Map<int, String> before, Map<int, String> after) =>
        findOnlyChange(
          before: before.entries.toList(),
          after: after.entries.toList(),
          idOf: (item) => item.key,
          contentOf: (item) => item.value,
        );

    test('finds an added or an edited item', () {
      expect(changed({1: 'a'}, {1: 'a', 2: 'b'}), 2);
      expect(changed({1: 'a', 2: 'b'}, {1: 'x', 2: 'b'}), 1);
    });
    test('ignores deletions, no change, and several changes', () {
      expect(changed({1: 'a', 2: 'b'}, {1: 'a'}), isNull);
      expect(changed({1: 'a'}, {1: 'a'}), isNull);
      expect(changed({}, {1: 'a', 2: 'b'}), isNull);
    });
  });
}
