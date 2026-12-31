import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Dashed pill outline, painted over its child. Flutter has no dashed border.
class DashedPillPainter extends CustomPainter {
  const DashedPillPainter(this.color);

  static const _width = 2.0;
  static const _dash = 6.0;
  static const _gap = 4.0;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_width / 2);
    final path = Path()
      ..addRRect(
        RRect.fromRectXY(rect, rect.shortestSide / 2, rect.shortestSide / 2),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += _dash + _gap) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + _dash, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(DashedPillPainter old) => old.color != color;
}
