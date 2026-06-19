import 'package:flutter/material.dart';

class ColoringCategory {
  const ColoringCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.coverAssetPath,
    required this.color,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String coverAssetPath;
  final Color color;
  final IconData icon;
}
