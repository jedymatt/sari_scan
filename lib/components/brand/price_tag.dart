import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/currency.dart';

/// A price on a gold label, like the tags on a store shelf.
class PriceTag extends StatelessWidget {
  const PriceTag(this.price, {super.key, this.large = false});

  final num price;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final style =
        large ? theme.textTheme.displaySmall : theme.textTheme.titleSmall;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(large ? 12 : 6),
      ),
      child: Padding(
        padding: large
            ? const EdgeInsets.symmetric(horizontal: 20, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          phpFormat.format(price),
          textAlign: TextAlign.center,
          style: style?.copyWith(
            color: colorScheme.onTertiaryContainer,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
