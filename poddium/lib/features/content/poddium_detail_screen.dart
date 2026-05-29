import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/poddium_content.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/network_image_box.dart';
import 'package:poddium/features/content/stream_playback_screen.dart';
import 'package:poddium/features/content/checkout_sheet.dart';

class PoddiumDetailScreen extends StatefulWidget {
  final PoddiumContent content;

  const PoddiumDetailScreen({super.key, required this.content});

  @override
  State<PoddiumDetailScreen> createState() => _PoddiumDetailScreenState();
}

class _PoddiumDetailScreenState extends State<PoddiumDetailScreen> {
  int? _selectedTrackIndex;

  PoddiumContent get _content => widget.content;
  bool get _isFree => _content.isFree;
  bool get _canJoin => _isFree || _selectedTrackIndex != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Hero(
              tag: _content.imageUrl.isEmpty ? _content.id : _content.imageUrl,
              child: NetworkImageBox(url: _content.imageUrl),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.background],
                ),
              ),
            ),
          ),
          CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                leading: IconButton(
                  icon: const Icon(LucideIcons.chevronLeft, color: Colors.white),
                  tooltip: 'Back',
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 200),
                      FadeInUp(child: _buildCreatorRow()),
                      const SizedBox(height: 8),
                      FadeInUp(
                        delay: const Duration(milliseconds: 200),
                        child: Text(
                          _content.title,
                          style: Theme.of(context).textTheme.displayLarge,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FadeInUp(
                        delay: const Duration(milliseconds: 400),
                        child: _buildMetaRow(),
                      ),
                      const SizedBox(height: 40),
                      FadeInUp(
                        delay: const Duration(milliseconds: 600),
                        child: _isFree ? _buildFreeIndicator() : _buildOrderTrackSection(context),
                      ),
                      const SizedBox(height: 40),
                      FadeInUp(
                        delay: const Duration(milliseconds: 800),
                        child: _buildJoinButton(context),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        'Description',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'In this PODDIUM session, ${_content.creator} dives deep into the future of decentralized content and how creators can own their audience.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.6,
                            ),
                      ),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCreatorRow() {
    return Row(
      children: [
        Text(
          _content.creator.toUpperCase(),
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const Spacer(),
        _formatChip(),
        if (_isFree) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.5)),
            ),
            child: const Text(
              'FREE',
              style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 10),
            ),
          ),
        ],
      ],
    );
  }

  Widget _formatChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_content.isAudio ? LucideIcons.mic2 : LucideIcons.video, size: 12, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            _content.isAudio ? 'AUDIO' : 'VIDEO',
            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow() {
    return Row(
      children: [
        const Icon(LucideIcons.users, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text('${Formatters.compactCount(_content.audienceCount)} Joining',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(width: 24),
        const Icon(LucideIcons.clock, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(_content.durationLabel ?? '45 min', style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }

  Widget _buildJoinButton(BuildContext context) {
    final label = _isFree
        ? 'ENTER STAGE'
        : (_canJoin ? 'CHECKOUT & JOIN' : 'SELECT A TRACK TO JOIN');
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _canJoin ? () => _handleJoin(context) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _canJoin ? AppColors.primary : AppColors.surface,
          disabledBackgroundColor: AppColors.surface,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildFreeIndicator() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.greenAccent.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.2)),
      ),
      child: const Row(
        children: [
          Icon(LucideIcons.unlock, color: Colors.greenAccent),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Open Access', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                SizedBox(height: 4),
                Text('This creator has made this session free for all pedestal listeners.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTrackSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SELECT YOUR TRACK',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildOrderCard(
                0,
                'Normal Order',
                'Immediate access to equipment & stream.',
                Formatters.price(_content.price),
                LucideIcons.package,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildOrderCard(
                1,
                'Preorder',
                'Early-access content & founding badge.',
                Formatters.price(_content.preorderPrice),
                LucideIcons.award,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderCard(int index, String title, String desc, String price, IconData icon) {
    final isSelected = _selectedTrackIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTrackIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.white.withValues(alpha: 0.1),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary, size: 24),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text(desc, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Future<void> _handleJoin(BuildContext context) async {
    if (_isFree) {
      _navigateToStream(context);
      return;
    }

    final trackLabel = _selectedTrackIndex == 1 ? 'Preorder' : 'Normal';
    final result = await showModalBottomSheet<CheckoutResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CheckoutSheet(
        content: _content,
        trackIndex: _selectedTrackIndex!,
        trackLabel: trackLabel,
      ),
    );

    if (!context.mounted || result == null) return;

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.green, content: Text('Order confirmed. Welcome to the stage!')),
      );
      _navigateToStream(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.red, content: Text('Payment failed. Please try again.')),
      );
    }
  }

  void _navigateToStream(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StreamPlaybackScreen(content: _content),
      ),
    );
  }
}
