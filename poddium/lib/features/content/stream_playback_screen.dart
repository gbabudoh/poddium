import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/poddium_content.dart';
import '../../shared/widgets/live_stream_player.dart';
import '../social/interactive_board.dart';
import '../social/tipping_bottom_sheet.dart';
import '../../core/services/backend_service.dart';

class StreamPlaybackScreen extends StatelessWidget {
  final PoddiumContent content;

  const StreamPlaybackScreen({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final isPremium = !content.isFree;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Row(
          children: [
            Flexible(
              child: Text(
                content.title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(width: 8),
            _stageBadge(isPremium),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          LiveStreamPlayer(
            streamUrl: BackendService.owncastStreamUrl,
            isAudioOnly: content.isAudio,
          ),
          Expanded(
            child: InteractiveBoard(isLive: content.isLive, poddiumId: content.id),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (context) => TippingBottomSheet(creatorId: content.id),
        ),
        backgroundColor: AppColors.primary,
        icon: const Icon(LucideIcons.heart, color: Colors.white),
        label: const Text('Boost', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _stageBadge(bool isPremium) {
    final color = isPremium ? AppColors.primary : Colors.greenAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        isPremium ? 'PREMIUM STAGE' : 'OPEN STAGE',
        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
    );
  }
}
