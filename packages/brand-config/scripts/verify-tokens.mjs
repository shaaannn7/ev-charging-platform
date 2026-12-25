import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const tsSource = fs.readFileSync(path.join(root, 'src/tokens.ts'), 'utf8');
const dartSource = fs.readFileSync(path.join(root, 'lib/design_tokens.dart'), 'utf8');

function extractTsColors(src) {
  const block = src.match(/export const COLORS = \{([\s\S]*?)\} as const;/);
  if (!block) throw new Error('COLORS block not found in src/tokens.ts');
  const map = {};
  for (const m of block[1].matchAll(/(\w+):\s*'(#[0-9A-Fa-f]{6})'/g)) {
    map[m[1]] = m[2].toUpperCase();
  }
  return map;
}

function extractDartColors(src) {
  const map = {};
  for (const m of src.matchAll(/static const int (\w+) = 0xFF([0-9A-Fa-f]{6});/g)) {
    map[m[1]] = `#${m[2].toUpperCase()}`;
  }
  return map;
}

function hexToLuminance(hex) {
  const rgb = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255);
  const lin = rgb.map((c) => (c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4));
  return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2];
}

function contrastRatio(hexA, hexB) {
  const [l1, l2] = [hexToLuminance(hexA), hexToLuminance(hexB)].sort((a, b) => b - a);
  return (l1 + 0.05) / (l2 + 0.05);
}

const tsColors = extractTsColors(tsSource);
const dartColors = extractDartColors(dartSource);

const expectedKeys = [
  'bg', 'surface', 'elevated', 'text', 'muted',
  'accent', 'warning', 'error', 'border', 'inputOutline', 'focusOutline',
  'onAccent', 'onWarning', 'onError',
];

let failed = 0;

// 1. Parity check TS <-> Dart
for (const k of expectedKeys) {
  if (tsColors[k] !== dartColors[k]) {
    console.error(`PARITY FAIL: ${k} TS=${tsColors[k]} Dart=${dartColors[k]}`);
    failed++;
  }
}

// 2. SPEC.md §8 exact token check
const specTokens = {
  bg: '#090A0C',
  surface: '#121418',
  elevated: '#1A1D22',
  text: '#F5F6F7',
  muted: '#9299A3',
  accent: '#8AE0A3',
  warning: '#F5B95C',
  error: '#F07878',
  border: '#272C33',
};
for (const [k, v] of Object.entries(specTokens)) {
  if (tsColors[k] !== v) {
    console.error(`SPEC TOKEN FAIL: ${k} expected ${v} got ${tsColors[k]}`);
    failed++;
  }
}

// 3. WCAG AA contrast checks (4.5:1 minimum for normal text)
const pairs = [
  ['text', 'bg', 4.5],
  ['text', 'surface', 4.5],
  ['text', 'elevated', 4.5],
  ['muted', 'bg', 4.5],
  ['muted', 'surface', 4.5],
  ['muted', 'elevated', 4.5],
  ['accent', 'bg', 4.5],
  ['accent', 'surface', 4.5],
  ['accent', 'elevated', 4.5],
  ['warning', 'bg', 4.5],
  ['warning', 'surface', 4.5],
  ['warning', 'elevated', 4.5],
  ['error', 'bg', 4.5],
  ['error', 'surface', 4.5],
  ['error', 'elevated', 4.5],
  ['onAccent', 'accent', 4.5],
  ['onWarning', 'warning', 4.5],
  ['onError', 'error', 4.5],
  // Non-text UI component outline contrast (WCAG 2.1 SC 1.4.11 >= 3.0:1)
  ['inputOutline', 'bg', 3.0],
  ['inputOutline', 'surface', 3.0],
  ['inputOutline', 'elevated', 3.0],
  ['focusOutline', 'surface', 3.0],
];

for (const [fg, bg, min] of pairs) {
  const ratio = contrastRatio(tsColors[fg], tsColors[bg]);
  const ok = ratio >= min;
  console.log(`${ok ? 'PASS' : 'FAIL'} contrast ${fg}(${tsColors[fg]}) on ${bg}(${tsColors[bg]}) = ${ratio.toFixed(2)}:1 (min ${min}:1)`);
  if (!ok) failed++;
}

// 4. Semantic safety check: UNKNOWN must not reuse accent green
if (/UNKNOWN:\s*COLORS\.accent/.test(tsSource)) {
  console.error('SAFETY FAIL: UNKNOWN maps to COLORS.accent');
  failed++;
}

if (failed > 0) {
  console.error(`Token verification failed with ${failed} error(s).`);
  process.exit(1);
}
console.log(`ALL TOKEN CHECKS PASSED (keys=${expectedKeys.length}, pairs=${pairs.length}, TS<->Dart parity OK).`);
