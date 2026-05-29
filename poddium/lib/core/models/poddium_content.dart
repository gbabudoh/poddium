import 'package:flutter/foundation.dart';

/// The format a PODDIUM session is delivered in.
enum PoddiumFormat { audio, video }

/// How a session is accessed by listeners.
enum AccessType { free, paid }

/// A single piece of PODDIUM content (live session or pre-recorded).
///
/// This model is the single source of truth that flows from any discovery
/// surface (Home, Live, Library) through the detail screen and into playback,
/// so that format, pricing and access type stay consistent across the journey.
@immutable
class PoddiumContent {
  final String id;
  final String title;
  final String creator;
  final String imageUrl;

  /// Price in USD. `0` means the session is free.
  final double price;
  final PoddiumFormat format;
  final bool isLive;

  /// Approximate active listeners / viewers.
  final int audienceCount;

  /// Optional short duration label (e.g. "45 min", "12:45").
  final String? durationLabel;

  const PoddiumContent({
    required this.id,
    required this.title,
    required this.creator,
    required this.imageUrl,
    this.price = 0,
    this.format = PoddiumFormat.audio,
    this.isLive = false,
    this.audienceCount = 0,
    this.durationLabel,
  });

  bool get isFree => price <= 0;
  AccessType get accessType => isFree ? AccessType.free : AccessType.paid;
  bool get isAudio => format == PoddiumFormat.audio;
  bool get isVideo => format == PoddiumFormat.video;

  /// Discounted preorder price for paid sessions.
  double get preorderPrice => isFree ? 0 : (price / 2).clamp(0.99, price);

  /// Builds a content model from the backend regional-feed payload, which is
  /// loosely typed JSON. Missing fields fall back to safe defaults.
  factory PoddiumContent.fromFeedJson(Map<String, dynamic> json, {int index = 0}) {
    final listeners = _asInt(json['listeners']);
    final typeStr = (json['type'] ?? '').toString().toLowerCase();
    final isVideo = typeStr.contains('video');
    // Keep a deterministic free/paid split for the demo feed.
    final isFree = listeners.isEven;

    return PoddiumContent(
      id: (json['id'] ?? 'feed_$index').toString(),
      title: (json['title'] ?? 'Live Discovery Session').toString(),
      creator: (json['name'] ?? 'Unknown Creator').toString(),
      imageUrl: (json['image'] ?? '').toString(),
      price: isFree ? 0 : 19.99,
      format: isVideo ? PoddiumFormat.video : PoddiumFormat.audio,
      isLive: true,
      audienceCount: listeners,
    );
  }

  static int _asInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    final digits = value.toString().replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }
}
