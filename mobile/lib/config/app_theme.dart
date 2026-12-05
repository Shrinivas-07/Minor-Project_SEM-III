import 'package:flutter/material.dart';

/// Sector presentation metadata matching the ClearPath web taxonomy.
class SectorMeta {
  const SectorMeta({
    required this.key,
    required this.shortLabel,
    required this.icon,
    required this.accentColor,
    required this.tintColor,
  });

  final String key;
  final String shortLabel;
  final IconData icon;
  final Color accentColor;
  final Color tintColor;
}

/// ClearPath editorial design system: architectural stone surfaces,
/// high-contrast slate ink, vivid cobalt accents, and soft chromatic borders.
class AppTheme {
  AppTheme._();

  static const Color bgCanvas = Color(0xFFFAFAF9);
  static const Color bgSurface = Color(0xFFFFFFFF);
  static const Color bgMuted = Color(0xFFF5F5F4);
  static const Color inkPrimary = Color(0xFF0F172A);
  static const Color inkSecondary = Color(0xFF475569);
  static const Color inkMuted = Color(0xFF64748B);
  static const Color borderSubtle = Color(0xFFE7E5E4);
  static const Color brandBlue = Color(0xFF2563EB);
  static const Color brandBlueSoft = Color(0xFFEFF6FF);
  static const Color emerald = Color(0xFF059669);
  static const Color emeraldSoft = Color(0xFFECFDF5);
  static const Color rose = Color(0xFFE11D48);
  static const Color roseSoft = Color(0xFFFFF1F2);
  static const Color amber = Color(0xFFD97706);
  static const Color amberSoft = Color(0xFFFFFBEB);
  static const Color violet = Color(0xFF7C3AED);
  static const Color violetSoft = Color(0xFFF5F3FF);

  /// Light pastel rainbow border gradient for active sector/filter pills.
  static const List<Color> chromaGradient = [
    Color(0xFFA7F3D0), // Mint
    Color(0xFFBAE6FD), // Sky
    Color(0xFFE9D5FF), // Lavender
    Color(0xFFFDE68A), // Butter
    Color(0xFFFECDD3), // Blossom
    Color(0xFFA7F3D0),
  ];

  static const Map<String, SectorMeta> sectorRegistry = {
    'All': SectorMeta(
      key: 'All',
      shortLabel: 'All Industries',
      icon: Icons.auto_awesome_rounded,
      accentColor: brandBlue,
      tintColor: brandBlueSoft,
    ),
    'Technology & AI': SectorMeta(
      key: 'Technology & AI',
      shortLabel: 'Software & AI',
      icon: Icons.memory_rounded,
      accentColor: Color(0xFF2563EB),
      tintColor: Color(0xFFEFF6FF),
    ),
    'Engineering & Manufacturing': SectorMeta(
      key: 'Engineering & Manufacturing',
      shortLabel: 'Core Engineering',
      icon: Icons.precision_manufacturing_rounded,
      accentColor: Color(0xFFD97706),
      tintColor: Color(0xFFFFFBEB),
    ),
    'Engineering & Green Tech': SectorMeta(
      key: 'Engineering & Green Tech',
      shortLabel: 'Green Tech & Agri',
      icon: Icons.eco_rounded,
      accentColor: Color(0xFF059669),
      tintColor: Color(0xFFECFDF5),
    ),
    'Government & Public Policy': SectorMeta(
      key: 'Government & Public Policy',
      shortLabel: 'Govt & Defence',
      icon: Icons.shield_rounded,
      accentColor: Color(0xFF4F46E5),
      tintColor: Color(0xFFEEF2FF),
    ),
    'Civil Services & Law': SectorMeta(
      key: 'Civil Services & Law',
      shortLabel: 'Law & Judiciary',
      icon: Icons.balance_rounded,
      accentColor: Color(0xFF7C3AED),
      tintColor: Color(0xFFF5F3FF),
    ),
    'Finance & Business': SectorMeta(
      key: 'Finance & Business',
      shortLabel: 'Finance & Corp',
      icon: Icons.trending_up_rounded,
      accentColor: Color(0xFF0284C7),
      tintColor: Color(0xFFF0F9FF),
    ),
    'Healthcare & Life Sciences': SectorMeta(
      key: 'Healthcare & Life Sciences',
      shortLabel: 'Medical & Bio',
      icon: Icons.favorite_rounded,
      accentColor: Color(0xFFE11D48),
      tintColor: Color(0xFFFFF1F2),
    ),
    'Aviation & Aerospace': SectorMeta(
      key: 'Aviation & Aerospace',
      shortLabel: 'Aviation & Space',
      icon: Icons.rocket_launch_rounded,
      accentColor: Color(0xFF0891B2),
      tintColor: Color(0xFFECFEFF),
    ),
    'Design & Creative': SectorMeta(
      key: 'Design & Creative',
      shortLabel: 'Design & Media',
      icon: Icons.palette_rounded,
      accentColor: Color(0xFFDB2777),
      tintColor: Color(0xFFFDF2F8),
    ),
    'Education & Research': SectorMeta(
      key: 'Education & Research',
      shortLabel: 'Academic & R&D',
      icon: Icons.school_rounded,
      accentColor: Color(0xFF0D9488),
      tintColor: Color(0xFFF0FDFA),
    ),
  };

  static SectorMeta metaFor(String category) {
    return sectorRegistry[category] ??
        SectorMeta(
          key: category,
          shortLabel: category,
          icon: Icons.work_outline_rounded,
          accentColor: brandBlue,
          tintColor: brandBlueSoft,
        );
  }

  static ThemeData buildTheme() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: brandBlue,
        surface: bgSurface,
        primary: brandBlue,
        onPrimary: Colors.white,
        secondary: inkPrimary,
        onSecondary: Colors.white,
      ),
      scaffoldBackgroundColor: bgCanvas,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: bgSurface,
        foregroundColor: inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: inkPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: bgSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderSubtle),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: brandBlue, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: inkPrimary,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(color: borderSubtle, thickness: 1),
    );
  }
}
