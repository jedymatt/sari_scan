import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/motion.dart';

/// Closes [child] in on the package each time a scanned product is found.
class SnapOnFound extends StatefulWidget {
  const SnapOnFound({super.key, required this.foundCode, required this.child});

  /// The barcode of the product on screen, or null when there is none.
  final String? foundCode;
  final Widget child;

  @override
  State<SnapOnFound> createState() => _SnapOnFoundState();
}

class _SnapOnFoundState extends State<SnapOnFound>
    with SingleTickerProviderStateMixin {
  static const _openScale = 1.06;

  late final _snap =
      AnimationController(vsync: this, duration: Motion.standard, value: 1);
  late final _scale = Tween(begin: _openScale, end: 1.0)
      .animate(CurvedAnimation(parent: _snap, curve: Motion.curve));

  @override
  void didUpdateWidget(SnapOnFound oldWidget) {
    super.didUpdateWidget(oldWidget);
    final foundAnother =
        widget.foundCode != null && widget.foundCode != oldWidget.foundCode;
    if (foundAnother && !Motion.isOff(context)) _snap.forward(from: 0);
  }

  @override
  void dispose() {
    _snap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: ScaleTransition(scale: _scale, child: widget.child),
      );
}
