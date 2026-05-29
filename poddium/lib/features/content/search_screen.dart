import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/poddium_content.dart';
import '../../core/services/content_repository.dart';
import '../../shared/widgets/content_card.dart';
import '../../shared/widgets/state_views.dart';
import 'poddium_detail_screen.dart';

/// Live search over the catalog by title or creator.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _repo = ContentRepository();
  final _controller = TextEditingController();
  final _focus = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _open(PoddiumContent c) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PoddiumDetailScreen(content: c)),
      );

  @override
  Widget build(BuildContext context) {
    final results = _repo.search(_query);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        titleSpacing: 0,
        title: _buildSearchField(),
      ),
      body: _buildBody(results),
    );
  }

  Widget _buildSearchField() {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.search, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              textInputAction: TextInputAction.search,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
              decoration: const InputDecoration(
                hintText: 'Search sessions or creators...',
                hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                border: InputBorder.none,
                isCollapsed: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () {
                _controller.clear();
                setState(() => _query = '');
              },
              child: const Icon(LucideIcons.x, size: 18, color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(List<PoddiumContent> results) {
    if (_query.trim().isEmpty) {
      return MessageView.empty(
        title: 'Search PODDIUM',
        message: 'Find live stages, podcasts and creators by name.',
        icon: LucideIcons.search,
      );
    }
    if (results.isEmpty) {
      return MessageView.empty(
        title: 'No results',
        message: 'Nothing matched "$_query". Try a different term.',
        icon: LucideIcons.searchX,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      itemCount: results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, i) => ContentListTile(content: results[i], onTap: () => _open(results[i])),
    );
  }
}
