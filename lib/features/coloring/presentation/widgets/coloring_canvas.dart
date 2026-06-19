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
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFE7A3), width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x220D5C7A),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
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
