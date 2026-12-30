import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// Changes how many of a product are in the running total. Tapping the count
/// lets the seller type it, so ten of one item does not take ten taps.
///
/// Looks the same at zero, so that a quick second tap on plus cannot land on
/// something else.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.productName,
    required this.count,
    required this.onAdd,
    required this.onRemove,
    required this.onTypeCount,
  });

  static const _buttonSize = Size.square(56);
  static const _countSize = Size(96, 56);
  static const _gap = SizedBox(width: 12);

  final String productName;
  final int count;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onTypeCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          tooltip: l10n.removeOne(productName),
          onPressed: count == 0 ? null : onRemove,
          style: IconButton.styleFrom(fixedSize: _buttonSize),
          icon: const Icon(Icons.remove),
        ),
        _gap,
        Tooltip(
          message: l10n.howMany,
          child: OutlinedButton(
            onPressed: onTypeCount,
            style: OutlinedButton.styleFrom(
              fixedSize: _countSize,
              padding: EdgeInsets.zero,
              textStyle: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            child: Text('$count', semanticsLabel: l10n.itemCount(count)),
          ),
        ),
        _gap,
        IconButton.filled(
          tooltip: l10n.addOne(productName),
          onPressed: onAdd,
          style: IconButton.styleFrom(fixedSize: _buttonSize),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
