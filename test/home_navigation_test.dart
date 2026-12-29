import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/database.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/pages/home_page.dart';
import 'package:sari_scan/pages/mga_utang/mga_utang_page.dart';
import 'package:sari_scan/pages/product_management/products_page.dart';

void main() {
  setUp(() {
    setDatabaseForTesting(AppDatabase.forTesting(NativeDatabase.memory()));
  });

  tearDown(resetDatabaseForTesting);

  testWidgets(
      'the Mga Utang tab opens MgaUtangPage and back returns to Products',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomePage(),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(ProductsPage), findsOneWidget);
    expect(find.byType(MgaUtangPage), findsNothing);

    await tester.tap(find.text('Mga Utang'));
    await tester.pumpAndSettle();

    expect(find.byType(MgaUtangPage), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ProductsPage), findsOneWidget);
  });
}
