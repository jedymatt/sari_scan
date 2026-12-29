import 'package:sari_scan/models.dart';

final _groupedThousands = RegExp(r'^\d{1,3}(,\d{3})+(\.\d*)?$');

/// Reads a typed peso amount, rounded to whole centavos. Accepts "1,250.50".
/// Returns null when [text] is not a number.
double? parseAmount(String text) {
  final trimmed = text.trim();
  final plain = _groupedThousands.hasMatch(trimmed)
      ? trimmed.replaceAll(',', '')
      : trimmed;
  final amount = double.tryParse(plain);
  if (amount == null || !amount.isFinite) return amount;
  return roundToCentavos(amount);
}

/// Whether [amount] can be a price or a ledger entry. NaN and infinity parse
/// as numbers but are not money.
bool isValidAmount(double amount) => amount.isFinite && amount > 0;

/// Formats [amount] for editing: "18" or "18.50", without a peso sign.
String editableAmount(num amount) => amount == amount.roundToDouble()
    ? amount.toStringAsFixed(0)
    : amount.toStringAsFixed(2);
