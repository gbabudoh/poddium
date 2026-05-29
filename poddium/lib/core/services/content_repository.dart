import '../models/poddium_content.dart';
import 'backend_service.dart';

/// Centralizes content sourcing so every surface shows consistent titles,
/// creators, artwork and pricing for the same item. Live regional content is
/// fetched from the backend; the curated demo catalog is deterministic.
class ContentRepository {
  ContentRepository({BackendService? backend}) : _backend = backend ?? BackendService();

  final BackendService _backend;

  /// Live regional feed, mapped into typed [PoddiumContent].
  Future<List<PoddiumContent>> regionalFeed(String region) async {
    final raw = await _backend.getRegionalFeed(region);
    return [
      for (var i = 0; i < raw.length; i++)
        if (raw[i] is Map<String, dynamic>)
          PoddiumContent.fromFeedJson(raw[i] as Map<String, dynamic>, index: i),
    ];
  }

  // ---- Curated demo catalog (stable ids -> stable pricing) ----

  static const _liveAudio = [
    PoddiumContent(
      id: 'la_0',
      title: 'The Art of Storytelling',
      creator: 'Sarah Jenkins',
      imageUrl: 'https://images.unsplash.com/photo-1478737270239-2f02b77fc618?w=400',
      price: 0,
      format: PoddiumFormat.audio,
      isLive: true,
      audienceCount: 1240,
    ),
    PoddiumContent(
      id: 'la_1',
      title: 'Crypto Mornings',
      creator: 'Marcus Neo',
      imageUrl: 'https://images.unsplash.com/photo-1516280440614-37939bbacd81?w=400',
      price: 14.99,
      format: PoddiumFormat.audio,
      isLive: true,
      audienceCount: 880,
    ),
    PoddiumContent(
      id: 'la_2',
      title: 'Tech Deep Dive',
      creator: 'Elena Rodriguez',
      imageUrl: 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=400',
      price: 0,
      format: PoddiumFormat.audio,
      isLive: true,
      audienceCount: 2100,
    ),
  ];

  static const _liveVideo = [
    PoddiumContent(
      id: 'lv_0',
      title: 'Design Review Live',
      creator: 'Alex G.',
      imageUrl: 'https://images.unsplash.com/photo-1550745165-9bc0b252726f?w=600',
      price: 24.99,
      format: PoddiumFormat.video,
      isLive: true,
      audienceCount: 5400,
    ),
    PoddiumContent(
      id: 'lv_1',
      title: 'Gaming & Vibing',
      creator: 'Sarah J.',
      imageUrl: 'https://images.unsplash.com/photo-1542751371-adc38448a05e?w=600',
      price: 0,
      format: PoddiumFormat.video,
      isLive: true,
      audienceCount: 12400,
    ),
    PoddiumContent(
      id: 'lv_2',
      title: 'Late Night Podcast',
      creator: 'Marcus N.',
      imageUrl: 'https://images.unsplash.com/photo-1598488035139-bdbb2231ce04?w=600',
      price: 24.99,
      format: PoddiumFormat.video,
      isLive: true,
      audienceCount: 3300,
    ),
  ];

  List<PoddiumContent> liveAudio() => _liveAudio;
  List<PoddiumContent> liveVideo() => _liveVideo;

  /// Featured hero item for the Home surface.
  PoddiumContent featured() => const PoddiumContent(
        id: 'feat_0',
        title: 'The Future of Creator Economy',
        creator: 'Alex Rivera',
        imageUrl: 'https://images.unsplash.com/photo-1590602847861-f357a9332bbc?auto=format&fit=crop&q=80&w=800',
        price: 29.99,
        format: PoddiumFormat.video,
        isLive: true,
        audienceCount: 12400,
      );

  /// Pre-recorded audio episodes.
  List<PoddiumContent> bingeAudio() => List.generate(4, (i) {
        final isFree = i.isEven;
        return PoddiumContent(
          id: 'ba_$i',
          title: 'Mastering the Craft #${i + 1}',
          creator: 'Sarah Jenkins',
          imageUrl: 'https://picsum.photos/seed/audio$i/400/400',
          price: isFree ? 0 : 4.99,
          format: PoddiumFormat.audio,
          isLive: false,
          audienceCount: 2000 + i * 350,
          durationLabel: '45m',
        );
      });

  /// Pre-recorded video VODs.
  List<PoddiumContent> videoVods() => List.generate(4, (i) {
        final isFree = i % 3 == 0;
        return PoddiumContent(
          id: 'vod_$i',
          title: 'Video Insight #${i + 1}',
          creator: 'Studio $i',
          imageUrl: 'https://picsum.photos/seed/vod$i/400/300',
          price: isFree ? 0 : 9.99,
          format: PoddiumFormat.video,
          isLive: false,
          audienceCount: 250000 - i * 12000,
          durationLabel: '12:45',
        );
      });

  /// Library: items the user has saved or purchased (demo subset).
  List<PoddiumContent> library() => [
        _liveAudio[0],
        bingeAudio()[1],
        _liveVideo[0],
        videoVods()[2],
      ];

  /// Regions the user can browse for "Nearby on the Edge".
  static const List<String> regions = [
    'US-EAST',
    'US-WEST',
    'EU-WEST',
    'EU-CENTRAL',
    'ASIA-PACIFIC',
    'AFRICA',
  ];

  /// Every curated item in one list (used for search and "View All").
  List<PoddiumContent> allContent() => [
        featured(),
        ..._liveAudio,
        ..._liveVideo,
        ...bingeAudio(),
        ...videoVods(),
      ];

  /// Case-insensitive search across title and creator of the curated catalog.
  List<PoddiumContent> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final seen = <String>{};
    return allContent().where((c) {
      if (!seen.add(c.id)) return false;
      return c.title.toLowerCase().contains(q) || c.creator.toLowerCase().contains(q);
    }).toList();
  }

}
