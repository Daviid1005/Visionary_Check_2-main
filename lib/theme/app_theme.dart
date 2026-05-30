import 'package:flutter/material.dart';

/// Tema moderno oscuro con acentos neón — Visionary Cash Check 2.0
class AppTheme {
  // ── Paleta principal ─────────────────────────────────────────────
  static const Color primary      = Color(0xFF00E5C3); // Verde-teal neón
  static const Color primaryDark  = Color(0xFF00B89A); // Neón oscuro
  static const Color primaryLight = Color(0xFF33EED0); // Neón claro
  static const Color accent       = Color(0xFF7C3AED); // Violeta profundo
  static const Color accentLight  = Color(0xFF9D5CF6); // Violeta claro
  static const Color gold         = Color(0xFFFFBB00); // Dorado billetes

  // ── Fondos ───────────────────────────────────────────────────────
  static const Color background   = Color(0xFF0A0E1A); // Azul-negro profundo
  static const Color surface      = Color(0xFF111827); // Tarjetas oscuras
  static const Color surfaceAlt   = Color(0xFF1A2235); // Superficie alt
  static const Color surfaceCard  = Color(0xFF1E2A3A); // Cards elevadas
  static const Color glass        = Color(0x1AFFFFFF); // Glassmorphism

  // ── Textos ───────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFF0F4FF); // Blanco azulado
  static const Color textSecondary = Color(0xFF8B9DC0); // Gris azulado
  static const Color textMuted     = Color(0xFF4A5568); // Gris oscuro
  static const Color textOnPrimary = Color(0xFF0A0E1A); // Oscuro sobre neón

  // ── Estados ──────────────────────────────────────────────────────
  static const Color success      = Color(0xFF00E5A0); // Verde neón éxito
  static const Color successDark  = Color(0xFF00B87A);
  static const Color successLight = Color(0x2600E5A0); // Verde neón suave (15% opacidad)
  static const Color error        = Color(0xFFFF4D6A); // Rosa-rojo error
  static const Color errorDark    = Color(0xFFCC2244);
  static const Color errorLight   = Color(0x26FF4D6A); // Rosa-rojo suave (15% opacidad)
  static const Color warning      = Color(0xFFFFBB00); // Ámbar
  static const Color divider      = Color(0xFF1E2A3A); // Divisor sutil

  // ── Gradientes ───────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00E5C3), Color(0xFF00B89A)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C3AED), Color(0xFF9D5CF6)],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A0E1A), Color(0xFF0D1525)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00B87A), Color(0xFF00E5A0)],
  );

  static const LinearGradient errorGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFCC2244), Color(0xFFFF4D6A)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFBB00), Color(0xFFFF8C00)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D1525), Color(0xFF1A2235), Color(0xFF0A1628)],
  );

  // ── Sombras neón ─────────────────────────────────────────────────
  static List<BoxShadow> neonShadow(Color color, {double intensity = 1.0}) => [
    BoxShadow(
      color: color.withOpacity(0.4 * intensity),
      blurRadius: 20,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: color.withOpacity(0.15 * intensity),
      blurRadius: 40,
      spreadRadius: 4,
    ),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.4),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  // ── ThemeData ─────────────────────────────────────────────────────
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary:      primary,
      secondary:    accent,
      surface:      surface,
      error:        error,
      onPrimary:    textOnPrimary,
      onSecondary:  textPrimary,
      onSurface:    textPrimary,
      onError:      textPrimary,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.3,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: textOnPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    dividerTheme: const DividerThemeData(color: divider, thickness: 1),
    fontFamily: 'SF Pro Display',
  );
}