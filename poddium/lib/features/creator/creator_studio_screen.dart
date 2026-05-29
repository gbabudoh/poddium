import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import 'broadcasting_screen.dart';
import '../analytics/engagement_analytics_screen.dart';
import 'earning_dashboard_screen.dart';
import 'theme_customizer_screen.dart';
import '../../core/services/backend_service.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class CreatorStudioScreen extends StatelessWidget {
  const CreatorStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('CREATOR STUDIO', style: TextStyle(letterSpacing: 2, fontSize: 14, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(LucideIcons.x, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInDown(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'The Pedestal Awaits',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose your broadcasting format to reach your community.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            _buildFlowSection(
              context,
              title: 'LIVE SESSIONS',
              options: [
                _CreatorOption(
                  title: 'Audio PODDIUM',
                  desc: 'Host a real-time town hall or acoustic stage.',
                  icon: LucideIcons.mic2,
                  color: AppColors.primary,
                  onTap: () => _startSetupFlow(context, 'Audio Live'),
                ),
                _CreatorOption(
                  title: 'Video PODDIUM',
                  desc: 'HD streaming with real-time filters and branding.',
                  icon: LucideIcons.video,
                  color: Colors.pinkAccent,
                  onTap: () => _startSetupFlow(context, 'Video Live'),
                ),
              ],
            ),
            const SizedBox(height: 40),
            _buildFlowSection(
              context,
              title: 'PRE-RECORDED CONTENT',
              options: [
                _CreatorOption(
                  title: 'High-Fidelity Upload',
                  desc: 'Upload 4K video or lossless audio series.',
                  icon: LucideIcons.uploadCloud,
                  color: AppColors.secondary,
                  onTap: () => _startSetupFlow(context, 'Prerecorded Upload'),
                ),
              ],
            ),
            _CreatorOption(
              title: 'Earning Dashboard',
              desc: 'Visualize your revenue and order history from PostgreSQL.',
              icon: LucideIcons.dollarSign,
              color: Colors.greenAccent,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EarningDashboardScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _CreatorOption(
              title: 'Brand Customizer',
              desc: 'Personalize your stage with custom colors and fonts.',
              icon: LucideIcons.palette,
              color: Colors.pinkAccent,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ThemeCustomizerScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _CreatorOption(
              title: 'Engagement Analytics',
              desc: 'Heatmaps and sentiment analysis for your content.',
              icon: LucideIcons.barChart3,
              color: Colors.orangeAccent,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EngagementAnalyticsScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _CreatorOption(
              title: 'Launch Live Poll',
              desc: 'Get instant feedback from your community.',
              icon: LucideIcons.listChecks,
              color: Colors.blueAccent,
              onTap: () => _showPollCreationDialog(context),
            ),
            const SizedBox(height: 60),
            _buildRegionInfo(context),
          ],
        ),
      ),
    );
  }

  void _startSetupFlow(BuildContext context, String type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SetupFlowBottomSheet(type: type),
    );
  }

  Widget _buildFlowSection(BuildContext context, {required String title, required List<Widget> options}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        ...options.expand((opt) => [opt, const SizedBox(height: 16)]).toList()..removeLast(),
      ],
    );
  }

  Widget _buildRegionInfo(BuildContext context) {
    return FadeInUp(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(LucideIcons.globe, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 16),
                const Text(
                  'Edge Network Status',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Your PODDIUM will be broadcast via the closest region for minimum latency. Optimal routing detected: US-EAST (Virginia).',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatusDot('US', true),
                _buildStatusDot('EU', true),
                _buildStatusDot('ASIA', true),
                _buildStatusDot('AFRICA', true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDot(String label, bool active) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? Colors.greenAccent : Colors.grey,
            shape: BoxShape.circle,
            boxShadow: [
              if (active)
                BoxShadow(color: Colors.greenAccent.withValues(alpha: 0.4), blurRadius: 4, spreadRadius: 1),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showPollCreationDialog(BuildContext context) {
    String question = '';
    List<String> options = ['', ''];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('CREATE LIVE POLL', style: TextStyle(letterSpacing: 1.5, fontSize: 14, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (v) => question = v,
                decoration: const InputDecoration(labelText: 'Question', labelStyle: TextStyle(color: AppColors.textSecondary)),
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (v) => options[0] = v,
                decoration: const InputDecoration(labelText: 'Option 1', labelStyle: TextStyle(color: AppColors.textSecondary)),
                style: const TextStyle(color: Colors.white),
              ),
              TextField(
                onChanged: (v) => options[1] = v,
                decoration: const InputDecoration(labelText: 'Option 2', labelStyle: TextStyle(color: AppColors.textSecondary)),
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () async {
              if (question.isNotEmpty && options.every((o) => o.isNotEmpty)) {
                final pollId = await BackendService().createPoll('creator_123', question, options);
                if (pollId != null && context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(backgroundColor: Colors.green, content: Text('Poll Launched on the Live Board!')),
                  );
                }
              }
            },
            child: const Text('LAUNCH'),
          ),
        ],
      ),
    );
  }
}

class _CreatorOption extends StatelessWidget {
  final String title;
  final String desc;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CreatorOption({
    required this.title,
    required this.desc,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FadeInRight(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.03)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(desc, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight, color: AppColors.textSecondary, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetupFlowBottomSheet extends StatelessWidget {
  final String type;
  const _SetupFlowBottomSheet({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).padding.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Setup $type',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          const _InputField(label: 'Title', hint: 'Give your PODDIUM a name...'),
          const SizedBox(height: 16),
          const _InputField(label: 'Description', hint: 'What is this session about?', maxLines: 3),
          const SizedBox(height: 24),
          const Text(
            'ORDER TRACK',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _trackOption('Public', LucideIcons.unlock, true)),
              const SizedBox(width: 12),
              Expanded(child: _trackOption('Preorder', LucideIcons.lock, false)),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => _handleAction(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                type.contains('Upload') ? 'SELECT & UPLOAD' : 'GO TO PEDESTAL',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(BuildContext context) async {
    if (type.contains('Upload')) {
      await _pickAndUploadFile(context);
    } else {
      Navigator.pop(context); // Close bottom sheet
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BroadcastingScreen(
            title: 'My Awesome PODDIUM',
            isVideo: type.contains('Video'),
          ),
        ),
      );
    }
  }

  Future<void> _pickAndUploadFile(BuildContext context) async {
    final backend = BackendService();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final result = await FilePicker.platform.pickFiles(
      type: type.contains('Audio') ? FileType.audio : FileType.video,
    );

    if (result == null || result.files.single.path == null) return;

    final file = File(result.files.single.path!);

    messenger.showSnackBar(
      const SnackBar(content: Text('Starting upload to MinIO...')),
    );

    final success = await backend.uploadFile(file, onProgress: (progress) {
      // In a real app, we'd use a StateProvider to show progress in the UI
      debugPrint('Upload progress: ${(progress * 100).toInt()}%');
    });

    if (success) {
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(backgroundColor: Colors.green, content: Text('Upload successful! Content is now on the Pedestal.')),
      );
      backend.sendNotification('New PODDIUM Uploaded: ${result.files.single.name} is now available!');
    } else {
      messenger.showSnackBar(
        const SnackBar(backgroundColor: Colors.red, content: Text('Upload failed. Check VPS connection.')),
      );
    }
  }

  Widget _trackOption(String label, IconData icon, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: selected ? AppColors.primary : Colors.white12),
      ),
      child: Column(
        children: [
          Icon(icon, color: selected ? AppColors.primary : Colors.white54, size: 20),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: selected ? Colors.white : Colors.white54, fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final String label;
  final String hint;
  final int maxLines;

  const _InputField({required this.label, required this.hint, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextField(
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}
