import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/poddium_content.dart';
import '../../core/utils/formatters.dart';
import 'network_image_box.dart';

/// Large feature card (full-width, image background) used for hero/feed items.
class FeatureContentCard extends StatelessWidget {
  final PoddiumContent content;
  final VoidCallback onTap;
  final double height;

  const FeatureContentCard({
    super.key,
    required this.content,
    required this.onTap,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Semantics(
        button: true,
        label: '${content.title} by ${content.creator}, '
            '${content.isFree ? 'free' : Formatters.price(content.price)}',
        child: Container(
          margin: const EdgeInsets.only(bottom: 20),
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(28)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetworkImageBox(url: content.imageUrl),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withValues(alpha: 0.85), Colors.transparent],
                  ),
                ),
              ),
              Positioned(
                top: 16,
                right: 16,
                child: _Badges(content: content),
              ),
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      content.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(LucideIcons.users, size: 14, color: Colors.white70),
                        const SizedBox(width: 6),
                        Text(
                          '${Formatters.compactCount(content.audienceCount)} active',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact card (fixed width) for horizontal carousels.
class CompactContentCard extends StatelessWidget {
  final PoddiumContent content;
  final VoidCallback onTap;
  final double width;

  const CompactContentCard({
    super.key,
    required this.content,
    required this.onTap,
    this.width = 160,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Semantics(
        button: true,
        label: '${content.title} by ${content.creator}, '
            '${content.isFree ? 'free' : Formatters.price(content.price)}',
        child: Container(
          width: width,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetworkImageBox(url: content.imageUrl),
                    Positioned(top: 10, right: 10, child: _Badges(content: content)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      content.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${Formatters.compactCount(content.audienceCount)} listening',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal list tile for "binge" style lists.
class ContentListTile extends StatelessWidget {
  final PoddiumContent content;
  final VoidCallback onTap;

  const ContentListTile({super.key, required this.content, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Semantics(
        button: true,
        label: '${content.title} by ${content.creator}, '
            '${content.isFree ? 'free' : Formatters.price(content.price)}',
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: NetworkImageBox(url: content.imageUrl, width: 64, height: 64),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(content.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${content.creator}${content.durationLabel != null ? ' • ${content.durationLabel}' : ''}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _PriceChip(content: content),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badges extends StatelessWidget {
  final PoddiumContent content;
  const _Badges({required this.content});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: content.isFree ? Colors.greenAccent : AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            content.isFree ? 'FREE' : Formatters.price(content.price),
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 9),
          ),
        ),
        if (content.isLive) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)),
            child: const Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 9)),
          ),
        ],
      ],
    );
  }
}

class _PriceChip extends StatelessWidget {
  final PoddiumContent content;
  const _PriceChip({required this.content});

  @override
  Widget build(BuildContext context) {
    final color = content.isFree ? Colors.greenAccent : AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        Formatters.price(content.price),
        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold),
      ),
    );
  }
}
