import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/crimped_border.dart';

/// A bottom bar that keeps a screen's main actions within thumb reach.
class ThumbBar extends StatelessWidget {
  const ThumbBar({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CrimpedBorder.topOverhang(),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: child,
        ),
      ),
    );
  }
}
