import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/coloring_category.dart';
import '../domain/coloring_image.dart';

class ColoringImageDataSource {
  const ColoringImageDataSource();

  List<ColoringCategory> getCategories() => _categories;

  List<ColoringImage> getImages() => _images;

  List<ColoringImage> getImagesByCategory(String categoryId) {
    return _images
        .where((image) => image.categoryId == categoryId)
        .toList(growable: false);
  }

  ColoringCategory getCategoryById(String id) {
    return _categories.firstWhere((category) => category.id == id);
  }
}

const _categories = <ColoringCategory>[
  ColoringCategory(
    id: 'bird',
    title: 'Birds',
    subtitle: 'Feathers and wings',
    coverAssetPath: 'assets/images/bird.jpg',
    color: AppTheme.bubbleBlue,
    icon: Icons.flutter_dash_rounded,
  ),
  ColoringCategory(
    id: 'cat',
    title: 'Cats',
    subtitle: 'Soft little friends',
    coverAssetPath: 'assets/images/cat.jpg',
    color: AppTheme.candyPink,
    icon: Icons.pets_rounded,
  ),
  ColoringCategory(
    id: 'dog',
    title: 'Dogs',
    subtitle: 'Happy puppy faces',
    coverAssetPath: 'assets/images/dog.jpg',
    color: AppTheme.sunnyYellow,
    icon: Icons.pets_rounded,
  ),
  ColoringCategory(
    id: 'fish',
    title: 'Fish',
    subtitle: 'Splashy sea buddies',
    coverAssetPath: 'assets/images/fish.jpg',
    color: AppTheme.grassGreen,
    icon: Icons.water_rounded,
  ),
  ColoringCategory(
    id: 'flower',
    title: 'Flowers',
    subtitle: 'Petals and leaves',
    coverAssetPath: 'assets/images/flower.jpg',
    color: AppTheme.crayonPurple,
    icon: Icons.local_florist_rounded,
  ),
];

const _images = <ColoringImage>[
  ColoringImage(
    id: 'bird-1',
    categoryId: 'bird',
    title: 'Bird',
    assetPath: 'assets/images/bird.jpg',
  ),
  ColoringImage(
    id: 'bird-2',
    categoryId: 'bird',
    title: 'Bird 2',
    assetPath: 'assets/images/bird2.jpg',
  ),
  ColoringImage(
    id: 'bird-3',
    categoryId: 'bird',
    title: 'Bird 3',
    assetPath: 'assets/images/bird3.jpg',
  ),
  ColoringImage(
    id: 'bird-4',
    categoryId: 'bird',
    title: 'Bird 4',
    assetPath: 'assets/images/bird4.jpg',
  ),
  ColoringImage(
    id: 'cat-1',
    categoryId: 'cat',
    title: 'Cat',
    assetPath: 'assets/images/cat.jpg',
  ),
  ColoringImage(
    id: 'cat-2',
    categoryId: 'cat',
    title: 'Cat 2',
    assetPath: 'assets/images/cat2.jpg',
  ),
  ColoringImage(
    id: 'cat-3',
    categoryId: 'cat',
    title: 'Cat 3',
    assetPath: 'assets/images/cat3.jpg',
  ),
  ColoringImage(
    id: 'cat-4',
    categoryId: 'cat',
    title: 'Cat 4',
    assetPath: 'assets/images/cat4.jpg',
  ),
  ColoringImage(
    id: 'dog-1',
    categoryId: 'dog',
    title: 'Dog',
    assetPath: 'assets/images/dog.jpg',
  ),
  ColoringImage(
    id: 'dog-2',
    categoryId: 'dog',
    title: 'Dog 2',
    assetPath: 'assets/images/dog2.jpg',
  ),
  ColoringImage(
    id: 'dog-3',
    categoryId: 'dog',
    title: 'Dog 3',
    assetPath: 'assets/images/dog3.jpg',
  ),
  ColoringImage(
    id: 'dog-4',
    categoryId: 'dog',
    title: 'Dog 4',
    assetPath: 'assets/images/dog4.jpg',
  ),
  ColoringImage(
    id: 'fish-1',
    categoryId: 'fish',
    title: 'Fish',
    assetPath: 'assets/images/fish.jpg',
  ),
  ColoringImage(
    id: 'fish-2',
    categoryId: 'fish',
    title: 'Fish 2',
    assetPath: 'assets/images/fish2.jpg',
  ),
  ColoringImage(
    id: 'fish-3',
    categoryId: 'fish',
    title: 'Fish 3',
    assetPath: 'assets/images/fish3.jpg',
  ),
  ColoringImage(
    id: 'fish-4',
    categoryId: 'fish',
    title: 'Fish 4',
    assetPath: 'assets/images/fish4.jpg',
  ),
  ColoringImage(
    id: 'flower-1',
    categoryId: 'flower',
    title: 'Flower',
    assetPath: 'assets/images/flower.jpg',
  ),
  ColoringImage(
    id: 'flower-2',
    categoryId: 'flower',
    title: 'Flower 2',
    assetPath: 'assets/images/flower2.jpg',
  ),
  ColoringImage(
    id: 'flower-3',
    categoryId: 'flower',
    title: 'Flower 3',
    assetPath: 'assets/images/flower3.jpg',
  ),
  ColoringImage(
    id: 'flower-4',
    categoryId: 'flower',
    title: 'Flower 4',
    assetPath: 'assets/images/flower4.jpg',
  ),
];
