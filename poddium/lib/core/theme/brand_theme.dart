import 'package:flutter/material.dart';

class BrandTheme {
  final String creatorId;
  final Color primaryColor;
  final Color secondaryColor;
  final List<Color> gradientColors;
  final String fontFamily;
  final double glassOpacity;

  BrandTheme({
    required this.creatorId,
    this.primaryColor = const Color(0xFF8B5CF6), // Default Electric Violet
    this.secondaryColor = const Color(0xFFFDE047), // Default Soft Gold
    this.gradientColors = const [Color(0xFF8B5CF6), Color(0xFFD946EF)],
    this.fontFamily = 'Montserrat',
    this.glassOpacity = 0.1,
  });

  Map<String, dynamic> toJson() => {
    'creator_id': creatorId,
    'primary_color': primaryColor.toARGB32(),
    'secondary_color': secondaryColor.toARGB32(),
    'gradient_colors': gradientColors.map((c) => c.toARGB32()).toList(),
    'font_family': fontFamily,
    'glass_opacity': glassOpacity,
  };

  factory BrandTheme.fromJson(Map<String, dynamic> json) {
    return BrandTheme(
      creatorId: json['creator_id'],
      primaryColor: Color(json['primary_color']),
      secondaryColor: Color(json['secondary_color']),
      gradientColors: (json['gradient_colors'] as List).map((c) => Color(c)).toList(),
      fontFamily: json['font_family'],
      glassOpacity: json['glass_opacity'].toDouble(),
    );
  }

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: gradientColors,
  );
}
