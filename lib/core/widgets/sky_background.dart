import 'package:flutter/material.dart';

/// A light, reusable backdrop that keeps the app cheerful without competing
/// with the artwork or controls.
class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE7F8FF), Color(0xFFF9FDFF)],
        ),
      ),
      child: Stack(
        children: [
          const _Cloud(alignment: Alignment(-.82, -.72), scale: .85),
          const _Cloud(alignment: Alignment(.78, -.25), scale: .62),
          child,
        ],
      ),
    );
  }
}

class _Cloud extends StatelessWidget {
  const _Cloud({required this.alignment, required this.scale});

  final Alignment alignment;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        child: Opacity(
          opacity: .62,
          child: Transform.scale(
            scale: scale,
            child: const Icon(
              Icons.cloud_rounded,
              size: 112,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
