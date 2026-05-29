import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';

/// A consistent collapsing header used by the main discovery surfaces so every
/// screen shares the same height, title treatment and action layout.
class PoddiumSliverHeader extends StatelessWidget {
  final String title;
  final String? backgroundImageUrl;
  final List<Widget> actions;
  final bool pinned;

  const PoddiumSliverHeader({
    super.key,
    required this.title,
    this.backgroundImageUrl,
    this.actions = const [],
    this.pinned = true,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: pinned,
      backgroundColor: Colors.transparent,
      actions: actions.isEmpty ? null : [...actions, const SizedBox(width: 8)],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Text(
          title,
          style: const TextStyle(
            letterSpacing: 2,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (backgroundImageUrl != null)
              Opacity(
                opacity: 0.3,
                child: Image.network(
                  backgroundImageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.06),
                      AppColors.background,
                    ],
                  ),
                ),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.background],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared back button so every secondary screen uses the same affordance.
class PoddiumBackButton extends StatelessWidget {
  const PoddiumBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(LucideIcons.arrowLeft, size: 20),
      tooltip: 'Back',
      onPressed: () => Navigator.maybePop(context),
    );
  }
}
