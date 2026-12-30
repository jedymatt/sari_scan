import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/components/product_detail_overlay_content.dart';
import 'package:sari_scan/core/brand_theme.dart';
import 'package:sari_scan/core/running_total.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/running_total_sheet.dart';

final _kopiko = Product(id: 1, name: 'Kopiko', price: 16, barcode: '1');

Widget _wrap(Widget child, {double textScale = 1}) => MaterialApp(
      theme: BrandTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: Scaffold(body: child),
      ),
    );

void main() {
  late RunningTotal total;
  setUp(() => total = RunningTotal()..updateProducts([_kopiko]));

  Widget card() => ListenableBuilder(
        listenable: total,
        builder: (context, _) => ProductDetailOverlayContent(
          productName: _kopiko.name,
          price: _kopiko.price,
          count: total.countOf(_kopiko),
          onAdd: () => total.addOne(_kopiko),
          onRemove: () => total.removeOne(_kopiko),
          onTypeCount: () {},
          onEdit: () {},
          onClose: () {},
        ),
      );

  testWidgets('plus and minus change the count without moving anything',
      (tester) async {
    await tester.pumpWidget(_wrap(card()));
    final plus = tester.getRect(find.byIcon(Icons.add));
    final cardBefore = tester.getRect(find.byType(ProductDetailOverlayContent));
    await tester.tap(find.byIcon(Icons.remove));
    expect(total.isEmpty, isTrue);

    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(tester.getRect(find.byIcon(Icons.add)), plus);
    expect(
        tester.getRect(find.byType(ProductDetailOverlayContent)), cardBefore);

    await tester.tap(find.byIcon(Icons.remove));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('a long name keeps the edit and close buttons apart',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var editCount = 0;
    await tester.pumpWidget(_wrap(
      ProductDetailOverlayContent(
        productName: 'Lucky Me Pancit Canton Extra Hot Chili Flavor 80g',
        price: 18,
        count: RunningTotal.maxCount,
        onAdd: () {},
        onRemove: () {},
        onTypeCount: () {},
        onEdit: () => editCount++,
        onClose: () {},
      ),
      textScale: 1.5,
    ));
    expect(tester.takeException(), isNull);
    final edit = tester.getRect(find.byTooltip('Edit product'));
    final close = tester.getRect(find.byTooltip('Close'));
    expect(edit.overlaps(close), isFalse);
    await tester.tap(find.byTooltip('Edit product'));
    expect(editCount, 1);
  });

  Future<void> openTotal(WidgetTester tester) async {
    await tester.pumpWidget(_wrap(Builder(
      builder: (context) => TextButton(
        onPressed: () => showRunningTotalSheet(context, total),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> openCount(WidgetTester tester, String count) async {
    await tester.tap(find.widgetWithText(OutlinedButton, count));
    await tester.pumpAndSettle();
  }

  testWidgets('typing 10 replaces the count', (tester) async {
    total.addOne(_kopiko);
    await openTotal(tester);
    await openCount(tester, '1');
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.selection.textInside('1'), '1');

    await tester.enterText(find.byType(TextField), '10');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(total.itemCount, 10);
  });

  testWidgets('an empty count cannot be saved, and closing keeps the old one',
      (tester) async {
    total.setCount(_kopiko, 3);
    await openTotal(tester);
    await openCount(tester, '3');
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.byTooltip('Close').last);
    await tester.pumpAndSettle();
    expect(total.itemCount, 3);
  });

  testWidgets('typing zero removes the item and closes the empty total',
      (tester) async {
    total.addOne(_kopiko);
    await openTotal(tester);
    await openCount(tester, '1');
    await tester.enterText(find.byType(TextField), '0');
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(total.isEmpty, isTrue);
    expect(find.byType(RunningTotalView), findsNothing);
  });

  test('a count never goes past the limit', () {
    total
      ..setCount(_kopiko, RunningTotal.maxCount)
      ..addOne(_kopiko);
    expect(total.itemCount, RunningTotal.maxCount);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    total.setCount(_kopiko, RunningTotal.maxCount);
    await tester.pumpWidget(_wrap(card(), textScale: 2));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(_wrap(
      SingleChildScrollView(child: RunningTotalView(total: total)),
      textScale: 2,
    ));
    expect(tester.takeException(), isNull);
  });
}
