import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../social/interactive_board.dart';
import '../../core/services/backend_service.dart';
import '../../core/theme/brand_theme.dart';
import '../../shared/widgets/boost_animation.dart';

class BroadcastingScreen extends StatefulWidget {
  final String title;
  final bool isVideo;

  const BroadcastingScreen({super.key, required this.title, this.isVideo = false});

  @override
  State<BroadcastingScreen> createState() => _BroadcastingScreenState();
}

class _BroadcastingScreenState extends State<BroadcastingScreen> {
  BrandTheme? _theme;
  bool _isLoading = true;
  String? _activeBoost;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    // Notify room on entry
    BackendService().sendNotification('PODDIUM LIVE: ${widget.title} is now on the pedestal!');
    
    final theme = await BackendService().getBrandTheme('creator_123'); // Demo ID
    setState(() {
      _theme = theme ?? BrandTheme(creatorId: 'creator_123');
      _isLoading = false;
    });

    // Simulate receiving a boost for demo purposes
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() => _activeBoost = 'Rocket');
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) setState(() => _activeBoost = null);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final theme = _theme!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Content Placeholder (Live Camera or Audio Waveform)
          if (widget.isVideo)
            Positioned.fill(
              child: Opacity(
                opacity: 0.6,
                child: Image.network(
                  'https://images.unsplash.com/photo-1598488035139-bdbb2231ce04?auto=format&fit=crop&q=80&w=800',
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Positioned.fill(
              child: Opacity(
                opacity: 0.4,
                child: Image.network(
                  'https://images.unsplash.com/photo-1589903308904-1010c2294adc?auto=format&fit=crop&q=80&w=800',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          
          if (!widget.isVideo)
            Center(child: _AudioWaveformAnimation(theme: theme)),

          // Overlay information
          Positioned(
            top: MediaQuery.of(context).padding.top + 20,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLiveBadge(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(LucideIcons.x, color: Colors.white),
                  style: IconButton.styleFrom(backgroundColor: Colors.black38),
                ),
              ],
            ),
          ),

          // Stream Info Bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.6,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black, Colors.transparent],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FadeInLeft(
                          child: Text(
                            widget.title,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: theme.fontFamily,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Row(
                          children: [
                            Icon(LucideIcons.users, size: 14, color: Colors.white70),
                            SizedBox(width: 8),
                            Text('1,248 viewing', style: TextStyle(color: Colors.white70)),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                  // Draggable Interactive Board (Concept)
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.45,
                    child: const InteractiveBoard(isLive: true),
                  ),
                ],
              ),
            ),
          ),

          // Boost Animation Overlay
          if (_activeBoost != null)
            BoostAnimationOverlay(boostType: _activeBoost!),

          // Floating Controls for Creator
          Positioned(
            right: 20,
            top: 200,
            child: Column(
              children: [
                _controlBtn(LucideIcons.mic, true, theme),
                const SizedBox(height: 16),
                _controlBtn(LucideIcons.video, widget.isVideo, theme),
                const SizedBox(height: 16),
                _controlBtn(LucideIcons.sparkles, true, theme),
                const SizedBox(height: 16),
                _controlBtn(LucideIcons.monitorUp, true, theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveBadge() {
    return Pulse(
      infinite: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)),
        child: const Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
      ),
    );
  }

  Widget _controlBtn(IconData icon, bool active, BrandTheme theme) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: active ? theme.primaryColor : Colors.black45,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}

class _AudioWaveformAnimation extends StatelessWidget {
  final BrandTheme theme;
  const _AudioWaveformAnimation({required this.theme});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(15, (index) {
        return FadeInUp(
          delay: Duration(milliseconds: index * 100),
          from: index.isEven ? 20 : 40,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 8,
            height: (index % 5 + 2) * 20.0,
            decoration: BoxDecoration(
              gradient: theme.gradient,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }
}

// No extension needed
