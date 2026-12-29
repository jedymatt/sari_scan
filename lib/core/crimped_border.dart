import 'dart:math' as math;

import 'package:flutter/material.dart';

enum _Crimp { bothInside, bottomOverhang, topOverhang }

/// The zigzag seal of a snack pack, as a shape for cards and bars.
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

  static const depth = 7.0;
  static const _toothWidth = 16.0;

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

  static int _toothCount(Rect rect) =>
      math.max(1, (rect.width / _toothWidth).round());

  /// Starts [path] at the left and runs right.
  static void _addTopTeeth(Path path, Rect rect, {required double valley}) {
    final width = rect.width / _toothCount(rect);
    path.moveTo(rect.left, valley);
    for (var x = 0; x < _toothCount(rect); x++) {
      path
        ..lineTo(rect.left + (x + 0.5) * width, valley - depth)
        ..lineTo(rect.left + (x + 1) * width, valley);
    }
  }

  /// Continues [path] from the right and runs left.
  static void _addBottomTeeth(Path path, Rect rect, {required double valley}) {
    final width = rect.width / _toothCount(rect);
    path.lineTo(rect.right, valley);
    for (var x = 0; x < _toothCount(rect); x++) {
      path
        ..lineTo(rect.right - (x + 0.5) * width, valley + depth)
        ..lineTo(rect.right - (x + 1) * width, valley);
    }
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
