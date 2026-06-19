import 'package:flutter/material.dart';

class FunPageRoute<T> extends PageRouteBuilder<T> {
  FunPageRoute({required Widget page})
    : super(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final curvedAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final exitAnimation = Tween<double>(begin: 1, end: 0.98).animate(
            CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOut),
          );

          return FadeTransition(
            opacity: curvedAnimation,
            child: ScaleTransition(
              scale: exitAnimation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.06, 0),
                  end: Offset.zero,
                ).animate(curvedAnimation),
                child: child,
              ),
            ),
          );
        },
      );
}
