class SavedArtwork {
  const SavedArtwork({required this.path});

  final String path;

  String get title {
    final fileName = path.split('/').last;
    return fileName.replaceAll('.png', '').replaceAll('_', ' ');
  }
}
