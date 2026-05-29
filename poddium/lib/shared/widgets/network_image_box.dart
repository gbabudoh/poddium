import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';

/// A network image that always shows a graceful loading shimmer and a
/// fallback placeholder on error, instead of flashing a broken-image box.
///
/// Use this everywhere card/hero artwork is rendered from a remote URL.
class NetworkImageBox extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final double opacity;

  const NetworkImageBox({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.opacity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return _placeholder();
    }

    final image = Image.network(
      url,
      fit: fit,
      width: width,
      height: height,
      opacity: AlwaysStoppedAnimation(opacity),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _placeholder(loading: true);
      },
      errorBuilder: (context, error, stack) => _placeholder(),
    );

    return image;
  }

  Widget _placeholder({bool loading = false}) {
    return Container(
      width: width,
      height: height,
      color: AppColors.surface,
      child: Center(
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            : Icon(
                LucideIcons.image,
                color: AppColors.textSecondary.withValues(alpha: 0.4),
                size: 28,
              ),
      ),
    );
  }
}
