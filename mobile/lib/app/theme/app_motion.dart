import 'package:flutter/material.dart';

abstract final class AppMotion {
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);
  static Duration duration(BuildContext context) =>
      reduced(context) ? Duration.zero : const Duration(milliseconds: 220);
}

/// Animates only the incoming content. Never keeps an outgoing result or identity.
class Reveal extends StatelessWidget {
  const Reveal({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.duration(context),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Transform.translate(
        offset: Offset(0, 8 * (1 - value)),
        child: Opacity(opacity: .55 + .45 * value, child: child),
      ),
      child: child,
    );
  }
}

class AppPageTransition extends PageTransitionsBuilder {
  const AppPageTransition();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) return child;
    final progress = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(.035, 0),
          end: Offset.zero,
        ).animate(progress),
        child: child,
      ),
    );
  }
}
