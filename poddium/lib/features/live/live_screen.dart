import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/poddium_content.dart';
import '../../core/services/content_repository.dart';
import '../../shared/widgets/content_card.dart';
import '../../shared/widgets/poddium_sliver_header.dart';
import '../content/poddium_detail_screen.dart';

/// Real-time surface that pulls together every session that is live right now,
/// regardless of format. This is the app's "happening now" hook.
class LiveScreen extends StatelessWidget {
  const LiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = ContentRepository();
    final audio = repo.liveAudio();
    final video = repo.liveVideo();
    final totalActive = [...audio, ...video].fold<int>(0, (sum, c) => sum + c.audienceCount);

    void open(PoddiumContent c) => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PoddiumDetailScreen(content: c)),
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          PoddiumSliverHeader(
            title: 'LIVE NOW',
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(
                  child: Pulse(
                    infinite: true,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${audio.length + video.length} ON AIR',
                        style: const TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPulseBanner(totalActive),
                  const SizedBox(height: 28),
                  _SectionLabel(icon: LucideIcons.video, text: 'VIDEO STAGES'),
                  const SizedBox(height: 16),
                  ...video.asMap().entries.map((e) => FadeInUp(
                        delay: Duration(milliseconds: e.key * 80),
                        child: FeatureContentCard(content: e.value, onTap: () => open(e.value)),
                      )),
                  const SizedBox(height: 16),
                  _SectionLabel(icon: LucideIcons.mic2, text: 'AUDIO STAGES'),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 210,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.zero,
                      itemCount: audio.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 16),
                      itemBuilder: (context, i) => FadeInRight(
                        delay: Duration(milliseconds: i * 80),
                        child: CompactContentCard(content: audio[i], onTap: () => open(audio[i])),
                      ),
                    ),
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPulseBanner(int totalActive) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.premiumGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.radio, color: Colors.white, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$totalActive people tuned in',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Jump into a stage and join the conversation.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String text;
  const _SectionLabel({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
