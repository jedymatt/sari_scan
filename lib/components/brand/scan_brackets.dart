import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The barcode corner brackets from the app icon, drawn around [child].
class ScanBrackets extends StatelessWidget {
  const ScanBrackets({
    super.key,
    required this.color,
    this.strokeWidth = 3,
    this.armLength = 14,
    this.child,
  });

  final Color color;
  final double strokeWidth;
  final double armLength;
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _BracketsPainter(color, strokeWidth, armLength),
        child: child,
      );
}

class _BracketsPainter extends CustomPainter {
  const _BracketsPainter(this.color, this.strokeWidth, this.armLength);

  final Color color;
  final double strokeWidth;
  final double armLength;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final arm = math.min(armLength, rect.shortestSide / 2);
    final path = Path();

    void corner(Offset at, double dx, double dy) => path
      ..moveTo(at.dx + dx * arm, at.dy)
      ..lineTo(at.dx, at.dy)
      ..lineTo(at.dx, at.dy + dy * arm);

    corner(rect.topLeft, 1, 1);
    corner(rect.topRight, -1, 1);
    corner(rect.bottomLeft, 1, -1);
    corner(rect.bottomRight, -1, -1);

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_BracketsPainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.armLength != armLength;
}
