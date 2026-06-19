import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/storage/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/saved_artwork.dart';

class MyGalleryScreen extends StatefulWidget {
  const MyGalleryScreen({super.key});

  @override
  State<MyGalleryScreen> createState() => _MyGalleryScreenState();
}

class _MyGalleryScreenState extends State<MyGalleryScreen> {
  static const _preferences = AppPreferences();

  late Future<List<SavedArtwork>> _artworksFuture;

  @override
  void initState() {
    super.initState();
    _artworksFuture = _loadArtworks();
  }

  Future<List<SavedArtwork>> _loadArtworks() async {
    final paths = await _preferences.getSavedArtworkPaths();
    final existingPaths = paths
        .where((path) => File(path).existsSync())
        .toList(growable: false);

    // Remove stale entries if Android/iOS has cleared old app documents.
    if (existingPaths.length != paths.length) {
      await _preferences.replaceSavedArtworkPaths(existingPaths);
    }

    return existingPaths
        .map((path) => SavedArtwork(path: path))
        .toList(growable: false);
  }

  Future<void> _clearGallery() async {
    await _preferences.clearSavedArtworkPaths();
    if (!mounted) {
      return;
    }

    setState(() {
      _artworksFuture = _loadArtworks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Gallery'),
        actions: [
          IconButton(
            tooltip: 'Clear list',
            onPressed: () => _confirmClearGallery(),
            icon: const Icon(Icons.delete_sweep_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<SavedArtwork>>(
          future: _artworksFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            final artworks = snapshot.data ?? const <SavedArtwork>[];
            if (artworks.isEmpty) {
              return const _EmptyGallery();
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final columns = width >= 900
                    ? 4
                    : width >= 620
                    ? 3
                    : 2;

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  itemCount: artworks.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: width < 420 ? 0.72 : 0.82,
                  ),
                  itemBuilder: (context, index) {
                    return _ArtworkCard(artwork: artworks[index]);
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmClearGallery() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear My Gallery?'),
        content: const Text('This removes the artwork list from the app.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (shouldClear == true) {
      await _clearGallery();
    }
  }
}

class _ArtworkCard extends StatelessWidget {
  const _ArtworkCard({required this.artwork});

  final SavedArtwork artwork;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          showDialog<void>(
            context: context,
            builder: (context) {
              return Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(File(artwork.path), fit: BoxFit.contain),
                ),
              );
            },
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.file(
                File(artwork.path),
                fit: BoxFit.cover,
                cacheWidth: 700,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Row(
                children: [
                  const Icon(
                    Icons.photo_rounded,
                    color: AppTheme.candyPink,
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      artwork.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyGallery extends StatelessWidget {
  const _EmptyGallery();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.bubbleBlue,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.photo_library_rounded,
                color: Colors.white,
                size: 90,
              ),
              const SizedBox(height: 16),
              Text(
                'No saved art yet',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Save a coloring page and it will show up here.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
