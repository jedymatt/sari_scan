import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/crimped_border.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// The snack-pack card over the camera. It stays until [onClose] is tapped or
/// something else is scanned.
class ScanResultCard extends StatelessWidget {
  const ScanResultCard({
    super.key,
    required this.children,
    this.onClose,
    this.onEdit,
  });

  static const _margin = 16.0;
  static const _maxWidth = 480.0;

  /// The most room the card takes from the side of a wide screen.
  static const outerWidth = _maxWidth + 2 * _margin;
  static const _padding = 24.0;
  static const _buttonInset = 4.0;

  /// Lines the buttons up with a one-line title.
  static const _buttonTop = 14.0;

  /// What a title needs on both sides to stay clear of the buttons.
  static const titlePadding = EdgeInsets.symmetric(
    horizontal: _buttonInset + kMinInteractiveDimension - _padding,
  );

  /// Includes room for the teeth of the bar below.
  static const bottomMargin = _margin + CrimpedBorder.depth;

  final List<Widget> children;
  final VoidCallback? onClose;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding:
          const EdgeInsets.fromLTRB(_margin, _margin, _margin, bottomMargin),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Material(
          color: colorScheme.surfaceContainerLow,
          elevation: 8,
          shape: const CrimpedBorder(),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(_padding),
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: children,
                  ),
                ),
              ),
              if (onEdit != null)
                Positioned(
                  top: _buttonTop,
                  left: _buttonInset,
                  child: IconButton(
                    tooltip: l10n.editProduct,
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ),
              if (onClose != null)
                Positioned(
                  top: _buttonTop,
                  right: _buttonInset,
                  child: IconButton(
                    tooltip: l10n.close,
                    onPressed: onClose,
                    icon: const Icon(Icons.close),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
