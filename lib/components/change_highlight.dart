import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/motion.dart';

/// The id of the one item that is new or different in [after], or null when
/// none or several are.
int? findOnlyChange<T>({
  required List<T> before,
  required List<T> after,
  required int Function(T item) idOf,
  required Object Function(T item) contentOf,
}) {
  final contentBefore = {
    for (final item in before) idOf(item): contentOf(item),
  };
  final changed = after
      .where((item) => contentBefore[idOf(item)] != contentOf(item))
      .take(2)
      .toList();
  return changed.length == 1 ? idOf(changed.single) : null;
}

/// Lets a list page briefly tint the row that was just added or changed.
mixin ChangeHighlight<W extends StatefulWidget>
    on State<W>, SingleTickerProviderStateMixin<W> {
  static const strongestTint = 0.3;

  // Most of this is spent holding still while a sheet or page closes over the
  // list; only the last part fades.
  static const _duration = Duration(milliseconds: 900);
  static const _fadeOut = Interval(0.65, 1);

  late final _highlight =
      AnimationController(vsync: this, duration: _duration, value: 1);
  late final _fade = _highlight.drive(CurveTween(curve: _fadeOut));
  int? _highlightedId;

  @override
  void dispose() {
    _highlight.dispose();
    super.dispose();
  }

  void highlightRow(int? id) {
    if (id == null || Motion.isOff(context)) return;
    setState(() => _highlightedId = id);
    _highlight.forward(from: 0);
  }

  /// Wraps every row, not only the tinted one, so that a tint starting or
  /// ending never rebuilds a row that is being tapped.
  Widget highlightable({required int id, required Widget row}) {
    final gold = Theme.of(context).colorScheme.tertiaryContainer;
    final fade = id == _highlightedId ? _fade : kAlwaysCompleteAnimation;

    return AnimatedBuilder(
      animation: fade,
      builder: (context, child) => ColoredBox(
        color: gold.withValues(alpha: strongestTint * (1 - fade.value)),
        child: child,
      ),
      child: row,
    );
  }
}
