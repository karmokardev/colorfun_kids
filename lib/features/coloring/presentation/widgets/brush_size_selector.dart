import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class BrushSizeSelector extends StatelessWidget {
  const BrushSizeSelector({
    super.key,
    required this.selectedSize,
    required this.onSizeSelected,
    this.buttonSize = 42,
    this.spacing = 6,
  });

  final double selectedSize;
  final ValueChanged<double> onSizeSelected;
  final double buttonSize;
  final double spacing;

  static const sizes = <double>[8, 14, 22, 32];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        for (final size in sizes)
          _BrushSizeButton(
            size: size,
            buttonSize: buttonSize,
            selected: selectedSize == size,
            onTap: () => onSizeSelected(size),
          ),
      ],
    );
  }
}

class _BrushSizeButton extends StatelessWidget {
  const _BrushSizeButton({
    required this.size,
    required this.buttonSize,
    required this.selected,
    required this.onTap,
  });

  final double size;
  final double buttonSize;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Brush ${size.round()}',
      child: Semantics(
        button: true,
        selected: selected,
        label: 'Brush size ${size.round()}',
        child: Material(
          color: selected ? AppTheme.sunnyYellow : Colors.white,
          borderRadius: BorderRadius.circular(buttonSize / 2),
          child: InkWell(
            borderRadius: BorderRadius.circular(buttonSize / 2),
            onTap: onTap,
            child: Container(
              width: buttonSize,
              height: buttonSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? AppTheme.ink
                      : Theme.of(context).colorScheme.outlineVariant,
                  width: selected ? 3 : 2,
                ),
              ),
              child: Container(
                width: size.clamp(6, buttonSize - 12),
                height: size.clamp(6, buttonSize - 12),
                decoration: const BoxDecoration(
                  color: AppTheme.ink,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
