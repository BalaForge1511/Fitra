import 'package:flutter/material.dart';

class Palette {
  const Palette(this.name, this.brightness, this.background, this.card,
      this.primary, this.onPrimary, this.income, this.expense);
  final String name;
  final Brightness brightness;
  final Color background, card, primary, onPrimary, income, expense;
}

const _green = Color(0xFF22C55E), _red = Color(0xFFF87171), _white = Color(0xFFFFFFFF);

const palettes = [
  Palette('Midnight Purple', Brightness.dark, Color(0xFF0B1020), Color(0xFF18223A),
      Color(0xFF7C3AED), _white, _green, _red),
  Palette('Royal Navy', Brightness.dark, Color(0xFF0B1220), Color(0xFF1E2D46),
      Color(0xFF2563EB), _white, _green, _red),
  Palette('Emerald Finance', Brightness.dark, Color(0xFF071C1B), Color(0xFF173B37),
      Color(0xFF10B981), Color(0xFF071C1B), _green, _red),
  Palette('Clean Light', Brightness.light, Color(0xFFF8FAFC), _white,
      Color(0xFF7C3AED), _white, Color(0xFF15803D), Color(0xFFDC2626)),
  Palette('Minimal Graphite', Brightness.dark, Color(0xFF111827), Color(0xFF273449),
      Color(0xFFD1D5DB), Color(0xFF111827), _green, _red),
];

ThemeData themeFor(Palette p) => ThemeData(
      brightness: p.brightness,
      scaffoldBackgroundColor: p.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.primary,
        brightness: p.brightness,
      ).copyWith(
        primary: p.primary,
        onPrimary: p.onPrimary,
        surface: p.background,
        surfaceContainerLow: p.card,
      ),
      inputDecorationTheme:
          const InputDecorationTheme(border: OutlineInputBorder()),
    );
