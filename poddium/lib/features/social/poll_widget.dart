import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/backend_service.dart';
import 'package:animate_do/animate_do.dart';

class PollWidget extends StatefulWidget {
  final String pollId;
  final String question;
  final List<String> options;
  final Map<int, int> initialVotes;

  const PollWidget({
    super.key,
    required this.pollId,
    required this.question,
    required this.options,
    this.initialVotes = const {},
  });

  @override
  State<PollWidget> createState() => _PollWidgetState();
}

class _PollWidgetState extends State<PollWidget> {
  int? _votedIndex;
  late Map<int, int> _votes;

  @override
  void initState() {
    super.initState();
    _votes = Map.from(widget.initialVotes);
  }

  void _handleVote(int index) async {
    if (_votedIndex != null) return;
    
    final success = await BackendService().voteInPoll(widget.pollId, index);
    if (success) {
      setState(() {
        _votedIndex = index;
        _votes[index] = (_votes[index] ?? 0) + 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalVotes = _votes.values.fold(0, (sum, v) => sum + v);
    if (totalVotes == 0) totalVotes = 1; // Prevent div by zero

    return FadeInUp(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.poll, color: AppColors.primary, size: 16),
                SizedBox(width: 8),
                Text('LIVE POLL', style: TextStyle(letterSpacing: 1.5, fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 12),
            Text(widget.question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),
            ...List.generate(widget.options.length, (index) {
              final voteCount = _votes[index] ?? 0;
              final percentage = voteCount / totalVotes;
              final isSelected = _votedIndex == index;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => _handleVote(index),
                  child: Stack(
                    children: [
                      Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        width: MediaQuery.of(context).size.width * 0.7 * percentage,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(widget.options[index], style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                            if (_votedIndex != null)
                              Text('${(percentage * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
