import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ARIZO — Offline Mountain Navigation
///
/// Theme direction: "Dead-of-night cockpit"
/// The aesthetic is borrowed from aviation instrument panels and military
/// GPS units — things built to be readable at 2 AM on a mountain road with
/// zero ambient light. The palette is almost pure black with surgical neon
/// accents. The signature element is the use of a monospaced display face
/// (Share Tech Mono) for all data readouts — coordinates, distances, speeds
/// — giving every number the feel of a live sensor feed rather than a label.
class AppTheme {
  // ── Neon accent palette ───────────────────────────────────────────────
  // One dominant neon per semantic role — never mixed arbitrarily.
  // These are deliberately oversaturated so they glow against near-black.

  /// Primary action / live data — electric teal
  static const Color neonTeal = Color(0xFF00FFD1);

  /// Navigation / location — electric blue (GPS dot, route line)
  static const Color neonBlue = Color(0xFF00B0FF);

  /// Warning / off-route — amber neon (aviation caution colour)
  static const Color neonAmber = Color(0xFFFFB300);

  /// Danger / error — hot red
  static const Color neonRed = Color(0xFFFF1744);

  /// Success / destination reached — acid green
  static const Color neonGreen = Color(0xFF00E676);

  /// Passive data / muted accent — lavender ghost
  static const Color neonPurple = Color(0xFF7C4DFF);

  // ── Near-black surface stack ──────────────────────────────────────────
  // Each step is only ~6 lightness points apart so the hierarchy is felt
  // rather than seen — inspired by AMOLED UI design for outdoor screens.

  /// True black base (scaffold, map underlay)
  static const Color bgVoid = Color(0xFF000000);

  /// Slightly lifted surface — bottom sheets, cards
  static const Color surface1 = Color(0xFF0A0A0F);

  /// Card interior background
  static const Color surface2 = Color(0xFF111118);

  /// Elevated element (input fields, chips)
  static const Color surface3 = Color(0xFF1A1A24);

  /// Subtle divider / border
  static const Color borderSubtle = Color(0xFF1E1E2E);

  /// Active border (focused input, highlighted card)
  static const Color borderActive = Color(0xFF2A2A42);

  // ── Text ─────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFEEEEFF);   // near-white, cool tint
  static const Color textSecondary = Color(0xFF7B7B9D); // muted slate
  static const Color textTertiary = Color(0xFF3E3E5C);  // ghost label

  // ── Typography ────────────────────────────────────────────────────────
  // Display / UI labels:  Space Grotesk  — geometric, technical, confident
  // Data readouts:        Share Tech Mono — monospaced, sensor-feed aesthetic
  //
  // The monospaced face is the signature typographic choice:
  // distance remaining, speed, coordinates all feel like live instrument
  // data rather than static text.

  static TextTheme get _baseTextTheme {
    // Share Tech Mono for displayLarge/displayMedium (the big data numbers)
    // Space Grotesk for everything else
    return TextTheme(
      // ── Data readout sizes (Share Tech Mono) ───────────────────────
      displayLarge: GoogleFonts.shareTechMono(
        fontSize: 48,
        fontWeight: FontWeight.w400,
        color: neonTeal,
        letterSpacing: -1,
        height: 1.0,
      ),
      displayMedium: GoogleFonts.shareTechMono(
        fontSize: 32,
        fontWeight: FontWeight.w400,
        color: neonTeal,
        letterSpacing: 0,
        height: 1.1,
      ),
      displaySmall: GoogleFonts.shareTechMono(
        fontSize: 22,
        fontWeight: FontWeight.w400,
        color: textSecondary,
        letterSpacing: 0.5,
      ),

      // ── Headings (Space Grotesk) ────────────────────────────────────
      headlineLarge: GoogleFonts.spaceGrotesk(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -0.5,
      ),
      headlineMedium: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: -0.3,
      ),
      headlineSmall: GoogleFonts.spaceGrotesk(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),

      // ── Titles ─────────────────────────────────────────────────────
      titleLarge: GoogleFonts.spaceGrotesk(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      titleMedium: GoogleFonts.spaceGrotesk(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: textPrimary,
      ),
      titleSmall: GoogleFonts.spaceGrotesk(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: textSecondary,
        letterSpacing: 1.2, // ALL-CAPS label style
      ),

      // ── Body ───────────────────────────────────────────────────────
      bodyLarge: GoogleFonts.spaceGrotesk(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: textSecondary,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.spaceGrotesk(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: textSecondary,
        height: 1.4,
      ),
      bodySmall: GoogleFonts.spaceGrotesk(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: textTertiary,
        height: 1.4,
      ),

      // ── Labels / chips / buttons ────────────────────────────────────
      labelLarge: GoogleFonts.spaceGrotesk(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: neonTeal,
        letterSpacing: 0.5,
      ),
      labelMedium: GoogleFonts.shareTechMono(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: textSecondary,
        letterSpacing: 1.0,
      ),
      labelSmall: GoogleFonts.shareTechMono(
        fontSize: 9,
        fontWeight: FontWeight.w400,
        color: textTertiary,
        letterSpacing: 1.5,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgVoid,

      colorScheme: const ColorScheme.dark(
        primary: neonTeal,
        secondary: neonBlue,
        tertiary: neonAmber,
        surface: surface1,
        error: neonRed,
        onPrimary: bgVoid,        // text/icons ON a neonTeal button
        onSecondary: bgVoid,
        onTertiary: bgVoid,
        onSurface: textPrimary,
        onError: bgVoid,
        outline: borderSubtle,
        outlineVariant: borderActive,
      ),

      textTheme: _baseTextTheme,
      primaryTextTheme: _baseTextTheme,

      // ── Cards ────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: surface2,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderSubtle, width: 1),
        ),
      ),

      // ── AppBar ───────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: bgVoid,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: textPrimary, size: 22),
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),

      // ── Bottom navigation bar ─────────────────────────────────────────
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface1,
        selectedItemColor: neonTeal,
        unselectedItemColor: textTertiary,
        showSelectedLabels: true,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),

      // ── Navigation bar (Material 3 style) ─────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface1,
        indicatorColor: neonTeal.withOpacity(0.15),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: neonTeal, size: 22);
          }
          return const IconThemeData(color: textTertiary, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.spaceGrotesk(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: neonTeal,
            );
          }
          return GoogleFonts.spaceGrotesk(
            fontSize: 11,
            color: textTertiary,
          );
        }),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),

      // ── Elevated buttons ──────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: neonTeal,
          foregroundColor: bgVoid,
          disabledBackgroundColor: borderActive,
          disabledForegroundColor: textTertiary,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ),

      // ── Outlined buttons ──────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: neonTeal,
          side: const BorderSide(color: neonTeal, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ── Text buttons ──────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: neonTeal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ── Input fields ──────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface3,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderSubtle, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderSubtle, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: neonTeal, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: neonRed, width: 1.5),
        ),
        hintStyle: GoogleFonts.spaceGrotesk(
          color: textTertiary,
          fontSize: 14,
        ),
        labelStyle: GoogleFonts.spaceGrotesk(
          color: textSecondary,
          fontSize: 13,
        ),
        floatingLabelStyle: GoogleFonts.spaceGrotesk(
          color: neonTeal,
          fontSize: 12,
        ),
        prefixIconColor: textTertiary,
        suffixIconColor: textTertiary,
      ),

      // ── Dropdown ──────────────────────────────────────────────────────
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(surface2),
          elevation: const WidgetStatePropertyAll(0),
          side: const WidgetStatePropertyAll(
            BorderSide(color: borderActive, width: 1),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),

      // ── Progress indicators ───────────────────────────────────────────
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: neonTeal,
        linearTrackColor: borderSubtle,
        circularTrackColor: borderSubtle,
      ),

      // ── Divider ───────────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: borderSubtle,
        thickness: 1,
        space: 1,
      ),

      // ── Icon ─────────────────────────────────────────────────────────
      iconTheme: const IconThemeData(
        color: textSecondary,
        size: 20,
      ),

      // ── Snack bar ─────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface3,
        contentTextStyle: GoogleFonts.spaceGrotesk(
          color: textPrimary,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: borderActive),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),

      // ── Chip ─────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: surface3,
        selectedColor: neonTeal.withOpacity(0.15),
        disabledColor: surface2,
        labelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 12,
          color: textSecondary,
        ),
        secondaryLabelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 12,
          color: neonTeal,
        ),
        side: const BorderSide(color: borderSubtle),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        elevation: 0,
      ),

      // ── List tile ─────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        iconColor: textSecondary,
        textColor: textPrimary,
      ),

      // ── Bottom sheet ──────────────────────────────────────────────────
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface1,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        elevation: 0,
      ),

      // ── Dialog ────────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: surface2,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderActive),
        ),
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        contentTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 14,
          color: textSecondary,
          height: 1.5,
        ),
      ),

      // ── Switch ────────────────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return bgVoid;
          return textTertiary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return neonTeal;
          return borderActive;
        }),
        trackOutlineColor:
        const WidgetStatePropertyAll(Colors.transparent),
      ),

      // ── Slider ────────────────────────────────────────────────────────
      sliderTheme: SliderThemeData(
        activeTrackColor: neonTeal,
        inactiveTrackColor: borderActive,
        thumbColor: neonTeal,
        overlayColor: neonTeal.withOpacity(0.12),
        valueIndicatorColor: neonTeal,
        valueIndicatorTextStyle: GoogleFonts.shareTechMono(
          color: bgVoid,
          fontSize: 12,
        ),
        trackHeight: 3,
      ),

      // ── Tooltip ───────────────────────────────────────────────────────
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: surface3,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderActive),
        ),
        textStyle: GoogleFonts.spaceGrotesk(
          color: textPrimary,
          fontSize: 12,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
    );
  }

  // ── Semantic colour helpers ───────────────────────────────────────────
  // Call these instead of hardcoding hex values in widgets.

  /// Neon glow box-shadow for a highlighted card or active element.
  static List<BoxShadow> glowShadow(Color neonColor, {double intensity = 0.3}) {
    return [
      BoxShadow(
        color: neonColor.withOpacity(intensity),
        blurRadius: 18,
        spreadRadius: 0,
      ),
      BoxShadow(
        color: neonColor.withOpacity(intensity * 0.4),
        blurRadius: 40,
        spreadRadius: 4,
      ),
    ];
  }

  /// Thin neon border for an active / selected card.
  static Border activeBorder(Color neonColor) =>
      Border.all(color: neonColor, width: 1.5);

  /// Standard inactive card border.
  static Border get subtleBorder =>
      Border.all(color: borderSubtle, width: 1);

  /// Pill-style status badge background + foreground.
  static ({Color bg, Color fg}) statusColors(String stage) {
    return switch (stage) {
      'complete'          => (bg: neonGreen.withOpacity(0.12),  fg: neonGreen),
      'error'             => (bg: neonRed.withOpacity(0.12),    fg: neonRed),
      'downloading_tiles' => (bg: neonBlue.withOpacity(0.12),   fg: neonBlue),
      'fetching_route'    => (bg: neonAmber.withOpacity(0.12),  fg: neonAmber),
      _                   => (bg: borderActive,                  fg: textSecondary),
    };
  }
}