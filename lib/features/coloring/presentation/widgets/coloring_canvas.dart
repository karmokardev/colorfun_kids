import 'package:flutter/material.dart';

import '../../domain/drawing_stroke.dart';
import 'drawing_painter.dart';

class ColoringCanvas extends StatelessWidget {
  const ColoringCanvas({
    super.key,
    required this.assetPath,
    required this.strokes,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
  });

  final String assetPath;
  final List<DrawingStroke> strokes;
  final ValueChanged<Offset> onPanStart;
  final ValueChanged<Offset> onPanUpdate;
  final VoidCallback onPanEnd;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final pixelRatio = MediaQuery.devicePixelRatioOf(context);
                  final cacheWidth = constraints.maxWidth.isFinite
                      ? (constraints.maxWidth * pixelRatio).round()
                      : null;

                  return Image.asset(
                    assetPath,
                    fit: BoxFit.contain,
                    cacheWidth: cacheWidth,
                    filterQuality: FilterQuality.medium,
                  );
                },
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) => onPanStart(details.localPosition),
                onPanUpdate: (details) => onPanUpdate(details.localPosition),
                onPanEnd: (_) => onPanEnd(),
                onPanCancel: onPanEnd,
                child: CustomPaint(
                  painter: DrawingPainter(strokes: strokes),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
