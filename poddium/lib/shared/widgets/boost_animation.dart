import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';

class BoostAnimationOverlay extends StatelessWidget {
  final String boostType;
  const BoostAnimationOverlay({super.key, required this.boostType});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;

    switch (boostType) {
      case 'Rocket':
        icon = LucideIcons.rocket;
        color = Colors.orangeAccent;
        break;
      case 'Fire':
        icon = LucideIcons.flame;
        color = Colors.redAccent;
        break;
      case 'Crown':
        icon = LucideIcons.crown;
        color = Colors.yellowAccent;
        break;
      default:
        icon = LucideIcons.heart;
        color = Colors.pinkAccent;
    }

    return IgnorePointer(
      child: FadeInUp(
        duration: const Duration(seconds: 2),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElasticIn(
                child: Icon(icon, size: 120, color: color.withValues(alpha: 0.8)),
              ),
              const SizedBox(height: 16),
              Pulse(
                infinite: true,
                child: Text(
                  'BOOST!',
                  style: TextStyle(
                    color: color,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
