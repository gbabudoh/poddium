/// Small presentation helpers shared across screens.
class Formatters {
  Formatters._();

  /// Formats a raw count into a compact, human-friendly string.
  /// e.g. 1248 -> "1.2k", 2_400_000 -> "2.4M".
  static String compactCount(int value) {
    if (value < 1000) return value.toString();
    if (value < 1000000) {
      final k = value / 1000;
      return '${_trim(k)}k';
    }
    final m = value / 1000000;
    return '${_trim(m)}M';
  }

  static String _trim(double v) {
    final s = v.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }

  /// Formats a price for display. Free sessions return "FREE".
  static String price(double value) {
    if (value <= 0) return 'FREE';
    return '\$${value.toStringAsFixed(2)}';
  }
}
