import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../creator/creator_studio_screen.dart';
import '../creator/earning_dashboard_screen.dart';
import '../analytics/engagement_analytics_screen.dart';

/// Account hub: identity, quick stats, creator entry points and settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: Colors.transparent,
            title: const Text('PROFILE',
                style: TextStyle(letterSpacing: 2, fontSize: 15, fontWeight: FontWeight.bold)),
            actions: [
              IconButton(onPressed: () {}, icon: const Icon(LucideIcons.bell, size: 20), tooltip: 'Notifications'),
              IconButton(onPressed: () {}, icon: const Icon(LucideIcons.settings, size: 20), tooltip: 'Settings'),
              const SizedBox(width: 8),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInDown(child: _buildIdentity(context)),
                  const SizedBox(height: 24),
                  FadeInUp(child: _buildStats()),
                  const SizedBox(height: 32),
                  const _GroupLabel('CREATOR'),
                  const SizedBox(height: 12),
                  _tile(context, LucideIcons.radio, 'Creator Studio',
                      'Go live, upload and manage your stage', AppColors.primary,
                      () => _push(context, const CreatorStudioScreen())),
                  const SizedBox(height: 12),
                  _tile(context, LucideIcons.dollarSign, 'Earnings',
                      'Revenue and order history', Colors.greenAccent,
                      () => _push(context, const EarningDashboardScreen())),
                  const SizedBox(height: 12),
                  _tile(context, LucideIcons.barChart3, 'Analytics',
                      'Retention and sentiment insights', Colors.orangeAccent,
                      () => _push(context, const EngagementAnalyticsScreen())),
                  const SizedBox(height: 32),
                  const _GroupLabel('ACCOUNT'),
                  const SizedBox(height: 12),
                  _tile(context, LucideIcons.creditCard, 'Payment Methods',
                      'Manage cards and payouts', AppColors.accent, () {}),
                  const SizedBox(height: 12),
                  _tile(context, LucideIcons.bell, 'Notifications',
                      'Alerts and live drops', Colors.pinkAccent, () {}),
                  const SizedBox(height: 12),
                  _tile(context, LucideIcons.shieldCheck, 'Privacy & Security',
                      'Control your data', Colors.blueAccent, () {}),
                  const SizedBox(height: 12),
                  _tile(context, LucideIcons.helpCircle, 'Help & Support',
                      'FAQs and contact', AppColors.textSecondary, () {}),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _buildIdentity(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.premiumGradient),
          child: const CircleAvatar(
            radius: 36,
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=poddium_me'),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Jordan Sterling',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text('@jordan • US-EAST',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('PEDESTAL MEMBER',
                    style: TextStyle(color: AppColors.secondary, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStats() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stat('Following', Formatters.compactCount(312)),
          _divider(),
          _stat('Sessions', Formatters.compactCount(48)),
          _divider(),
          _stat('Hours', Formatters.compactCount(126)),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 32, color: AppColors.border);

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _tile(BuildContext context, IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  final String text;
  const _GroupLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary),
    );
  }
}
