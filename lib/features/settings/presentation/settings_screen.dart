import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/sound/sound_service.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _preferences = AppPreferences();

  late Future<_SettingsState> _settingsFuture;

  @override
  void initState() {
    super.initState();
    _settingsFuture = _loadSettings();
  }

  Future<_SettingsState> _loadSettings() async {
    return _SettingsState(
      soundEnabled: await _preferences.isSoundEnabled(),
      stars: await _preferences.getStars(),
    );
  }

  Future<void> _setSoundEnabled(bool value) async {
    await _preferences.setSoundEnabled(value);
    if (value) {
      SoundService.instance.play(SoundEffect.tap);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _settingsFuture = _loadSettings();
    });
  }

  Future<void> _resetProgress() async {
    await _preferences.resetStars();
    final paths = await _preferences.getSavedArtworkPaths();
    for (final path in paths) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
    await _preferences.clearSavedArtworkPaths();
    SoundService.instance.play(SoundEffect.tap);
    if (!mounted) {
      return;
    }
    setState(() {
      _settingsFuture = _loadSettings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: FutureBuilder<_SettingsState>(
          future: _settingsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            final settings = snapshot.data ?? const _SettingsState();

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                _SettingsHeader(stars: settings.stars),
                const SizedBox(height: 16),
                _SettingsTile(
                  color: AppTheme.bubbleBlue,
                  icon: settings.soundEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  title: 'Sound effects',
                  subtitle: settings.soundEnabled ? 'On' : 'Off',
                  trailing: Switch(
                    value: settings.soundEnabled,
                    onChanged: _setSoundEnabled,
                  ),
                ),
                const SizedBox(height: 12),
                _SettingsTile(
                  color: AppTheme.candyPink,
                  icon: Icons.restart_alt_rounded,
                  title: 'Reset progress',
                  subtitle: 'Clear stars and saved artwork',
                  trailing: FilledButton(
                    onPressed: _resetProgress,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.sunnyYellow,
                      foregroundColor: AppTheme.ink,
                      minimumSize: const Size(94, 50),
                    ),
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(height: 12),
                const _SettingsTile(
                  color: AppTheme.crayonPurple,
                  icon: Icons.info_outline_rounded,
                  title: 'App version',
                  subtitle: 'ColorFun Kids 1.0.0',
                  trailing: SizedBox.shrink(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SettingsState {
  const _SettingsState({this.soundEnabled = true, this.stars = 0});

  final bool soundEnabled;
  final int stars;
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.sunnyYellow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: Colors.white, size: 70),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Stars',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text('$stars', style: Theme.of(context).textTheme.displaySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.ink.withValues(alpha: 0.68),
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          trailing,
        ],
      ),
    );
  }
}
