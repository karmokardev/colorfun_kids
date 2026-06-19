import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:colorfun_kids/app/color_fun_kids_app.dart';
import 'package:colorfun_kids/core/storage/app_preferences.dart';
import 'package:colorfun_kids/core/theme/app_theme.dart';
import 'package:colorfun_kids/features/coloring/domain/drawing_stroke.dart';
import 'package:colorfun_kids/features/coloring/presentation/coloring_screen.dart';
import 'package:colorfun_kids/features/coloring/presentation/widgets/brush_size_selector.dart';
import 'package:colorfun_kids/features/coloring/presentation/widgets/color_palette.dart';
import 'package:colorfun_kids/features/coloring/presentation/widgets/coloring_canvas.dart';
import 'package:colorfun_kids/features/gallery/data/coloring_image_data_source.dart';
import 'package:colorfun_kids/features/home/presentation/home_screen.dart';

void main() {
  test('stores stars, sound preference, and artwork paths', () async {
    SharedPreferences.setMockInitialValues({});
    const preferences = AppPreferences();

    expect(await preferences.getStars(), 0);
    expect(await preferences.addStars(10), 10);
    expect(await preferences.addStars(5), 15);

    expect(await preferences.isSoundEnabled(), isTrue);
    await preferences.setSoundEnabled(false);
    expect(await preferences.isSoundEnabled(), isFalse);

    await preferences.addSavedArtworkPath('/tmp/artwork.png');
    expect(await preferences.getSavedArtworkPaths(), ['/tmp/artwork.png']);
  });

  test('every configured JPG asset can be decoded', () async {
    const dataSource = ColoringImageDataSource();

    for (final image in dataSource.getImages()) {
      final ByteData data = await rootBundle.load(image.assetPath);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      final frame = await codec.getNextFrame();

      expect(frame.image.width, 1024);
      expect(frame.image.height, 1024);

      frame.image.dispose();
      codec.dispose();
    }
  });

  test('drawing stroke filters duplicate pointer events', () {
    final stroke = DrawingStroke(
      points: [const Offset(10, 10)],
      color: coloringPalette.first.color,
      size: BrushSizeSelector.sizes.first,
      isEraser: false,
    );

    expect(stroke.addPoint(const Offset(10.5, 10.5)), isFalse);
    expect(stroke.addPoint(const Offset(14, 10)), isTrue);
    expect(stroke.points, hasLength(2));
  });

  testWidgets('home and editor fit phone and tablet layouts', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const dataSource = ColoringImageDataSource();

    for (final size in const [
      Size(320, 640),
      Size(390, 844),
      Size(768, 1024),
      Size(1280, 800),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: HomeScreen()),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Home at $size');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ColoringScreen(image: dataSource.getImages().first),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Editor at $size');
    }
  });

  testWidgets('color, brush, eraser, undo, and clear controls update strokes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'sound_enabled': false});
    const dataSource = ColoringImageDataSource();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ColoringScreen(image: dataSource.getImages().first),
      ),
    );
    await tester.pumpAndSettle();

    final canvas = find.byType(ColoringCanvas);
    final drawingSurface = find.descendant(
      of: canvas,
      matching: find.byType(GestureDetector),
    );

    // Every palette control updates both its selected state and new strokes.
    for (final paletteColor in coloringPalette) {
      await tester.tap(find.bySemanticsLabel(paletteColor.name));
      await tester.drag(drawingSurface, const Offset(60, 0));
      await tester.pump();

      final strokes = tester.widget<ColoringCanvas>(canvas).strokes;
      expect(strokes.last.color, paletteColor.color);
      expect(strokes.last.isEraser, isFalse);
    }

    // Exercise each available brush size, including the small, medium, and
    // large choices shown in the child-facing editor.
    for (final size in BrushSizeSelector.sizes) {
      await tester.tap(find.bySemanticsLabel('Brush size ${size.round()}'));
      await tester.drag(drawingSurface, const Offset(60, 0));
      await tester.pump();
      expect(tester.widget<ColoringCanvas>(canvas).strokes.last.size, size);
    }

    await tester.tap(find.text('Eraser'));
    await tester.drag(drawingSurface, const Offset(60, 0));
    await tester.pump();
    var strokes = tester.widget<ColoringCanvas>(canvas).strokes;
    expect(strokes.last.isEraser, isTrue);

    await tester.tap(find.bySemanticsLabel('Red'));
    await tester.drag(drawingSurface, const Offset(60, 0));
    await tester.pump();
    strokes = tester.widget<ColoringCanvas>(canvas).strokes;
    expect(strokes.last.isEraser, isFalse);
    expect(strokes.last.color, coloringPalette.first.color);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(tester.widget<ColoringCanvas>(canvas).strokes, hasLength(15));

    await tester.tap(find.text('Clear'));
    await tester.pump();
    expect(tester.widget<ColoringCanvas>(canvas).strokes, isEmpty);
  });

  testWidgets('navigates from home to coloring screen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'stars': 0,
      'sound_enabled': false,
      'saved_artwork_paths': <String>[],
    });

    await tester.pumpWidget(const ColorFunKidsApp());

    expect(find.text('ColorFun Kids'), findsOneWidget);
    expect(find.text('Tap. Paint. Smile.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.text('Let’s make art!'), findsOneWidget);

    await tester.tap(find.text('Start Coloring'));
    await tester.pumpAndSettle();

    expect(find.text('Choose Fun'), findsOneWidget);
    expect(find.text('Birds'), findsOneWidget);

    await tester.tap(find.text('Birds'));
    await tester.pumpAndSettle();

    expect(find.text('Pick a birds picture'), findsOneWidget);
    expect(find.text('Bird'), findsOneWidget);

    await tester.tap(find.text('Bird'));
    await tester.pumpAndSettle();

    expect(find.text('Colors'), findsOneWidget);
    expect(find.text('Brush'), findsOneWidget);
    expect(find.text('Eraser'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Clear'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });
}
