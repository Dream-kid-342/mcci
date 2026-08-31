import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central theme for MCCI Connect.
///
/// Both [lightTheme] and [darkTheme] are fully specified (colour scheme,
/// typography, component themes) so the app renders correctly in either mode.
/// Reading/body text uses `onSurface` (full contrast) — never the muted
/// secondary colour — so text a user types is always clearly legible.
class AppTheme {
  AppTheme._();

  // ---- Brand palette -------------------------------------------------------
  static const Color primaryLight = Color(0xFF3B5BDB); // deep royal blue
  static const Color primaryDark = Color(0xFF91A7FF);
  static const Color accent = Color(0xFFF4B400); // gold

  static const Color _bgLight = Color(0xFFF7F8FA);
  static const Color _surfaceLight = Color(0xFFFFFFFF);
  static const Color _surfaceAltLight = Color(0xFFEEF1F6);
  static const Color _textLight = Color(0xFF16202C);
  static const Color _mutedLight = Color(0xFF5B6672);
  static const Color _borderLight = Color(0xFFDFE3EB);

  static const Color _bgDark = Color(0xFF0E1420);
  static const Color _surfaceDark = Color(0xFF1A2130);
  static const Color _surfaceAltDark = Color(0xFF232C3D);
  static const Color _textDark = Color(0xFFF1F4F9);
  static const Color _mutedDark = Color(0xFF9AA6B6);
  static const Color _borderDark = Color(0xFF33404F);

  static const Color error = Color(0xFFDC2626);
  static const Color success = Color(0xFF10B981);
  static const Color live = Color(0xFFEF4444);

  // ---- Public helpers ----------------------------------------------------
  /// Muted caption colour for the current context (safe in both themes).
  static Color muted(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? _mutedDark
          : _mutedLight;

  static final ThemeData lightTheme = _build(Brightness.light);
  static final ThemeData darkTheme = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final primary = isDark ? primaryDark : primaryLight;
    final bg = isDark ? _bgDark : _bgLight;
    final surface = isDark ? _surfaceDark : _surfaceLight;
    final surfaceAlt = isDark ? _surfaceAltDark : _surfaceAltLight;
    final text = isDark ? _textDark : _textLight;
    final mutedColor = isDark ? _mutedDark : _mutedLight;
    final border = isDark ? _borderDark : _borderLight;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: isDark ? const Color(0xFF0E1420) : Colors.white,
      primaryContainer: primary.withValues(alpha: isDark ? 0.24 : 0.12),
      onPrimaryContainer: text,
      secondary: accent,
      onSecondary: const Color(0xFF241C00),
      secondaryContainer: accent.withValues(alpha: 0.18),
      onSecondaryContainer: text,
      tertiary: success,
      onTertiary: Colors.white,
      error: error,
      onError: Colors.white,
      surface: surface,
      onSurface: text,
      surfaceContainerHighest: surfaceAlt,
      surfaceContainerHigh: surfaceAlt,
      surfaceContainer: surfaceAlt,
      surfaceContainerLow: surface,
      surfaceContainerLowest: bg,
      onSurfaceVariant: mutedColor,
      outline: border,
      outlineVariant: border,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: text,
      onInverseSurface: surface,
      inversePrimary: primary,
    );

    final baseText = GoogleFonts.interTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );

    TextStyle t(double size, FontWeight w, {Color? color, double h = 1.35}) =>
        GoogleFonts.inter(
          fontSize: size,
          fontWeight: w,
          color: color ?? text,
          height: h,
        );

    final textTheme = baseText.copyWith(
      displaySmall: t(30, FontWeight.w700),
      headlineMedium: t(24, FontWeight.w700),
      headlineSmall: t(21, FontWeight.w700),
      titleLarge: t(19, FontWeight.w600),
      titleMedium: t(16, FontWeight.w600),
      titleSmall: t(14, FontWeight.w600),
      bodyLarge: t(16, FontWeight.w400),
      bodyMedium: t(14, FontWeight.w400),
      bodySmall: t(12.5, FontWeight.w400, color: mutedColor),
      labelLarge: t(14, FontWeight.w600),
      labelMedium: t(12, FontWeight.w500, color: mutedColor),
      labelSmall: t(11, FontWeight.w500, color: mutedColor),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,
      primaryColor: primary,
      textTheme: textTheme,
      dividerColor: border,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: text),
        titleTextStyle: t(19, FontWeight.w600),
        systemOverlayStyle:
            isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
        margin: EdgeInsets.zero,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: mutedColor,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: t(15, FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary.withValues(alpha: 0.5)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: t(15, FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: t(14, FontWeight.w600),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStatePropertyAll(t(13, FontWeight.w600)),
          side: WidgetStatePropertyAll(BorderSide(color: border)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceAlt,
        selectedColor: primary.withValues(alpha: 0.16),
        side: BorderSide(color: border),
        labelStyle: t(13, FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: t(18, FontWeight.w700),
        contentTextStyle: t(14.5, FontWeight.w400),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: mutedColor,
        titleTextStyle: t(15, FontWeight.w500),
        subtitleTextStyle: t(12.5, FontWeight.w400, color: mutedColor),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? _surfaceAltDark : const Color(0xFF16202C),
        contentTextStyle: t(13.5, FontWeight.w500, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: t(14, FontWeight.w400, color: mutedColor),
        labelStyle: t(14, FontWeight.w400, color: mutedColor),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 2),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primary.withValues(alpha: 0.25),
        selectionHandleColor: primary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: primary),
      tabBarTheme: TabBarThemeData(
        labelColor: primary,
        unselectedLabelColor: mutedColor,
        indicatorColor: primary,
        labelStyle: t(14, FontWeight.w600),
        unselectedLabelStyle: t(14, FontWeight.w400),
      ),
    );
  }
}
