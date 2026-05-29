import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/poddium_content.dart';
import '../../core/services/content_repository.dart';
import '../../shared/widgets/content_card.dart';
import '../../shared/widgets/state_views.dart';
import '../content/poddium_detail_screen.dart';
import '../content/content_list_screen.dart';
import '../content/search_screen.dart';

/// Unified discovery surface that merges the former "Edge" regional feed and
/// the "Discover" curated catalog. A format filter (All / Audio / Video)
/// replaces the old format-specific tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

enum _Filter { all, audio, video }

class _HomeScreenState extends State<HomeScreen> {
  final _repo = ContentRepository();
  String _region = 'US-EAST';

  _Filter _filter = _Filter.all;
  List<PoddiumContent> _regional = [];
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final feed = await _repo.regionalFeed(_region);
      if (!mounted) return;
      setState(() {
        _regional = feed;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  bool _matches(PoddiumContent c) {
    switch (_filter) {
      case _Filter.all:
        return true;
      case _Filter.audio:
        return c.isAudio;
      case _Filter.video:
        return c.isVideo;
    }
  }

  void _open(PoddiumContent content) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PoddiumDetailScreen(content: content)),
    );
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  void _openList(String title, List<PoddiumContent> items) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ContentListScreen(title: title, items: items)),
    );
  }

  Future<void> _pickRegion() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _RegionPicker(current: _region),
    );
    if (selected != null && selected != _region) {
      setState(() => _region = selected);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final featured = _repo.featured();
    final liveAudio = _repo.liveAudio().where(_matches).toList();
    final vods = _repo.videoVods().where(_matches).toList();
    final binge = _repo.bingeAudio().where(_matches).toList();
    final regional = _regional.where(_matches).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              floating: true,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                title: Text(
                  'PODDIUM',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24, letterSpacing: 2),
                ),
              ),
              actions: [
                IconButton(
                  onPressed: _openSearch,
                  icon: const Icon(LucideIcons.search, size: 20),
                  tooltip: 'Search',
                ),
                const SizedBox(width: 8),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRegionChip(),
                    const SizedBox(height: 16),
                    _buildFilterRow(),
                    const SizedBox(height: 24),
                    const _SectionLabel('THE PEDESTAL'),
                    const SizedBox(height: 16),
                    FeatureContentCard(content: featured, height: 360, onTap: () => _open(featured)),
                    const SizedBox(height: 24),
                    _buildNearbySection(regional),
                    if (liveAudio.isNotEmpty) ...[
                      _SectionHeader(
                        title: 'Live Audio Stages',
                        onViewAll: () => _openList('Live Audio Stages', _repo.liveAudio()),
                      ),
                      const SizedBox(height: 16),
                      _buildCarousel(liveAudio),
                      const SizedBox(height: 32),
                    ],
                    if (vods.isNotEmpty) ...[
                      _SectionHeader(
                        title: 'Video PODDIUMs',
                        onViewAll: () => _openList('Video PODDIUMs', _repo.videoVods()),
                      ),
                      const SizedBox(height: 16),
                      _buildCarousel(vods),
                      const SizedBox(height: 32),
                    ],
                    if (binge.isNotEmpty) ...[
                      _SectionHeader(
                        title: 'Binge Listening',
                        onViewAll: () => _openList('Binge Listening', _repo.bingeAudio()),
                      ),
                      const SizedBox(height: 16),
                      ...binge.map((c) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: ContentListTile(content: c, onTap: () => _open(c)),
                          )),
                    ],
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNearbySection(List<PoddiumContent> regional) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('NEARBY ON THE EDGE'),
        const SizedBox(height: 16),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: LoadingView(label: 'Finding sessions near you...'),
          )
        else if (_error)
          MessageView.error(onRetry: _load)
        else if (regional.isEmpty)
          MessageView.empty(
            title: 'Nothing nearby yet',
            message: 'No $_region sessions match this filter right now. Pull to refresh.',
            icon: LucideIcons.mapPin,
          )
        else
          ...List.generate(regional.length, (i) {
            final c = regional[i];
            return FadeInUp(
              delay: Duration(milliseconds: i * 80),
              child: FeatureContentCard(content: c, onTap: () => _open(c)),
            );
          }),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildCarousel(List<PoddiumContent> items) {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (context, i) => FadeInRight(
          delay: Duration(milliseconds: i * 80),
          child: CompactContentCard(content: items[i], onTap: () => _open(items[i])),
        ),
      ),
    );
  }

  Widget _buildRegionChip() {
    return GestureDetector(
      onTap: _pickRegion,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.mapPin, size: 14, color: AppColors.primary),
            const SizedBox(width: 8),
            Text('NEARBY: $_region',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 11)),
            const SizedBox(width: 8),
            const Text('• 12ms', style: TextStyle(color: Colors.green, fontSize: 10)),
            const SizedBox(width: 6),
            const Icon(LucideIcons.chevronDown, size: 14, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    return Row(
      children: [
        _filterChip('All', _Filter.all, LucideIcons.layoutGrid),
        const SizedBox(width: 8),
        _filterChip('Audio', _Filter.audio, LucideIcons.mic2),
        const SizedBox(width: 8),
        _filterChip('Video', _Filter.video, LucideIcons.video),
      ],
    );
  }

  Widget _filterChip(String label, _Filter value, IconData icon) {
    final selected = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: selected ? Colors.white : AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
        fontSize: 12,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;
  const _SectionHeader({required this.title, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 20)),
        TextButton(onPressed: onViewAll, child: const Text('View All', style: TextStyle(color: AppColors.primary))),
      ],
    );
  }
}

/// Bottom sheet for choosing the regional edge feed.
class _RegionPicker extends StatelessWidget {
  final String current;
  const _RegionPicker({required this.current});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).padding.bottom + 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'CHOOSE YOUR EDGE',
            style: TextStyle(letterSpacing: 2, fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Sessions are routed from the region closest to you for lowest latency.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          ...ContentRepository.regions.map((region) {
            final selected = region == current;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => Navigator.pop(context, region),
              leading: Icon(
                LucideIcons.mapPin,
                color: selected ? AppColors.primary : AppColors.textSecondary,
                size: 20,
              ),
              title: Text(
                region,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              trailing: selected
                  ? const Icon(LucideIcons.check, color: AppColors.primary, size: 20)
                  : null,
            );
          }),
        ],
      ),
    );
  }
}
