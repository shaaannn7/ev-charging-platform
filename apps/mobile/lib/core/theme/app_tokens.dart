import 'package:flutter/material.dart';

/// UI_V2 exact color tokens.
/// Depth uses tonal layers — no grey outlines; accent border ONLY for selection.
abstract final class V2Colors {
  static const Color bg = Color(0xFF0E1012);
  static const Color card = Color(0xFF1A1D20);
  static const Color raised = Color(0xFF23272B);
  static const Color text = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFF9AA0A6);
  static const Color accent = Color(0xFF3DF07A);
  static const Color accentHighlight = Color(0xFF5CF691);
  static const Color accentDeep = Color(0xFF27CE62);
  static const Color onAccent = Color(0xFF07130B);
  static const Color warning = Color(0xFFF5B95C);
  static const Color error = Color(0xFFF07878);
  static const Color onSemantic = Color(0xFF07130B);
}

/// UI_V2 exact radius tokens.
abstract final class V2Radii {
  static const double card = 22.0;
  static const double tile = 18.0;
  static const double sheet = 32.0;
  static const double pill = 999.0;
}

/// UI_V2 exact spacing tokens.
abstract final class V2Space {
  static const double screenMargin = 20.0;
  static const double cardPadding = 18.0;
  static const double gap = 12.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 18.0;
  static const double xl = 24.0;
  static const double minTouchTarget = 48.0;
}

/// UI_V2 exact typography tokens (Manrope bundled + Noto Sans Devanagari fallback).
abstract final class V2Type {
  static const String family = 'Manrope';
  static const String fallbackFamily = 'Noto Sans Devanagari';
  static const List<String> fallback = [fallbackFamily];

  static const double nameSize = 28.0;
  static const FontWeight nameWeight = FontWeight.w700;

  static const double titleSize = 18.0;
  static const FontWeight titleWeight = FontWeight.w600;

  static const double valueSize = 16.0;
  static const FontWeight valueWeight = FontWeight.w600;

  static const double labelSize = 13.0;
  static const FontWeight labelWeight = FontWeight.w500;
}

/// UI_V2 motion constants (200 ms ease; respects system reduced-motion).
abstract final class V2Motion {
  static const int durationMs = 200;
  static const int pressMs = 140;
  static const Curve ease = Curves.easeOutCubic;
}

/// UI_V2 visual effects — subtle green gradient on accent fills, faint halo on
/// selected map callouts, and faint ring glow under vehicle renders.
abstract final class V2Effects {
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      V2Colors.accentHighlight,
      V2Colors.accent,
      V2Colors.accentDeep,
    ],
  );

  static Color selectedTint(Color accent, Color base) =>
      Color.alphaBlend(accent.withValues(alpha: 0.16), base);

  static List<BoxShadow> selectedHalo(Color accent) => [
        BoxShadow(
          color: accent.withValues(alpha: 0.28),
          blurRadius: 16,
          spreadRadius: 1,
        ),
      ];

  static List<BoxShadow> floatingSurfaceShadow() => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.42),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static Color tonalTint(Color tone, Color base, {double alpha = 0.14}) =>
      Color.alphaBlend(tone.withValues(alpha: alpha), base);
}

/// Semantic color extension wired to UI_V2 tokens.
/// Keeps `surface` (= card) and `elevated` (= raised) aliases so domain
/// widgets and screens across Steps 2–5 transition cleanly.
@immutable
class EvSemanticColors extends ThemeExtension<EvSemanticColors> {
  const EvSemanticColors({
    required this.bg,
    required this.surface,
    required this.elevated,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.warning,
    required this.onWarning,
    required this.error,
    required this.onError,
    required this.decorativeBorder,
    required this.inputOutline,
    required this.focusOutline,
  });

  static const EvSemanticColors dark = EvSemanticColors(
    bg: V2Colors.bg,
    surface: V2Colors.card,
    elevated: V2Colors.raised,
    text: V2Colors.text,
    muted: V2Colors.muted,
    accent: V2Colors.accent,
    onAccent: V2Colors.onAccent,
    warning: V2Colors.warning,
    onWarning: V2Colors.onSemantic,
    error: V2Colors.error,
    onError: V2Colors.onSemantic,
    // UI_V2 forbids grey outlines — tonal layers carry depth; accent only on selection.
    decorativeBorder: Colors.transparent,
    inputOutline: V2Colors.raised,
    focusOutline: V2Colors.accent,
  );

  final Color bg;
  final Color surface;
  final Color elevated;
  final Color text;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color warning;
  final Color onWarning;
  final Color error;
  final Color onError;
  final Color decorativeBorder;
  final Color inputOutline;
  final Color focusOutline;

  /// UI_V2 alias for `#1A1D20`.
  Color get card => surface;

  /// UI_V2 alias for `#23272B`.
  Color get raised => elevated;

  /// Accent border color strictly for selected states.
  Color get selectionBorder => accent;

  @override
  EvSemanticColors copyWith({
    Color? bg,
    Color? surface,
    Color? elevated,
    Color? text,
    Color? muted,
    Color? accent,
    Color? onAccent,
    Color? warning,
    Color? onWarning,
    Color? error,
    Color? onError,
    Color? decorativeBorder,
    Color? inputOutline,
    Color? focusOutline,
  }) {
    return EvSemanticColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      elevated: elevated ?? this.elevated,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      decorativeBorder: decorativeBorder ?? this.decorativeBorder,
      inputOutline: inputOutline ?? this.inputOutline,
      focusOutline: focusOutline ?? this.focusOutline,
    );
  }

  @override
  EvSemanticColors lerp(ThemeExtension<EvSemanticColors>? other, double t) {
    if (other is! EvSemanticColors) return this;
    return EvSemanticColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      decorativeBorder: Color.lerp(decorativeBorder, other.decorativeBorder, t)!,
      inputOutline: Color.lerp(inputOutline, other.inputOutline, t)!,
      focusOutline: Color.lerp(focusOutline, other.focusOutline, t)!,
    );
  }
}

extension EvThemeContext on BuildContext {
  EvSemanticColors get evColors =>
      Theme.of(this).extension<EvSemanticColors>() ?? EvSemanticColors.dark;

  /// Respects system reduced-motion setting; defaults to UI_V2's 200 ms.
  Duration evMotionDuration([int ms = V2Motion.durationMs]) {
    if (MediaQuery.disableAnimationsOf(this)) return Duration.zero;
    return Duration(milliseconds: ms);
  }
}

/// Custom motion curves aligned with UI_V2 (200 ms crisp ease-out).
abstract final class EvMotionCurves {
  static const Curve easeOut = V2Motion.ease;
  static const Curve easeInOut = Curves.easeInOutCubic;
  static const Curve drawer = Cubic(0.32, 0.72, 0.0, 1.0);
}

/// Tabular numerals helper for kW, ₹, and km readouts.
TextStyle withTabularFigures(TextStyle base) {
  return base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
