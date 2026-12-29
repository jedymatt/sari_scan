import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sari_scan/core/amount.dart';
import 'package:sari_scan/core/running_total.dart';
import 'package:sari_scan/core/scan_picker.dart';
import 'package:sari_scan/core/search.dart';
import 'package:sari_scan/models.dart';

Barcode _barcodeAt(String value, double x) => Barcode(
      rawValue: value,
      corners: [Offset(x - 5, 45), Offset(x + 5, 45), Offset(x + 5, 55)],
    );

UtangEntry _entry(UtangType type, double amount) =>
    UtangEntry(customerId: 1, type: type, amount: amount);

void main() {
  group('parseAmount', () {
    test('accepts thousands separators', () {
      expect(parseAmount('1,250.50'), 1250.5);
      expect(parseAmount(' 1,000,000 '), 1000000);
    });
    test('rejects a comma that is not a thousands separator', () {
      expect(parseAmount('1,5'), isNull);
    });
    test('rounds below a centavo to zero, which is not a valid amount', () {
      expect(isValidAmount(parseAmount('0.001')!), isFalse);
    });
    test('a barcode number typed as an amount is not valid', () {
      expect(isValidAmount(parseAmount('4800361410816')!), isFalse);
      expect(isValidAmount(parseAmount('1e300')!), isFalse);
    });
    test('the largest allowed amount is valid', () {
      expect(isValidAmount(maxAmount), isTrue);
      expect(isValidAmount(maxAmount + 0.01), isFalse);
    });
  });

  group('searchItems', () {
    const items = ['Diet Coke', 'Lucky Me Pancit Canton', 'Coke Mismo'];
    List<String> search(String query) =>
        searchItems(items, query, textOf: (item) => item);

    test('ignores a trailing space and puts prefix matches first', () {
      expect(search('coke '), ['Coke Mismo', 'Diet Coke']);
    });
    test('matches words in any order', () {
      expect(search('canton lucky'), ['Lucky Me Pancit Canton']);
    });
  });

  test('runningBalances gives the balance after each entry, newest first', () {
    expect(
      runningBalances([
        _entry(UtangType.debt, 64.5),
        _entry(UtangType.payment, 100),
        _entry(UtangType.debt, 250),
      ]),
      [214.5, 150, 250],
    );
  });

  group('current debt', () {
    UtangEntry on(int day, UtangType type, double amount) => UtangEntry(
        customerId: 1,
        type: type,
        amount: amount,
        createdAt: DateTime(2026, 1, day));

    test('starts after the last time it was settled', () {
      final entries = [
        on(9, UtangType.debt, 20),
        on(8, UtangType.debt, 30),
        on(5, UtangType.payment, 100),
        on(1, UtangType.debt, 100),
      ];
      expect(currentEntryCount(entries), 2);
    });
    test('covers every entry once settled', () {
      final entries = [
        on(5, UtangType.payment, 100),
        on(1, UtangType.debt, 100),
      ];
      expect(currentEntryCount(entries), 2);
    });
    test('handles no entries and one entry', () {
      expect(currentEntryCount([]), 0);
      expect(currentEntryCount([on(3, UtangType.debt, 5)]), 1);
    });
  });

  test('RunningTotal adds up, follows price changes and drops deleted items',
      () {
    final kopiko = Product(id: 1, name: 'Kopiko', price: 16, barcode: '1');
    final pancit = Product(id: 2, name: 'Pancit', price: 18.5, barcode: '2');
    final total = RunningTotal()..updateProducts([kopiko, pancit]);
    total
      ..addOne(kopiko)
      ..addOne(kopiko)
      ..addOne(pancit);
    expect(total.amount, 50.5);
    expect(total.itemCount, 3);
    expect(total.summary, '2 Kopiko, 1 Pancit');

    total.updateProducts([kopiko.copyWith(price: 17)]);
    expect(total.amount, 34);

    total
      ..removeOne(kopiko)
      ..removeOne(kopiko);
    expect(total.isEmpty, isTrue);
  });

  group('pickBarcode', () {
    final capture = BarcodeCapture(
      size: const Size(100, 100),
      barcodes: [_barcodeAt('edge', 10), _barcodeAt('middle', 52)],
    );
    test('takes the barcode nearest the center', () {
      expect(pickBarcode(capture), 'middle');
    });
    test('stays with the current barcode while it is in view', () {
      expect(pickBarcode(capture, current: 'edge'), 'edge');
    });
  });
}
