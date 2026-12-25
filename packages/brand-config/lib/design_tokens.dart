/// AMOLED Dark Design Tokens aligned to SPEC.md §8 & UI Build Prompt.
/// Mirror of src/tokens.ts — verified by scripts/verify-tokens.mjs.
/// Constraints: WCAG AA text (>=4.5:1), WCAG non-text input outline (>=3.0:1),
/// zero neon glow, zero decorative gradients, zero heavy blur over maps.
class AppColorsHex {
  const AppColorsHex._();

  static const int bg = 0xFF090A0C;
  static const int surface = 0xFF121418;
  static const int elevated = 0xFF1A1D22;
  static const int text = 0xFFF5F6F7;
  static const int muted = 0xFF9299A3;
  static const int accent = 0xFF8AE0A3;
  static const int warning = 0xFFF5B95C;
  static const int error = 0xFFF07878;
  static const int border = 0xFF272C33;
  static const int inputOutline = 0xFF6E7785;
  static const int focusOutline = 0xFF8AE0A3;
  static const int onAccent = 0xFF090A0C;
  static const int onWarning = 0xFF090A0C;
  static const int onError = 0xFF090A0C;
}

class AppTypography {
  const AppTypography._();

  static const String displayFamily = 'Noto Sans';
  static const String bodyFamily = 'Noto Sans';
  static const String fallbackFamily = 'Noto Sans Devanagari';

  static const double display = 28.0;
  static const double headline = 22.0;
  static const double body = 16.0;
  static const double label = 14.0;
  static const double caption = 12.0;

  static const double lineHeightTight = 1.2;
  static const double lineHeightBody = 1.5;
  static const double lineHeightRelaxed = 1.6;
  static const bool useTabularFiguresForMetrics = true;
}

class AppSpacing {
  const AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double minTouchTarget = 48.0;
}

class AppRadii {
  const AppRadii._();

  static const double sm = 8.0;
  static const double card = 12.0;
  static const double sheet = 24.0;
  static const double chip = 999.0;
}

class AppMotion {
  const AppMotion._();

  static const int fastMs = 150;
  static const int normalMs = 200;
  static const int maxTransitionMs = 250;
  static const bool allowNeonGlow = false;
  static const bool allowHeavyMapBlur = false;
}
