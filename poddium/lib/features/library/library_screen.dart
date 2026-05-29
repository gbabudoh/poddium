import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/poddium_content.dart';
import '../../core/services/content_repository.dart';
import '../../shared/widgets/content_card.dart';
import '../../shared/widgets/poddium_sliver_header.dart';
import '../../shared/widgets/state_views.dart';
import '../content/poddium_detail_screen.dart';

/// Personal space: saved, purchased and recently played sessions.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _tab = 0;
  final _tabs = const ['Saved', 'Purchased', 'History'];

  @override
  Widget build(BuildContext context) {
    final repo = ContentRepository();
    final items = repo.library();

    void open(PoddiumContent c) => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PoddiumDetailScreen(content: c)),
        );

    // Demo: filter by tab. Purchased = paid items; everything else shows all.
    final filtered = _tab == 1 ? items.where((c) => !c.isFree).toList() : items;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          const PoddiumSliverHeader(title: 'YOUR LIBRARY'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: _buildTabs(),
            ),
          ),
          if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: MessageView.empty(
                title: 'Nothing here yet',
                message: 'Sessions you save or buy will show up in this tab.',
                icon: LucideIcons.bookmark,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, i) => FadeInUp(
                  delay: Duration(milliseconds: i * 60),
                  child: ContentListTile(content: filtered[i], onTap: () => open(filtered[i])),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Row(
      children: List.generate(_tabs.length, (i) {
        final selected = _tab == i;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => setState(() => _tab = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: selected ? AppColors.primary : AppColors.border),
              ),
              child: Text(
                _tabs[i],
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
