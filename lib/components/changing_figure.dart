import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/motion.dart';

/// Nudges [child] into place when [value] changes. The new figure is fully
/// visible from its first frame and never overlaps the old one.
class ChangingFigure extends StatelessWidget {
  const ChangingFigure({super.key, required this.value, required this.child});

  static const _start = Offset(0, 0.15);

  final double value;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final position = Tween(begin: _start, end: Offset.zero);

    return AnimatedSwitcher(
      duration: Motion.of(context, Motion.standard),
      reverseDuration: Duration.zero,
      switchInCurve: Motion.curve,
      transitionBuilder: (child, animation) => SlideTransition(
        position: position.animate(animation),
        child: child,
      ),
      child: KeyedSubtree(key: ValueKey(value), child: child),
    );
  }
}
