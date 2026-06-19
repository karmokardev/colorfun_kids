import 'package:flutter/material.dart';

import '../../../core/sound/sound_service.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/reward_result.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key, required this.reward});

  const RewardScreen.preview({super.key})
    : reward = const RewardResult(
        starsAwarded: 10,
        totalStars: 0,
        savedPath: '',
      );

  final RewardResult reward;

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  @override
  void initState() {
    super.initState();
    SoundService.instance.play(SoundEffect.reward);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  const _ConfettiBurst(),
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: AppTheme.sunnyYellow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          color: AppTheme.ink,
                          size: 110,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Amazing Art!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: 14),
                        _StarsRow(starsAwarded: widget.reward.starsAwarded),
                        const SizedBox(height: 14),
                        Text(
                          '+${widget.reward.starsAwarded} stars',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Total: ${widget.reward.totalStars} stars',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.brush_rounded, size: 28),
                label: const Text('Color More'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.candyPink,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfettiBurst extends StatelessWidget {
  const _ConfettiBurst();
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 800),
    curve: Curves.easeOutBack,
    builder: (context, value, _) => Stack(
      children: List.generate(16, (index) {
        final angle = index * .393;
        final distance = 145 * value;
        return Transform.translate(
          offset: Offset(distance * _cos(angle), distance * _sin(angle)),
          child: Transform.rotate(
            angle: angle,
            child: Icon(
              Icons.star_rounded,
              size: 18,
              color: index.isEven ? AppTheme.candyPink : AppTheme.bubbleBlue,
            ),
          ),
        );
      }),
    ),
  );
  double _cos(double value) => _trig(value, true);
  double _sin(double value) => _trig(value, false);
  double _trig(double value, bool cosine) {
    // A lightweight deterministic spread; exact trigonometry is unnecessary
    // for this decorative, short-lived celebration.
    final phase = (value % 6.28) / 6.28;
    return cosine ? (phase * 2 - 1) : ((phase * 4 % 2) - 1);
  }
}

class _StarsRow extends StatelessWidget {
  const _StarsRow({required this.starsAwarded});

  final int starsAwarded;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < starsAwarded; i += 2)
          const Icon(
            Icons.star_rounded,
            color: Colors.white,
            size: 34,
            shadows: [
              Shadow(
                color: Color(0x33000000),
                offset: Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
      ],
    );
  }
}
