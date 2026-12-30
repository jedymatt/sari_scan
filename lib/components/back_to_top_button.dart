import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/motion.dart';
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
    // Still tappable while it fades out, when the list may be gone.
    if (!controller.hasClients) return;
    if (Motion.isOff(context)) return controller.jumpTo(0);
    controller.animateTo(0, duration: _scrollDuration, curve: Motion.curve);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => AnimatedSwitcher(
        duration: Motion.of(context, Motion.quick),
        switchInCurve: Motion.curve,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: _isFarDown ? _buildButton(context) : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FloatingActionButton.small(
      // Both home tabs have one, and two heroes cannot share a tag.
      heroTag: null,
      tooltip: AppLocalizations.of(context)!.backToTop,
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      onPressed: () => _scrollToTop(context),
      child: const Icon(Icons.arrow_upward),
    );
  }
}
