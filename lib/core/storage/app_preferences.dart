import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  const AppPreferences();

  // These keys are the names used by SharedPreferences on the device.
  static const _starsKey = 'stars';
  static const _soundEnabledKey = 'sound_enabled';
  static const _savedArtworkPathsKey = 'saved_artwork_paths';

  Future<int> getStars() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_starsKey) ?? 0;
  }

  Future<int> addStars(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final total = (prefs.getInt(_starsKey) ?? 0) + amount;
    await prefs.setInt(_starsKey, total);
    return total;
  }

  Future<void> resetStars() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_starsKey, 0);
  }

  Future<bool> isSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_soundEnabledKey) ?? true;
  }

  Future<void> setSoundEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEnabledKey, value);
  }

  Future<List<String>> getSavedArtworkPaths() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_savedArtworkPathsKey) ?? const <String>[];
  }

  Future<void> addSavedArtworkPath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final paths = prefs.getStringList(_savedArtworkPathsKey) ?? <String>[];
    await prefs.setStringList(_savedArtworkPathsKey, [path, ...paths]);
  }

  /// Replaces the gallery index after invalid file paths have been removed.
  Future<void> replaceSavedArtworkPaths(List<String> paths) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_savedArtworkPathsKey, paths);
  }

  Future<void> clearSavedArtworkPaths() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_savedArtworkPathsKey, const <String>[]);
  }
}
