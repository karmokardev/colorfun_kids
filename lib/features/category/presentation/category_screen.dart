import 'package:flutter/material.dart';

import '../../../core/navigation/fun_page_route.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../gallery/data/coloring_image_data_source.dart';
import '../../gallery/domain/coloring_category.dart';
import '../../gallery/presentation/gallery_screen.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  static const _dataSource = ColoringImageDataSource();

  @override
  Widget build(BuildContext context) {
    final categories = _dataSource.getCategories();

    return Scaffold(
      appBar: AppBar(title: const Text('Choose Fun')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 900
                ? 4
                : width >= 620
                ? 3
                : 2;

            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              itemCount: categories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: width < 420 ? 0.78 : 0.86,
              ),
              itemBuilder: (context, index) {
                return _CategoryCard(category: categories[index]);
              },
            );
          },
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final ColoringCategory category;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open ${category.title}',
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            SoundService.instance.play(SoundEffect.tap);
            Navigator.of(context).push(
              FunPageRoute<void>(page: GalleryScreen(categoryId: category.id)),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Ink.image(
                  image: AssetImage(category.coverAssetPath),
                  fit: BoxFit.cover,
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      margin: const EdgeInsets.all(10),
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: category.color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(category.icon, color: Colors.white, size: 30),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.ink.withValues(alpha: 0.72),
                        fontSize: 15,
                      ),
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
