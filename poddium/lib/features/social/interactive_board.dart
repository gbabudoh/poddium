import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import 'package:poddium/core/services/backend_service.dart';
import 'poll_widget.dart';

class InteractiveBoard extends StatefulWidget {
  final bool isLive;
  final String poddiumId;

  const InteractiveBoard({
    super.key, 
    required this.isLive, 
    this.poddiumId = 'demo_poddium',
  });

  @override
  State<InteractiveBoard> createState() => _InteractiveBoardState();
}

class _InteractiveBoardState extends State<InteractiveBoard> {
  final TextEditingController _textController = TextEditingController();
  List<dynamic> _interactions = [];
  bool _isLoading = true;
  bool _isPosting = false;

  @override
  void initState() {
    super.initState();
    _fetchInteractions();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _fetchInteractions() async {
    final data = await BackendService().getInteractiveBoardContent(widget.poddiumId);
    if (mounted) {
      setState(() {
        _interactions = data;
        _isLoading = false;
      });
    }
  }

  Future<void> _postInteraction() async {
    if (_textController.text.trim().isEmpty) return;

    setState(() => _isPosting = true);
    
    final success = await BackendService().postInteraction(widget.poddiumId, {
      'user': 'DemoUser', // Hardcoded for simplified demo
      'type': widget.isLive ? 'question' : 'comment',
      'content': _textController.text.trim(),
      'timestamp': widget.isLive ? null : '02:45', // Mock timestamp for VOD
    });

    if (mounted) {
      if (success) {
        _textController.clear();
        await _fetchInteractions(); // Refresh list
      }
      setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.isLive ? 'LIVE BOARD' : 'DISCUSSION',
                  style: const TextStyle(
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.primary,
                  ),
                ),
                Row(
                  children: [
                    const Icon(LucideIcons.users, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      widget.isLive ? '${_interactions.length + 1200} active' : '${_interactions.length} comments',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: widget.isLive ? _interactions.length + 1 : _interactions.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 20),
                  itemBuilder: (context, index) {
                    if (index == 0 && widget.isLive) {
                      return const PollWidget(
                        pollId: 'poll_demo',
                        question: 'Should we add more metal to this mix?',
                        options: ['Hell Yeah!', 'Maybe Less', 'It is perfect'],
                      );
                    }
                    
                    final itemIndex = widget.isLive ? index - 1 : index;
                    final item = _interactions[itemIndex];
                    
                    return FadeInUp(
                      delay: Duration(milliseconds: itemIndex * 50),
                      child: _buildInteractionItem(context, item, itemIndex),
                    );
                  },
                ),
          ),
          _buildInputField(context),
        ],
      ),
    );
  }

  Widget _buildInteractionItem(BuildContext context, dynamic item, int index) {
    // Handling both mock data (if fetch fails/placeholder) and real data
    final String username = item['username'] ?? 'User_${index + 100}';
    final String content = item['content'] ?? (index % 3 == 0 
      ? 'This point about the creator economy is absolutely spot on!' 
      : 'Great session so far!');
    final String? timestamp = item['board_timestamp'];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=$username'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    username,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(width: 8),
                  if (timestamp != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        timestamp,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                content,
                style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          children: [
            IconButton(
              onPressed: () {},
              icon: Icon(
                LucideIcons.chevronUp,
                size: 20,
                color: index == 0 ? AppColors.primary : AppColors.textSecondary,
              ),
              visualDensity: VisualDensity.compact,
            ),
            Text(
              '${(10 - index) * 5 + (item['id'] ?? 0)}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: index == 0 ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInputField(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _textController,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: widget.isLive ? 'Ask a question...' : 'Add a comment...',
                  hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _postInteraction(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: _isPosting ? null : _postInteraction,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: _isPosting ? null : AppColors.premiumGradient,
                color: _isPosting ? Colors.white10 : null,
              ),
              child: _isPosting 
                ? const SizedBox(
                    width: 20, 
                    height: 20, 
                    child: Padding(
                      padding: EdgeInsets.all(14.0),
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  )
                : const Icon(LucideIcons.send, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
