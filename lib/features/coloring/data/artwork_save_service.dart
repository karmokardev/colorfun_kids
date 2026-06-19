import 'dart:io';
import 'dart:typed_data';

import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/storage/app_preferences.dart';
import '../../rewards/domain/reward_result.dart';

class ArtworkSaveService {
  const ArtworkSaveService();

  static const int starsPerArtwork = 10;
  static const _preferences = AppPreferences();

  Future<RewardResult> savePngBytes(Uint8List bytes) async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final artworkDirectory = Directory(
      '${documentsDirectory.path}/colorfun_artworks',
    );
    if (!artworkDirectory.existsSync()) {
      await artworkDirectory.create(recursive: true);
    }

    final fileName = 'colorfun_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File('${artworkDirectory.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);

    // The in-app gallery is the primary save location. Copying to the device
    // photo gallery is a useful extra, but a denied OS permission must not
    // make a child's finished drawing disappear.
    try {
      final hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        await Gal.requestAccess();
      }
      if (await Gal.hasAccess()) {
        await Gal.putImage(file.path, album: 'ColorFun Kids');
      }
    } catch (_) {
      // Some desktop platforms and restricted devices do not expose a photo
      // gallery. The private app copy above remains available in My Gallery.
    }

    await _preferences.addSavedArtworkPath(file.path);
    final totalStars = await _preferences.addStars(starsPerArtwork);

    return RewardResult(
      starsAwarded: starsPerArtwork,
      totalStars: totalStars,
      savedPath: file.path,
    );
  }
}
