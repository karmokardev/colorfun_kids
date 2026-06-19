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
  late Future<List<SavedArtwork>> _artworks;
  @override
  void initState() {
    super.initState();
    _artworks = _load();
  }

  Future<List<SavedArtwork>> _load() async {
    final paths = await _preferences.getSavedArtworkPaths();
    final valid = paths.where((path) => File(path).existsSync()).toList();
    if (valid.length != paths.length) {
      await _preferences.replaceSavedArtworkPaths(valid);
    }
    return valid.map((path) => SavedArtwork(path: path)).toList();
  }

  Future<void> _delete(SavedArtwork artwork) async {
    try {
      final file = File(artwork.path);
      if (await file.exists()) await file.delete();
    } catch (_) {}
    final paths = await _preferences.getSavedArtworkPaths();
    await _preferences.replaceSavedArtworkPaths(
      paths.where((path) => path != artwork.path).toList(),
    );
    if (mounted) {
      setState(() => _artworks = _load());
    }
  }

  Future<void> _clear() async {
    final paths = await _preferences.getSavedArtworkPaths();
    for (final path in paths) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
    await _preferences.clearSavedArtworkPaths();
    if (mounted) {
      setState(() => _artworks = _load());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My Gallery'),
      actions: [
        IconButton(
          tooltip: 'Clear gallery',
          onPressed: _clear,
          icon: const Icon(Icons.delete_sweep_rounded),
        ),
      ],
    ),
    body: SafeArea(
      child: FutureBuilder<List<SavedArtwork>>(
        future: _artworks,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final artworks = snapshot.data!;
          if (artworks.isEmpty) {
            return const _EmptyGallery();
          }
          return LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth >= 900
                  ? 4
                  : box.maxWidth >= 620
                  ? 3
                  : 2;
              return GridView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: artworks.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: .78,
                ),
                itemBuilder: (context, index) => _ArtworkCard(
                  artwork: artworks[index],
                  onDelete: () => _delete(artworks[index]),
                ),
              );
            },
          );
        },
      ),
    ),
  );
}

class _ArtworkCard extends StatelessWidget {
  const _ArtworkCard({required this.artwork, required this.onDelete});
  final SavedArtwork artwork;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => Dialog(
          child: InteractiveViewer(
            child: Image.file(File(artwork.path), fit: BoxFit.contain),
          ),
        ),
      ),
      child: Stack(
        children: [
          Column(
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
                padding: const EdgeInsets.all(12),
                child: Text(
                  artwork.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: 'Delete artwork',
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.candyPink,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _EmptyGallery extends StatelessWidget {
  const _EmptyGallery();
  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.bubbleBlue,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo_library_rounded, color: Colors.white, size: 82),
          SizedBox(height: 12),
          Text(
            'No saved art yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Save a coloring page and it will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    ),
  );
}
