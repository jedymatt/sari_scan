import 'package:flutter/material.dart';
import 'package:sari_scan/components/form_sheet.dart';
import 'package:sari_scan/core/brand_theme.dart';
import 'package:sari_scan/core/currency.dart';
import 'package:sari_scan/core/running_total.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// Shows the items in [total]. Resolves to true when the user wants to list
/// them as an utang.
Future<bool?> showRunningTotalSheet(BuildContext context, RunningTotal total) =>
    showFormSheet(context, form: RunningTotalView(total: total));

class RunningTotalView extends StatelessWidget {
  const RunningTotalView({super.key, required this.total});

  final RunningTotal total;

  void _removeOne(BuildContext context, TotalLine line) {
    total.removeOne(line.product);
    if (total.isEmpty) Navigator.of(context).pop();
  }

  void _clear(BuildContext context) {
    total.clear();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: total,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(l10n.total),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              phpFormat.format(total.amount),
              style: theme.textTheme.displayMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 8),
          for (final line in total.lines) _buildLine(context, line),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: BrandTheme.chiliButton(theme.colorScheme),
            child: Text(l10n.listAsUtang),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _clear(context),
            child: Text(l10n.clearTotal),
          ),
        ],
      ),
    );
  }

  Widget _buildLine(BuildContext context, TotalLine line) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final (:product, :count) = line;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.name, style: theme.textTheme.titleMedium),
              Text(phpFormat.format(product.price * count)),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.removeOne(product.name),
          onPressed: () => _removeOne(context, line),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text('$count', style: theme.textTheme.titleMedium),
        IconButton(
          tooltip: l10n.addOne(product.name),
          onPressed: () => total.addOne(product),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
