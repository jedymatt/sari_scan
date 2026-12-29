import 'dart:ui';

import 'package:mobile_scanner/mobile_scanner.dart';

/// Picks which barcode in [capture] the user means.
///
/// Stays with [current] while it is in view, so a neighboring pack cannot
/// swap the price on screen. Otherwise takes the one nearest the center.
String? pickBarcode(BarcodeCapture capture, {String? current}) {
  final readable =
      capture.barcodes.where((barcode) => barcode.rawValue != null).toList();
  if (readable.isEmpty) return null;
  if (readable.any((barcode) => barcode.rawValue == current)) return current;

  final center = capture.size.center(Offset.zero);
  double distance(Barcode barcode) {
    if (barcode.corners.isEmpty) return double.infinity;
    final middle = barcode.corners.reduce((a, b) => a + b) /
        barcode.corners.length.toDouble();
    return (middle - center).distance;
  }

  return readable.reduce((a, b) => distance(b) < distance(a) ? b : a).rawValue;
}
