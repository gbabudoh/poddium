import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Paints the global light grey -> gold backdrop behind a screen's content.
///
/// Wrap a [Scaffold] (with a transparent background) in this so the soft
/// gradient shows through consistently across the app.
class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: child,
    );
  }
}
