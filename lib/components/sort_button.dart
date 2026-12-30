import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/brand_theme.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// Shows the current sort order and lets the user pick another.
class SortButton<T> extends StatelessWidget {
  const SortButton({
    super.key,
    required this.value,
    required this.labels,
    required this.onChanged,
  });

  final T value;
  final Map<T, String> labels;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerRight,
      heightFactor: 1,
      child: Semantics(
        // Otherwise it is read out as part of the text beside it.
        container: true,
        button: true,
        child: Material(
          color: colorScheme.secondaryContainer,
          borderRadius: BrandTheme.controlRadius,
          child: PopupMenuButton<T>(
            tooltip: AppLocalizations.of(context)!.sort,
            borderRadius: BrandTheme.controlRadius,
            onSelected: onChanged,
            itemBuilder: (context) => [
              for (final MapEntry(key: option, value: label) in labels.entries)
                PopupMenuItem(
                  value: option,
                  child: _SortOption(label: label, isSelected: option == value),
                ),
            ],
            child: _buildLabel(context),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSecondaryContainer;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.swap_vert, size: 20, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                labels[value]!,
                style: theme.textTheme.titleSmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortOption extends StatelessWidget {
  const _SortOption({required this.label, required this.isSelected});

  static const _checkSize = 20.0;

  final String label;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Semantics(
      selected: isSelected,
      child: Row(
        children: [
          SizedBox(
            width: _checkSize,
            child: isSelected
                ? Icon(Icons.check, size: _checkSize, color: color)
                : null,
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              label,
              style: isSelected
                  ? TextStyle(color: color, fontWeight: FontWeight.w700)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
