import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/currency.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// Names a balance in words. A negative one means the customer overpaid.
String describeBalance(AppLocalizations l10n, double balance) {
  if (balance > 0) return phpFormat.format(balance);
  if (balance < 0) return l10n.storeOwesAmount(phpFormat.format(-balance));
  return l10n.settled;
}

/// A customer's balance in a list: red when they owe, blue otherwise.
class BalanceText extends StatelessWidget {
  const BalanceText(this.balance, {super.key});

  final double balance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Text(
      describeBalance(AppLocalizations.of(context)!, balance),
      style: theme.textTheme.titleMedium?.copyWith(
        fontSize: 18,
        color: balance > 0 ? colorScheme.error : colorScheme.secondary,
      ),
    );
  }
}
