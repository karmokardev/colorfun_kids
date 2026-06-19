import 'package:audioplayers/audioplayers.dart';

import '../storage/app_preferences.dart';

enum SoundEffect {
  tap('sounds/tap.wav'),
  paint('sounds/paint.wav'),
  save('sounds/save.wav'),
  reward('sounds/reward.wav');

  const SoundEffect(this.assetPath);

  final String assetPath;
}

class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  final AppPreferences _preferences = const AppPreferences();
  final AudioPlayer _player = AudioPlayer(playerId: 'colorfun_effects');

  DateTime _lastPaintSound = DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> play(SoundEffect effect) async {
    final enabled = await _preferences.isSoundEnabled();
    if (!enabled) {
      return;
    }

    // Painting fires quickly, so this keeps audio from becoming noisy.
    if (effect == SoundEffect.paint) {
      final now = DateTime.now();
      if (now.difference(_lastPaintSound).inMilliseconds < 180) {
        return;
      }
      _lastPaintSound = now;
    }

    try {
      await _player.stop();
      await _player.play(AssetSource(effect.assetPath), volume: 0.55);
    } catch (_) {
      // Sound should never block coloring if an audio backend is unavailable.
    }
  }

  Future<void> dispose() => _player.dispose();
}
