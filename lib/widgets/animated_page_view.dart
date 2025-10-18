import 'package:flutter/material.dart';

/// A widget that provides smooth page transitions with fade effect
class AnimatedPageView extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const AnimatedPageView({
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: child,
    );
  }
}
