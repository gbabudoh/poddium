import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../core/models/poddium_content.dart';
import '../../shared/widgets/content_card.dart';
import '../../shared/widgets/poddium_sliver_header.dart';
import '../../shared/widgets/state_views.dart';
import 'poddium_detail_screen.dart';

/// Generic vertical list of content, used by every "View All" action so each
/// section can drill into its full catalog.
class ContentListScreen extends StatelessWidget {
  final String title;
  final List<PoddiumContent> items;

  const ContentListScreen({super.key, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    void open(PoddiumContent c) => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PoddiumDetailScreen(content: c)),
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          PoddiumSliverHeader(title: title.toUpperCase()),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: MessageView.empty(
                title: 'Nothing here yet',
                message: 'Check back soon for more sessions.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, i) => FadeInUp(
                  delay: Duration(milliseconds: i * 50),
                  child: ContentListTile(content: items[i], onTap: () => open(items[i])),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
