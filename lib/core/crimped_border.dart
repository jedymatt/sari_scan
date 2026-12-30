import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum _Crimp { bothInside, bottomOverhang, topOverhang }

/// The soft zigzag seal of a snack pack, as a shape for cards and bars.
///
/// The overhang variants draw their teeth outside the bounds, so a bar gets
/// the edge without losing any of its height.
class CrimpedBorder extends ShapeBorder {
  /// Crimps the top and bottom, with the teeth cut inside the bounds.
  const CrimpedBorder() : _crimp = _Crimp.bothInside;

  /// For headers: a straight top, teeth hanging below.
  const CrimpedBorder.bottomOverhang() : _crimp = _Crimp.bottomOverhang;

  /// For bottom bars: teeth rising above, a straight bottom.
  const CrimpedBorder.topOverhang() : _crimp = _Crimp.topOverhang;

  // Same proportions as the crimped ends of the app icon.
  static const depth = 6.0;
  static const _toothWidth = 24.0;

  /// How much of each side is rounded off: 0 is a sharp zigzag, 0.5 a wave.
  static const _softness = 0.32;

  final _Crimp _crimp;

  @override
  EdgeInsetsGeometry get dimensions => _crimp == _Crimp.bothInside
      ? const EdgeInsets.symmetric(vertical: depth)
      : EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final path = Path();
    switch (_crimp) {
      case _Crimp.bothInside:
        _addTopTeeth(path, rect, valley: rect.top + depth);
        _addBottomTeeth(path, rect, valley: rect.bottom - depth);
      case _Crimp.bottomOverhang:
        path
          ..moveTo(rect.left, rect.top)
          ..lineTo(rect.right, rect.top);
        _addBottomTeeth(path, rect, valley: rect.bottom);
      case _Crimp.topOverhang:
        _addTopTeeth(path, rect, valley: rect.top);
        path
          ..lineTo(rect.right, rect.bottom)
          ..lineTo(rect.left, rect.bottom);
    }
    return path..close();
  }

  /// Starts [path] at the left and runs right.
  static void _addTopTeeth(Path path, Rect rect, {required double valley}) {
    path.moveTo(rect.left, valley);
    _addTeeth(
      path,
      from: Offset(rect.left, valley),
      to: Offset(rect.right, valley),
      tipOffset: -depth,
    );
  }

  /// Continues [path] from the right and runs left.
  static void _addBottomTeeth(Path path, Rect rect, {required double valley}) {
    path.lineTo(rect.right, valley);
    _addTeeth(
      path,
      from: Offset(rect.right, valley),
      to: Offset(rect.left, valley),
      tipOffset: depth,
    );
  }

  static void _addTeeth(
    Path path, {
    required Offset from,
    required Offset to,
    required double tipOffset,
  }) {
    final toothCount =
        math.max(1, ((to.dx - from.dx).abs() / _toothWidth).round());
    final lastIndex = toothCount * 2;
    Offset pointAt(int index) =>
        Offset.lerp(from, to, index / lastIndex)! +
        Offset(0, index.isOdd ? tipOffset : 0);

    for (var index = 1; index < lastIndex; index++) {
      final corner = pointAt(index);
      final curveStart = Offset.lerp(corner, pointAt(index - 1), _softness)!;
      final curveEnd = Offset.lerp(corner, pointAt(index + 1), _softness)!;
      path
        ..lineTo(curveStart.dx, curveStart.dy)
        ..quadraticBezierTo(corner.dx, corner.dy, curveEnd.dx, curveEnd.dy);
    }
    path.lineTo(to.dx, to.dy);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) =>
      other is CrimpedBorder && other._crimp == _crimp;

  @override
  int get hashCode => _crimp.hashCode;
}
