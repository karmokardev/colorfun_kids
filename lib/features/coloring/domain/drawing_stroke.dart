import 'package:flutter/material.dart';

class DrawingStroke {
  const DrawingStroke({
    required this.points,
    required this.color,
    required this.size,
    required this.isEraser,
  });

  // A stroke owns this list. The editor appends points while the child drags;
  // keeping the same list avoids copying an entire long stroke every frame.
  final List<Offset> points;
  final Color color;
  final double size;
  final bool isEraser;

  /// Adds a meaningful point and returns whether the canvas needs repainting.
  ///
  /// Touch devices can send many nearly identical drag events. Ignoring points
  /// closer than one logical pixel keeps drawings smooth without building an
  /// unnecessarily large list in memory.
  bool addPoint(Offset point) {
    if (points.isNotEmpty && (points.last - point).distanceSquared < 1) {
      return false;
    }

    points.add(point);
    return true;
  }
}
