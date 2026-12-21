import 'package:flutter/material.dart';

class YallaThemeData {
  final String id;
  final String name;
  final String description;
  final int price;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color accent;
  final Color accent2;
  final Color text;
  final Color muted;
  final Color gold;
  final Color emerald;
  final Color danger;

  const YallaThemeData({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.accent,
    required this.accent2,
    required this.text,
    required this.muted,
    this.gold = const Color(0xFFFFCF4A),
    this.emerald = const Color(0xFF22E58B),
    this.danger = const Color(0xFFFF4D6D),
  });

  Color get border => accent.withOpacity(0.28);
  Color get accentSoft => accent.withOpacity(0.16);
  Color get glow => accent.withOpacity(0.45);

  ThemeData toFlutterTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      primaryColor: accent,
      colorScheme: ColorScheme.dark(
        primary: accent,
        secondary: accent2,
        surface: surface,
        error: danger,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: text,
        elevation: 0,
        centerTitle: false,
      ),
      cardColor: surface,
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: text),
        bodyMedium: TextStyle(color: text),
        bodySmall: TextStyle(color: muted),
        titleLarge: TextStyle(color: text, fontWeight: FontWeight.w800),
      ),
      useMaterial3: true,
    );
  }
}

class AppThemes {
  static const pink = YallaThemeData(
    id: 'pink',
    name: 'Pink Neon',
    description: 'أسود مع وردي Neon وإضاءات جريئة (مجاني)',
    price: 0,
    bg: Color(0xFF07050A),
    surface: Color(0xFF120D1A),
    surface2: Color(0xFF1C1328),
    accent: Color(0xFFFF2E93),
    accent2: Color(0xFFB92BFF),
    text: Color(0xFFFFF5FA),
    muted: Color(0xFFB89EB5),
  );

  static const black = YallaThemeData(
    id: 'black',
    name: 'Black Neon',
    description: 'أسود داكن رايق بإضاءات سماوية (مجاني)',
    price: 0,
    bg: Color(0xFF05070B),
    surface: Color(0xFF0C1118),
    surface2: Color(0xFF141C26),
    accent: Color(0xFF38BDF8),
    accent2: Color(0xFF6366F1),
    text: Color(0xFFF3F7FF),
    muted: Color(0xFF93A4BC),
  );

  static const emerald = YallaThemeData(
    id: 'emerald',
    name: 'Emerald Focus',
    description: 'أخضر نيون للتركيز العالي والهدوء',
    price: 220,
    bg: Color(0xFF040A08),
    surface: Color(0xFF0B1813),
    surface2: Color(0xFF12261E),
    accent: Color(0xFF10B981),
    accent2: Color(0xFF06B6D4),
    text: Color(0xFFECFDF5),
    muted: Color(0xFF8AB8A8),
  );

  static const royalGold = YallaThemeData(
    id: 'royal_gold',
    name: 'Royal Gold',
    description: 'أسود ملكي مع ذهبي الأساطير',
    price: 350,
    bg: Color(0xFF090704),
    surface: Color(0xFF16110A),
    surface2: Color(0xFF221A0E),
    accent: Color(0xFFFFCF4A),
    accent2: Color(0xFFF97316),
    text: Color(0xFFFFFBEF),
    muted: Color(0xFFC4B08A),
  );

  static const galaxy = YallaThemeData(
    id: 'galaxy',
    name: 'Galaxy Purple',
    description: 'بنفسجي فضائي مع إضاءات سايبر',
    price: 300,
    bg: Color(0xFF07050F),
    surface: Color(0xFF120C24),
    surface2: Color(0xFF1B1236),
    accent: Color(0xFFA855F7),
    accent2: Color(0xFFEC4899),
    text: Color(0xFFFAF5FF),
    muted: Color(0xFFB39DD1),
  );

  static const List<YallaThemeData> all = [pink, black, emerald, royalGold, galaxy];

  static YallaThemeData byId(String id) {
    return all.firstWhere((t) => t.id == id, orElse: () => pink);
  }
}
