import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// UI_V2 dark Material 3 theme.
/// - Colors: bg #0E1012, card #1A1D20, raised #23272B, accent #3DF07A, onAccent #07130B.
/// - Depth: tonal layers, NO grey outlines; accent border ONLY for selection/focus.
/// - Radii: cards 22, tiles 18, sheet 32, buttons fully rounded (StadiumBorder).
/// - Type: Manrope (bundled) + Noto Sans Devanagari fallback.
///   Names 28/700, titles 18/600, values 16/600, labels 13/500.
ThemeData buildEvV2DarkTheme() {
  const c = EvSemanticColors.dark;
  const fallback = V2Type.fallback;

  final scheme = ColorScheme.dark(
    primary: c.accent,
    onPrimary: c.onAccent,
    secondary: c.muted,
    onSecondary: c.bg,
    surface: c.card,
    onSurface: c.text,
    surfaceContainerLow: c.card,
    surfaceContainer: c.raised,
    surfaceContainerHigh: c.raised,
    error: c.error,
    onError: c.onError,
    outline: Colors.transparent,
    outlineVariant: Colors.transparent,
  );

  final textTheme = TextTheme(
    // Names: 28 / 700
    displaySmall: TextStyle(
      fontFamily: V2Type.family,
      fontFamilyFallback: fallback,
      fontSize: V2Type.nameSize,
      fontWeight: V2Type.nameWeight,
      letterSpacing: -0.5,
      height: 1.15,
      color: c.text,
    ),
    // Titles: 18 / 600
    headlineSmall: TextStyle(
      fontFamily: V2Type.family,
      fontFamilyFallback: fallback,
      fontSize: V2Type.titleSize,
      fontWeight: V2Type.titleWeight,
      letterSpacing: -0.2,
      height: 1.25,
      color: c.text,
    ),
    // Values / emphasized body: 16 / 600
    titleMedium: TextStyle(
      fontFamily: V2Type.family,
      fontFamilyFallback: fallback,
      fontSize: V2Type.valueSize,
      fontWeight: V2Type.valueWeight,
      height: 1.25,
      color: c.text,
    ),
    // Body copy: 16 / 400
    bodyLarge: TextStyle(
      fontFamily: V2Type.family,
      fontFamilyFallback: fallback,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: c.text,
    ),
    bodyMedium: TextStyle(
      fontFamily: V2Type.family,
      fontFamilyFallback: fallback,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: c.text,
    ),
    // Action labels: 15 / 600
    labelLarge: TextStyle(
      fontFamily: V2Type.family,
      fontFamilyFallback: fallback,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: c.text,
    ),
    // Labels: 13 / 500
    labelMedium: TextStyle(
      fontFamily: V2Type.family,
      fontFamilyFallback: fallback,
      fontSize: V2Type.labelSize,
      fontWeight: V2Type.labelWeight,
      height: 1.25,
      color: c.text,
    ),
    bodySmall: TextStyle(
      fontFamily: V2Type.family,
      fontFamilyFallback: fallback,
      fontSize: V2Type.labelSize,
      fontWeight: V2Type.labelWeight,
      height: 1.35,
      color: c.muted,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: V2Type.family,
    fontFamilyFallback: fallback,
    scaffoldBackgroundColor: c.bg,
    colorScheme: scheme,
    textTheme: textTheme,
    extensions: const [EvSemanticColors.dark],
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineSmall,
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(V2Radii.card),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(V2Radii.sheet)),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: c.text.withValues(alpha: 0.06),
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        elevation: 0,
        minimumSize: const Size(V2Space.minTouchTarget, V2Space.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: const StadiumBorder(),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: c.raised,
        foregroundColor: c.text,
        elevation: 0,
        minimumSize: const Size(V2Space.minTouchTarget, V2Space.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        textStyle: textTheme.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.raised,
      hintStyle: textTheme.bodyMedium?.copyWith(color: c.muted),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: V2Space.lg,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(V2Radii.tile),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(V2Radii.tile),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(V2Radii.tile),
        borderSide: BorderSide(color: c.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(V2Radii.tile),
        borderSide: BorderSide(color: c.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(V2Radii.tile),
        borderSide: BorderSide(color: c.error, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.raised,
      selectedColor: c.accent,
      checkmarkColor: c.onAccent,
      labelStyle: textTheme.labelMedium,
      secondaryLabelStyle: textTheme.labelMedium?.copyWith(color: c.onAccent),
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: V2Space.md, vertical: 10),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accent,
        minimumSize: const Size(V2Space.minTouchTarget, V2Space.minTouchTarget),
        shape: const StadiumBorder(),
        textStyle: textTheme.labelLarge,
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return c.onAccent;
        return c.text;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return c.accent;
        return c.raised;
      }),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return c.accent;
        return c.raised;
      }),
      checkColor: WidgetStatePropertyAll(c.onAccent),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return c.accent;
        return c.muted;
      }),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      elevation: 0,
      titleTextStyle: textTheme.headlineSmall,
      contentTextStyle: textTheme.bodyMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(V2Radii.card),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.raised,
      elevation: 0,
      contentTextStyle: textTheme.bodyMedium,
      actionTextColor: c.accent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(V2Radii.tile),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.card,
      indicatorColor: V2Effects.selectedTint(c.accent, c.raised),
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: c.accent);
        }
        return IconThemeData(color: c.muted);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return textTheme.labelMedium?.copyWith(color: c.accent);
        }
        return textTheme.labelMedium?.copyWith(color: c.muted);
      }),
    ),
  );
}

/// Alias kept so existing callers compile cleanly while Steps 2–5 rebuild screens.
ThemeData buildAmoledDarkTheme() => buildEvV2DarkTheme();
