import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../core/navigation/fun_page_route.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../gallery/domain/coloring_image.dart';
import '../../rewards/domain/reward_result.dart';
import '../../rewards/presentation/reward_screen.dart';
import '../data/artwork_save_service.dart';
import '../domain/drawing_stroke.dart';
import 'widgets/brush_size_selector.dart';
import 'widgets/color_palette.dart';
import 'widgets/coloring_canvas.dart';
import 'widgets/drawing_actions.dart';

class ColoringScreen extends StatefulWidget {
  const ColoringScreen({super.key, required this.image});

  final ColoringImage image;

  @override
  State<ColoringScreen> createState() => _ColoringScreenState();
}

class _ColoringScreenState extends State<ColoringScreen> {
  final GlobalKey _captureKey = GlobalKey();
  final ArtworkSaveService _saveService = const ArtworkSaveService();
  final List<DrawingStroke> _strokes = [];
  Color _selectedColor = coloringPalette.first.color;
  double _brushSize = BrushSizeSelector.sizes[1];
  bool _eraserEnabled = false;
  bool _saving = false;

  void _startStroke(Offset point) {
    SoundService.instance.play(SoundEffect.paint);
    setState(() {
      _strokes.add(
        DrawingStroke(
          points: [point],
          color: _selectedColor,
          size: _eraserEnabled ? _brushSize * 1.25 : _brushSize,
          isEraser: _eraserEnabled,
        ),
      );
    });
  }

  void _appendPoint(Offset point) {
    if (_strokes.isEmpty) {
      return;
    }

    final changed = _strokes.last.addPoint(point);
    if (!changed) {
      return;
    }

    setState(() {
      // The active stroke was updated in place. Rebuilding only repaints the
      // canvas; it does not allocate a new list for every finger-move event.
    });
  }

  void _finishStroke() {}

  void _selectColor(Color color) {
    setState(() {
      _selectedColor = color;
      _eraserEnabled = false;
    });
  }

  void _selectBrushSize(double size) {
    setState(() {
      _brushSize = size;
    });
  }

  void _selectBrush() {
    setState(() {
      _eraserEnabled = false;
    });
  }

  void _selectEraser() {
    setState(() {
      _eraserEnabled = true;
    });
  }

  void _undo() {
    if (_strokes.isEmpty) {
      return;
    }

    setState(() {
      _strokes.removeLast();
    });
  }

  void _clearCanvas() {
    if (_strokes.isEmpty) {
      return;
    }

    setState(_strokes.clear);
  }

  Future<void> _saveArtwork() async {
    if (_saving) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final pngBytes = await _captureArtwork();
      final reward = await _saveService.savePngBytes(pngBytes);
      SoundService.instance.play(SoundEffect.save);
      if (!mounted) {
        return;
      }

      await _showSavedDialog(reward);
      if (!mounted) {
        return;
      }

      Navigator.of(
        context,
      ).push(FunPageRoute<void>(page: RewardScreen(reward: reward)));
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save artwork. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Future<Uint8List> _captureArtwork() async {
    final boundary =
        _captureKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('Artwork capture area was not ready.');
    }

    // A cap avoids a very large bitmap on high-density tablets while keeping
    // the saved picture crisp enough for a child's gallery.
    final pixelRatio = MediaQuery.devicePixelRatioOf(
      context,
    ).clamp(1.0, 2.0).toDouble();
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Could not encode artwork as PNG.');
      }

      return byteData.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  Future<void> _showSavedDialog(RewardResult reward) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          icon: const Icon(
            Icons.check_circle_rounded,
            color: AppTheme.grassGreen,
            size: 72,
          ),
          title: Text(
            'Artwork Saved!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          content: Text(
            'Your picture is in the gallery. You earned ${reward.starsAwarded} stars!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.star_rounded, size: 28),
              label: const Text('Yay!'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.sunnyYellow,
                foregroundColor: AppTheme.ink,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = _strokes.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(widget.image.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // The canvas and controls deliberately stay side-by-side on all
              // devices. This prevents a tall, scrollable tool tray on phones.
              final isLandscape = constraints.maxWidth > constraints.maxHeight;
              final toolWidth = (isLandscape ? 172.0 : 104.0).clamp(
                0.0,
                constraints.maxWidth * .30,
              );
              final canvas = RepaintBoundary(
                key: _captureKey,
                child: ColoringCanvas(
                  assetPath: widget.image.assetPath,
                  strokes: List.unmodifiable(_strokes),
                  onPanStart: _startStroke,
                  onPanUpdate: _appendPoint,
                  onPanEnd: _finishStroke,
                ),
              );
              final tools = _ToolPanel(
                selectedColor: _selectedColor,
                selectedSize: _brushSize,
                eraserEnabled: _eraserEnabled,
                canUndo: canEdit,
                canClear: canEdit,
                canSave: canEdit,
                saving: _saving,
                onColorSelected: _selectColor,
                onSizeSelected: _selectBrushSize,
                onBrushTap: _selectBrush,
                onEraserTap: _selectEraser,
                onUndoTap: _undo,
                onClearTap: _clearCanvas,
                onSaveTap: _saveArtwork,
              );

              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: canvas),
                  const SizedBox(width: 8),
                  SizedBox(width: toolWidth, child: tools),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ToolPanel extends StatelessWidget {
  const _ToolPanel({
    required this.selectedColor,
    required this.selectedSize,
    required this.eraserEnabled,
    required this.canUndo,
    required this.canClear,
    required this.canSave,
    required this.saving,
    required this.onColorSelected,
    required this.onSizeSelected,
    required this.onBrushTap,
    required this.onEraserTap,
    required this.onUndoTap,
    required this.onClearTap,
    required this.onSaveTap,
  });

  final Color selectedColor;
  final double selectedSize;
  final bool eraserEnabled;
  final bool canUndo;
  final bool canClear;
  final bool canSave;
  final bool saving;
  final ValueChanged<Color> onColorSelected;
  final ValueChanged<double> onSizeSelected;
  final VoidCallback onBrushTap;
  final VoidCallback onEraserTap;
  final VoidCallback onUndoTap;
  final VoidCallback onClearTap;
  final VoidCallback onSaveTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 2,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dense = constraints.maxHeight < 460;
          final wide = constraints.maxWidth >= 145;
          // Very short landscape windows (split-screen phones in particular)
          // get a denser icon grid. The controls remain present instead of
          // overflowing or moving into a scroll view.
          final buttonSize = constraints.maxWidth < 100
              ? 28.0
              : constraints.maxHeight < 320
              ? 26.0
              : dense
              ? 36.0
              : 40.0;
          final sectionGap = dense ? 6.0 : 10.0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!dense) ...[
                Center(
                  child: wide
                      ? const Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.palette_rounded,
                              color: AppTheme.candyPink,
                            ),
                            Opacity(opacity: 0, child: Text('Colors')),
                          ],
                        )
                      : Text(
                          'Colors',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                ),
                SizedBox(height: sectionGap),
              ],
              ColorPalette(
                selectedColor: selectedColor,
                onColorSelected: onColorSelected,
                buttonSize: buttonSize,
              ),
              SizedBox(height: sectionGap),
              BrushSizeSelector(
                selectedSize: selectedSize,
                onSizeSelected: onSizeSelected,
                buttonSize: buttonSize,
              ),
              SizedBox(height: sectionGap),
              DrawingActions(
                eraserEnabled: eraserEnabled,
                canUndo: canUndo,
                canClear: canClear,
                onBrushTap: onBrushTap,
                onEraserTap: onEraserTap,
                onUndoTap: onUndoTap,
                onClearTap: onClearTap,
                compact: true,
                buttonSize: buttonSize,
                spacing: 6,
              ),
              const Spacer(),
              SizedBox(
                height: dense ? 46 : 52,
                child: FilledButton(
                  // Saving an untouched page should not create blank artwork or
                  // award stars. The button becomes available after the first
                  // brush or eraser stroke.
                  onPressed: saving || !canSave ? null : onSaveTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.grassGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(46),
                  ),
                  child: saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        )
                      : Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(Icons.save_rounded, size: wide ? 24 : 28),
                            const Opacity(opacity: 0, child: Text('Save')),
                          ],
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
