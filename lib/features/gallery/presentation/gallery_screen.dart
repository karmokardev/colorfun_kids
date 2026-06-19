import 'package:flutter/material.dart';

import '../../../core/navigation/fun_page_route.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../coloring/presentation/coloring_screen.dart';
import '../data/coloring_image_data_source.dart';
import '../domain/coloring_image.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key, required this.categoryId});

  final String categoryId;

  static const _dataSource = ColoringImageDataSource();

  @override
  Widget build(BuildContext context) {
    final category = _dataSource.getCategoryById(categoryId);
    final images = _dataSource.getImagesByCategory(categoryId);

    return Scaffold(
      appBar: AppBar(title: Text(category.title)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 900
                ? 4
                : width >= 620
                ? 3
                : 2;

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: category.color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(category.icon, color: Colors.white, size: 54),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Pick a ${category.title.toLowerCase()} picture',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverGrid.builder(
                    itemCount: images.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: width < 420 ? 0.76 : 0.84,
                    ),
                    itemBuilder: (context, index) {
                      return _GalleryImageCard(image: images[index]);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GalleryImageCard extends StatelessWidget {
  const _GalleryImageCard({required this.image});

  final ColoringImage image;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Color ${image.title}',
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            SoundService.instance.play(SoundEffect.tap);
            Navigator.of(
              context,
            ).push(FunPageRoute<void>(page: ColoringScreen(image: image)));
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Ink.image(
                  image: AssetImage(image.assetPath),
                  fit: BoxFit.cover,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        image.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.brush_rounded,
                      color: AppTheme.candyPink,
                      size: 30,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
