import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/mga_utang/add_entry_sheet.dart';

Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

Future<void> _ignore(EntryDraft draft) async {}

void main() {
  testWidgets('shows validation error when amount is empty', (tester) async {
    await tester.pumpWidget(
        _wrap(const AddEntryForm(type: UtangType.debt, onSave: _ignore)));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text('Please enter an amount'), findsOneWidget);
  });

  testWidgets('rejects a zero amount', (tester) async {
    await tester.pumpWidget(
        _wrap(const AddEntryForm(type: UtangType.debt, onSave: _ignore)));
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text('Enter an amount greater than zero'), findsOneWidget);
  });

  testWidgets('rejects a negative amount', (tester) async {
    await tester.pumpWidget(
        _wrap(const AddEntryForm(type: UtangType.debt, onSave: _ignore)));
    await tester.enterText(find.byType(TextFormField).first, '-5');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text('Enter an amount greater than zero'), findsOneWidget);
  });

  testWidgets('rejects NaN pasted into the amount field', (tester) async {
    await tester.pumpWidget(
        _wrap(const AddEntryForm(type: UtangType.debt, onSave: _ignore)));
    await tester.enterText(find.byType(TextFormField).first, 'NaN');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text('Enter an amount greater than zero'), findsOneWidget);
  });

  testWidgets('rejects Infinity pasted into the amount field', (tester) async {
    await tester.pumpWidget(
        _wrap(const AddEntryForm(type: UtangType.debt, onSave: _ignore)));
    await tester.enterText(find.byType(TextFormField).first, 'Infinity');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text('Enter ₱9,999,999.99 or less'), findsOneWidget);
  });

  testWidgets('keeps the sheet and the typed amount when saving fails',
      (tester) async {
    await tester.pumpWidget(_wrap(AddEntryForm(
      type: UtangType.debt,
      onSave: (_) async => throw StateError('disk full'),
    )));
    await tester.enterText(find.byType(TextFormField).first, '50');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isStateError);

    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);
  });

  testWidgets('a bayad is for the full balance unless changed', (tester) async {
    EntryDraft? saved;
    await tester.pumpWidget(_wrap(AddEntryForm(
      type: UtangType.payment,
      balance: 214.5,
      onSave: (draft) async => saved = draft,
    )));
    expect(find.text('Balance after: Settled'), findsOneWidget);
    await tester.tap(find.text('Paid in full ₱214.50'));
    await tester.pumpAndSettle();
    expect(saved?.amount, 214.5);
  });

  testWidgets('a partial bayad saves the typed amount', (tester) async {
    EntryDraft? saved;
    await tester.pumpWidget(_wrap(AddEntryForm(
      type: UtangType.payment,
      balance: 214.5,
      onSave: (draft) async => saved = draft,
    )));
    await tester.enterText(find.byType(TextFormField).first, '100');
    await tester.pump();
    expect(find.text('Balance after: ₱114.50'), findsOneWidget);
    await tester.tap(find.text('Save payment'));
    await tester.pumpAndSettle();
    expect(saved?.amount, 100);
  });

  testWidgets('a bayad starts empty when nothing is owed', (tester) async {
    await tester.pumpWidget(
        _wrap(const AddEntryForm(type: UtangType.payment, onSave: _ignore)));
    await tester.tap(find.text('Save payment'));
    await tester.pump();
    expect(find.text('Please enter an amount'), findsOneWidget);
  });

  testWidgets('shows what the store owes after an overpayment', (tester) async {
    await tester.pumpWidget(_wrap(const AddEntryForm(
      type: UtangType.payment,
      balance: 100,
      onSave: _ignore,
    )));
    await tester.enterText(find.byType(TextFormField).first, '1,500');
    await tester.pump();
    expect(find.text('Balance after: Store owes ₱1,400.00'), findsOneWidget);
  });
}
