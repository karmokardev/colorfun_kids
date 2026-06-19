import 'package:flutter/material.dart';

class PaletteColor {
  const PaletteColor({required this.name, required this.color});

  final String name;
  final Color color;
}

const coloringPalette = <PaletteColor>[
  PaletteColor(name: 'Red', color: Color(0xFFE53935)),
  PaletteColor(name: 'Blue', color: Color(0xFF1E88E5)),
  PaletteColor(name: 'Green', color: Color(0xFF43A047)),
  PaletteColor(name: 'Yellow', color: Color(0xFFFDD835)),
  PaletteColor(name: 'Orange', color: Color(0xFFFB8C00)),
  PaletteColor(name: 'Purple', color: Color(0xFF8E24AA)),
  PaletteColor(name: 'Pink', color: Color(0xFFFF6FAE)),
  PaletteColor(name: 'Black', color: Color(0xFF212121)),
  PaletteColor(name: 'Brown', color: Color(0xFF795548)),
  PaletteColor(name: 'White', color: Color(0xFFFFFFFF)),
];

class ColorPalette extends StatelessWidget {
  const ColorPalette({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
    this.buttonSize = 42,
    this.spacing = 6,
  });

  final Color selectedColor;
  final ValueChanged<Color> onColorSelected;
  final double buttonSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        for (final paletteColor in coloringPalette)
          _PaletteButton(
            paletteColor: paletteColor,
            buttonSize: buttonSize,
            selected: paletteColor.color == selectedColor,
            onTap: () => onColorSelected(paletteColor.color),
          ),
      ],
    );
  }
}

class _PaletteButton extends StatelessWidget {
  const _PaletteButton({
    required this.paletteColor,
    required this.buttonSize,
    required this.selected,
    required this.onTap,
  });

  final PaletteColor paletteColor;
  final double buttonSize;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: paletteColor.name,
      child: Semantics(
        button: true,
        selected: selected,
        label: paletteColor.name,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(buttonSize / 2),
          child: InkWell(
            borderRadius: BorderRadius.circular(buttonSize / 2),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: buttonSize,
              height: buttonSize,
              padding: EdgeInsets.all(selected ? 3 : 5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  width: selected ? 4 : 2,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: paletteColor.color,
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
