import 'package:flutter/material.dart';

import '../../../core/sound/sound_service.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/reward_result.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key, required this.reward});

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
