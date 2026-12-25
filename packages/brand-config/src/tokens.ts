/**
 * AMOLED Dark Design Tokens aligned to SPEC.md §8 & UI Build Prompt.
 * Constraints: WCAG AA text (>=4.5:1), WCAG non-text input/focus (>=3.0:1),
 * zero neon glow, zero decorative gradients, zero heavy blur over maps.
 */
export const COLORS = {
  bg: '#090A0C',
  surface: '#121418',
  elevated: '#1A1D22',
  text: '#F5F6F7',
  muted: '#9299A3',
  accent: '#8AE0A3',
  warning: '#F5B95C',
  error: '#F07878',
  border: '#272C33', // Decorative dividers ONLY (1.20–1.41:1 — too faint for inputs)
  inputOutline: '#6E7785', // Stronger outline for inputs/controls (>=3.73:1 on elevated)
  focusOutline: '#8AE0A3',
  onAccent: '#090A0C',
  onWarning: '#090A0C',
  onError: '#090A0C',
} as const;

export type ColorToken = keyof typeof COLORS;

/**
 * Semantic status token mapping.
 * Rule: UNKNOWN must NEVER reuse the AVAILABLE/accent green token.
 */
export const COMPATIBILITY_COLORS = {
  COMPATIBLE: COLORS.accent,
  CONDITIONAL: COLORS.warning,
  INCOMPATIBLE: COLORS.error,
  UNKNOWN: COLORS.muted,
} as const;

export const AVAILABILITY_COLORS = {
  AVAILABLE: COLORS.accent,
  OCCUPIED: COLORS.warning,
  CHARGING: COLORS.warning,
  RESERVED: COLORS.warning,
  OUT_OF_ORDER: COLORS.error,
  OFFLINE: COLORS.error,
  UNKNOWN: COLORS.muted,
} as const;

export const FRESHNESS_COLORS = {
  LIVE: COLORS.accent,
  RECENTLY_UPDATED: COLORS.text,
  OUTDATED: COLORS.warning,
  USER_REPORTED: COLORS.warning,
  UNVERIFIED: COLORS.muted,
} as const;

export const TYPOGRAPHY = {
  displayFamily: 'Noto Sans',
  bodyFamily: 'Noto Sans',
  fallbackFamily: 'Noto Sans Devanagari',
  sizes: {
    display: 28,
    headline: 22,
    body: 16,
    label: 14,
    caption: 12,
  },
  lineHeights: {
    tight: 1.2,
    body: 1.5,
    relaxed: 1.6,
  },
  useTabularFiguresForMetrics: true,
} as const;

export const SPACING = {
  xs: 4,
  sm: 8,
  md: 12,
  lg: 16,
  xl: 24,
  xxl: 32,
  minTouchTarget: 48,
} as const;

export const RADII = {
  sm: 8,
  card: 12,
  sheet: 24,
  chip: 999,
} as const;

export const MOTION = {
  fastMs: 150,
  normalMs: 200,
  maxTransitionMs: 250,
  allowNeonGlow: false,
  allowHeavyMapBlur: false,
} as const;

export const Z_INDEX = {
  map: 0,
  mapControls: 10,
  bottomSheet: 20,
  modal: 30,
  toast: 50,
} as const;
