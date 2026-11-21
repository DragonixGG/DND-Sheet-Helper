import 'package:flutter/material.dart';

/// Paleta del modo claro: color principal y fondo.
class Palette {
  const Palette(this.id, this.seed, this.surface);
  final String id;
  final Color seed;

  /// Fondo de las pantallas (null = el que calcula Material a partir del color principal).
  final Color? surface;
}

/// Paletas que se eligen en Ajustes. La primera es la de siempre.
const palettes = [
  Palette('classic', Color(0xFF8B1E1E), null),
  Palette('parchment', Color(0xFF8B5A2B), Color(0xFFF8EEDB)),
  Palette('forest', Color(0xFF2E6B3A), Color(0xFFEEF3EA)),
  Palette('sea', Color(0xFF1F5FA8), Color(0xFFEAF1F8)),
  Palette('arcane', Color(0xFF6A3FA0), Color(0xFFF2EDF8)),
  Palette('ash', Color(0xFF455A64), Color(0xFFF0F2F3)),
];

Palette paletteOf(String id) => palettes.firstWhere((p) => p.id == id, orElse: () => palettes.first);

/// Tema del modo claro con la paleta elegida.
ThemeData lightTheme(String id) {
  final p = paletteOf(id);
  var scheme = ColorScheme.fromSeed(seedColor: p.seed);
  if (p.surface != null) scheme = scheme.copyWith(surface: p.surface);
  return ThemeData(colorScheme: scheme, useMaterial3: true);
}

/// Tema del modo oscuro (sin cambios: siempre el color clásico).
ThemeData darkTheme() => ThemeData(
      colorSchemeSeed: palettes.first.seed,
      brightness: Brightness.dark,
      useMaterial3: true,
    );
