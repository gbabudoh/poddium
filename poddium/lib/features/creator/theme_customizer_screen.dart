import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/brand_theme.dart';
import '../../core/services/backend_service.dart';

class ThemeCustomizerScreen extends StatefulWidget {
  const ThemeCustomizerScreen({super.key});

  @override
  State<ThemeCustomizerScreen> createState() => _ThemeCustomizerScreenState();
}

class _ThemeCustomizerScreenState extends State<ThemeCustomizerScreen> {
  late BrandTheme _currentTheme;
  bool _isLoading = true;

  final List<Color> _presetColors = [
    const Color(0xFF8B5CF6), // Violet
    const Color(0xFF3B82F6), // Blue
    const Color(0xFF10B981), // Green
    const Color(0xFFF59E0B), // Amber
    const Color(0xFFEF4444), // Red
    const Color(0xFFEC4899), // Pink
  ];

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final theme = await BackendService().getBrandTheme('creator_123'); // Demo ID
    setState(() {
      _currentTheme = theme ?? BrandTheme(creatorId: 'creator_123');
      _isLoading = false;
    });
  }

  Future<void> _saveTheme() async {
    final success = await BackendService().updateBrandTheme(_currentTheme);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.green, content: Text('Brand Theme Saved!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('BRAND CUSTOMIZER', style: TextStyle(letterSpacing: 2, fontSize: 14, fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: _saveTheme,
            child: const Text('SAVE', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Live Preview Area
          Expanded(
            flex: 2,
            child: Container(
              margin: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: _currentTheme.gradient,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(color: _currentTheme.primaryColor.withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 1),
                ],
              ),
              child: Center(
                child: GlassContainer(
                  opacity: _currentTheme.glassOpacity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'LIVE PREVIEW',
                        style: TextStyle(
                          fontFamily: _currentTheme.fontFamily,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This is how your pedestal looks.',
                        style: TextStyle(
                          fontFamily: _currentTheme.fontFamily,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Controls Area
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader('PRIMARY COLOR'),
                    const SizedBox(height: 16),
                    _colorPicker(),
                    const SizedBox(height: 32),
                    _sectionHeader('GLASS OPACITY'),
                    Slider(
                      value: _currentTheme.glassOpacity,
                      min: 0.05,
                      max: 0.4,
                      activeColor: _currentTheme.primaryColor,
                      onChanged: (val) => setState(() => _currentTheme = BrandTheme(
                        creatorId: _currentTheme.creatorId,
                        primaryColor: _currentTheme.primaryColor,
                        secondaryColor: _currentTheme.secondaryColor,
                        gradientColors: _currentTheme.gradientColors,
                        fontFamily: _currentTheme.fontFamily,
                        glassOpacity: val,
                      )),
                    ),
                    const SizedBox(height: 32),
                    _sectionHeader('TYPOGRAPHY'),
                    const SizedBox(height: 16),
                    _fontPicker(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(title, style: const TextStyle(letterSpacing: 1.5, fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary));
  }

  Widget _colorPicker() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: _presetColors.map((color) {
        final isSelected = _currentTheme.primaryColor == color;
        return GestureDetector(
          onTap: () => setState(() => _currentTheme = BrandTheme(
            creatorId: _currentTheme.creatorId,
            primaryColor: color,
            secondaryColor: _currentTheme.secondaryColor,
            gradientColors: [color, color.withBlue(200)],
            fontFamily: _currentTheme.fontFamily,
            glassOpacity: _currentTheme.glassOpacity,
          )),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _fontPicker() {
    final fonts = ['Montserrat', 'Readex Pro', 'Outfit', 'Inter'];
    return Wrap(
      spacing: 8,
      children: fonts.map((font) {
        final isSelected = _currentTheme.fontFamily == font;
        return ChoiceChip(
          label: Text(font, style: TextStyle(fontFamily: font)),
          selected: isSelected,
          onSelected: (val) => setState(() => _currentTheme = BrandTheme(
            creatorId: _currentTheme.creatorId,
            primaryColor: _currentTheme.primaryColor,
            secondaryColor: _currentTheme.secondaryColor,
            gradientColors: _currentTheme.gradientColors,
            fontFamily: font,
            glassOpacity: _currentTheme.glassOpacity,
          )),
          selectedColor: _currentTheme.primaryColor.withValues(alpha: 0.2),
          labelStyle: TextStyle(color: isSelected ? _currentTheme.primaryColor : Colors.white),
        );
      }).toList(),
    );
  }
}

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double opacity;
  const GlassContainer({super.key, required this.child, this.opacity = 0.1});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: child,
    );
  }
}
