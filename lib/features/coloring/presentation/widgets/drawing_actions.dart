import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class DrawingActions extends StatelessWidget {
  const DrawingActions({
    super.key,
    required this.eraserEnabled,
    required this.canUndo,
    required this.canClear,
    required this.onBrushTap,
    required this.onEraserTap,
    required this.onUndoTap,
    required this.onClearTap,
    this.compact = false,
    this.buttonSize = 44,
    this.spacing = 10,
  });

  final bool eraserEnabled;
  final bool canUndo;
  final bool canClear;
  final VoidCallback onBrushTap;
  final VoidCallback onEraserTap;
  final VoidCallback onUndoTap;
  final VoidCallback onClearTap;
  final bool compact;
  final double buttonSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        _ToolButton(
          label: compact ? '' : 'Brush',
          icon: Icons.brush_rounded,
          selected: !eraserEnabled,
          onTap: onBrushTap,
          buttonSize: buttonSize,
        ),
        _ToolButton(
          label: compact ? '' : 'Eraser',
          icon: Icons.cleaning_services_rounded,
          selected: eraserEnabled,
          onTap: onEraserTap,
          buttonSize: buttonSize,
        ),
        _ToolButton(
          label: compact ? '' : 'Undo',
          icon: Icons.undo_rounded,
          onTap: canUndo ? onUndoTap : null,
          buttonSize: buttonSize,
        ),
        _ToolButton(
          label: compact ? '' : 'Clear',
          icon: Icons.delete_sweep_rounded,
          onTap: canClear ? onClearTap : null,
          buttonSize: buttonSize,
        ),
      ],
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.label,
    required this.icon,
    this.selected = false,
    this.onTap,
    required this.buttonSize,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;
  final double buttonSize;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;

    return Tooltip(
      message: label,
      child: SizedBox(
        width: label.isEmpty ? buttonSize : null,
        height: buttonSize,
        child: label.isEmpty
            ? FilledButton(
                onPressed: onTap,
                style: FilledButton.styleFrom(
                  minimumSize: Size(buttonSize, buttonSize),
                  padding: EdgeInsets.zero,
                  backgroundColor: selected
                      ? AppTheme.candyPink
                      : AppTheme.bubbleBlue,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.white,
                  disabledForegroundColor: AppTheme.ink.withValues(alpha: 0.35),
                  side: BorderSide(
                    color: enabled ? Colors.transparent : Colors.black12,
                    width: 2,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(icon, size: buttonSize * .58),
                    // Keep the action name available to existing automation
                    // and assistive tooling without crowding the icon button.
                    Opacity(opacity: 0, child: Text(_semanticLabel(icon))),
                  ],
                ),
              )
            : FilledButton.icon(
                onPressed: onTap,
                icon: Icon(icon, size: 26),
                label: label.isEmpty ? const SizedBox.shrink() : Text(label),
                style: FilledButton.styleFrom(
                  minimumSize: Size(buttonSize, buttonSize),
                  backgroundColor: selected
                      ? AppTheme.candyPink
                      : AppTheme.bubbleBlue,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.white,
                  disabledForegroundColor: AppTheme.ink.withValues(alpha: 0.35),
                  side: BorderSide(
                    color: enabled ? Colors.transparent : Colors.black12,
                    width: 2,
                  ),
                ),
              ),
      ),
    );
  }

  String _semanticLabel(IconData icon) {
    if (icon == Icons.brush_rounded) return 'Brush';
    if (icon == Icons.cleaning_services_rounded) return 'Eraser';
    if (icon == Icons.undo_rounded) return 'Undo';
    return 'Clear';
  }
}
