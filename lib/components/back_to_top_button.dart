import 'package:flutter/material.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// Returns a long list to its start. Shows once more than a screen of it has
/// been scrolled past.
class BackToTopButton extends StatelessWidget {
  const BackToTopButton({super.key, required this.controller});

  static const _scrollDuration = Duration(milliseconds: 300);

  final ScrollController controller;

  bool get _isFarDown {
    if (!controller.hasClients) return false;
    final position = controller.position;
    return position.hasContentDimensions &&
        position.pixels > position.viewportDimension;
  }

  void _scrollToTop(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return controller.jumpTo(0);
    controller.animateTo(0, duration: _scrollDuration, curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!_isFarDown) return const SizedBox.shrink();
        return FloatingActionButton.small(
          // Both home tabs have one, and two heroes cannot share a tag.
          heroTag: null,
          tooltip: AppLocalizations.of(context)!.backToTop,
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          onPressed: () => _scrollToTop(context),
          child: const Icon(Icons.arrow_upward),
        );
      },
    );
  }
}
