import 'package:flutter/material.dart';

import '../../../core/navigation/fun_page_route.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/sky_background.dart';
import '../../category/presentation/category_screen.dart';
import '../../my_gallery/presentation/my_gallery_screen.dart';
import '../../rewards/presentation/reward_screen.dart';
import '../../settings/presentation/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _preferences = AppPreferences();
  late Future<int> _stars;

  @override
  void initState() {
    super.initState();
    _stars = _preferences.getStars();
  }

  Future<void> _open(Widget page) async {
    SoundService.instance.play(SoundEffect.tap);
    await Navigator.of(context).push(FunPageRoute<void>(page: page));
    if (mounted) setState(() => _stars = _preferences.getStars());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ColorFun Kids')),
      body: SkyBackground(
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 620;
              return Padding(
                padding: EdgeInsets.all(compact ? 16 : 24),
                child: Column(
                  children: [
                    _WelcomeCard(stars: _stars, compact: compact),
                    SizedBox(height: compact ? 14 : 22),
                    Expanded(
                      child: GridView.count(
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: compact ? 12 : 18,
                        mainAxisSpacing: compact ? 12 : 18,
                        childAspectRatio: constraints.maxWidth > 700
                            ? 1.7
                            : 1.12,
                        children: [
                          _HomeAction(
                            label: 'Start Coloring',
                            icon: Icons.palette_rounded,
                            color: AppTheme.candyPink,
                            onTap: () => _open(const CategoryScreen()),
                          ),
                          _HomeAction(
                            label: 'My Gallery',
                            icon: Icons.photo_library_rounded,
                            color: AppTheme.bubbleBlue,
                            onTap: () => _open(const MyGalleryScreen()),
                          ),
                          _HomeAction(
                            label: 'Rewards',
                            icon: Icons.emoji_events_rounded,
                            color: AppTheme.sunnyYellow,
                            foreground: AppTheme.ink,
                            onTap: () => _open(const RewardScreen.preview()),
                          ),
                          _HomeAction(
                            label: 'Settings',
                            icon: Icons.settings_rounded,
                            color: AppTheme.grassGreen,
                            onTap: () => _open(const SettingsScreen()),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.stars, required this.compact});
  final Future<int> stars;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(compact ? 16 : 22),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .92),
      borderRadius: BorderRadius.circular(28),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A236B8E),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Row(
      children: [
        const Icon(
          Icons.auto_awesome_rounded,
          color: AppTheme.candyPink,
          size: 42,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Let’s make art!',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                'Pick a picture and color it your way.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        FutureBuilder<int>(
          future: stars,
          builder: (context, snapshot) => _Stars(value: snapshot.data ?? 0),
        ),
      ],
    ),
  );
}

class _Stars extends StatelessWidget {
  const _Stars({required this.value});
  final int value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: AppTheme.sunnyYellow,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 24, color: Colors.white),
        const SizedBox(width: 3),
        Text(
          '$value',
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ],
    ),
  );
}

class _HomeAction extends StatefulWidget {
  const _HomeAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.foreground = Colors.white,
  });
  final String label;
  final IconData icon;
  final Color color;
  final Color foreground;
  final VoidCallback onTap;
  @override
  State<_HomeAction> createState() => _HomeActionState();
}

class _HomeActionState extends State<_HomeAction> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    child: GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? .96 : 1,
        duration: const Duration(milliseconds: 110),
        child: Container(
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33236B8E),
                blurRadius: 14,
                offset: Offset(0, 7),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tiny = constraints.maxHeight < 125;
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    widget.icon,
                    color: widget.foreground,
                    size: tiny ? 40 : 54,
                  ),
                  SizedBox(height: tiny ? 4 : 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      widget.label,
                      maxLines: tiny ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: widget.foreground,
                        fontWeight: FontWeight.w900,
                        fontSize: tiny ? 14 : 17,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
