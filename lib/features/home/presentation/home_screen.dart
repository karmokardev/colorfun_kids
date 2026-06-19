import 'package:flutter/material.dart';

import '../../../core/navigation/fun_page_route.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../category/presentation/category_screen.dart';
import '../../gallery/data/coloring_image_data_source.dart';
import '../../gallery/domain/coloring_category.dart';
import '../../gallery/presentation/gallery_screen.dart';
import '../../my_gallery/presentation/my_gallery_screen.dart';
import '../../settings/presentation/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _dataSource = ColoringImageDataSource();
  static const _preferences = AppPreferences();

  late Future<int> _starsFuture;

  @override
  void initState() {
    super.initState();
    _starsFuture = _preferences.getStars();
  }

  Future<void> _openPage(Widget page) async {
    SoundService.instance.play(SoundEffect.tap);
    await Navigator.of(context).push(FunPageRoute<void>(page: page));
    if (!mounted) {
      return;
    }

    setState(() {
      _starsFuture = _preferences.getStars();
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = _dataSource.getCategories();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ColorFun Kids'),
        actions: [
          IconButton(
            tooltip: 'My Gallery',
            onPressed: () => _openPage(const MyGalleryScreen()),
            icon: const Icon(Icons.photo_library_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => _openPage(const SettingsScreen()),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 900
                ? 4
                : width >= 640
                ? 3
                : 2;

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                  sliver: SliverToBoxAdapter(
                    child: _HeroPanel(
                      width: width,
                      starsFuture: _starsFuture,
                      onStart: () => _openPage(const CategoryScreen()),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Categories',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: () {
                            _openPage(const CategoryScreen());
                          },
                          icon: const Icon(Icons.grid_view_rounded, size: 26),
                          label: const Text('All'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.candyPink,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(104, 54),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverGrid.builder(
                    itemCount: categories.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: width < 420 ? 0.78 : 0.88,
                    ),
                    itemBuilder: (context, index) {
                      return _CategoryPreviewCard(
                        category: categories[index],
                        onTap: () => _openPage(
                          GalleryScreen(categoryId: categories[index].id),
                        ),
                      );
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

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.width,
    required this.starsFuture,
    required this.onStart,
  });

  final double width;
  final Future<int> starsFuture;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final compact = width < 560;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 18 : 24),
      decoration: BoxDecoration(
        color: AppTheme.bubbleBlue,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Flex(
        direction: compact ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: compact ? 0 : 1,
            child: Column(
              crossAxisAlignment: compact
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                Text(
                  'Pick a picture',
                  textAlign: compact ? TextAlign.center : TextAlign.start,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose a category, then tap a JPG picture to color.',
                  textAlign: compact ? TextAlign.center : TextAlign.start,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          SizedBox(width: compact ? 0 : 20, height: compact ? 16 : 0),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StarPill(starsFuture: starsFuture),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onStart,
                icon: const Icon(Icons.palette_rounded, size: 28),
                label: const Text('Start'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.sunnyYellow,
                  foregroundColor: AppTheme.ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryPreviewCard extends StatelessWidget {
  const _CategoryPreviewCard({required this.category, required this.onTap});

  final ColoringCategory category;
  final VoidCallback onTap;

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
          onTap: onTap,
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
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: category.color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(category.icon, color: Colors.white, size: 28),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: category.color,
                      size: 34,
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

class _StarPill extends StatelessWidget {
  const _StarPill({required this.starsFuture});

  final Future<int> starsFuture;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: starsFuture,
      builder: (context, snapshot) {
        final stars = snapshot.data ?? 0;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star_rounded,
                color: AppTheme.sunnyYellow,
                size: 30,
              ),
              const SizedBox(width: 6),
              Text('$stars', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        );
      },
    );
  }
}
