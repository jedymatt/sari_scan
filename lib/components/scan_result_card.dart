import 'package:flutter/material.dart';
import 'package:sari_scan/core/crimped_border.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// The snack-pack card over the camera. It stays until [onClose] is tapped or
/// something else is scanned.
class ScanResultCard extends StatelessWidget {
  const ScanResultCard({super.key, required this.children, this.onClose});

  static const _margin = 16.0;

  /// Includes room for the teeth of the bar below.
  static const bottomMargin = _margin + CrimpedBorder.depth;

  final List<Widget> children;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding:
          const EdgeInsets.fromLTRB(_margin, _margin, _margin, bottomMargin),
      child: Material(
        color: colorScheme.surfaceContainerLow,
        elevation: 8,
        shape: const CrimpedBorder(),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              child: Semantics(
                liveRegion: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: children,
                ),
              ),
            ),
            if (onClose != null)
              Positioned(
                top: CrimpedBorder.depth,
                right: 0,
                child: IconButton(
                  tooltip: AppLocalizations.of(context)!.close,
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
