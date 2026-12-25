import 'package:ev_charging_mobile/core/theme/app_theme.dart';
import 'package:ev_charging_mobile/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI_V2 dark theme uses exact UI_V2.md tokens and Manrope typography', () {
    final theme = buildEvV2DarkTheme();
    final c = theme.extension<EvSemanticColors>()!;
    expect(theme.useMaterial3, isTrue);
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, const Color(0xFF0E1012));
    expect(c.bg, const Color(0xFF0E1012));
    expect(c.card, const Color(0xFF1A1D20));
    expect(c.raised, const Color(0xFF23272B));
    expect(c.text, const Color(0xFFFFFFFF));
    expect(c.muted, const Color(0xFF9AA0A6));
    expect(c.accent, const Color(0xFF3DF07A));
    expect(c.onAccent, const Color(0xFF07130B));
    expect(c.warning, const Color(0xFFF5B95C));
    expect(c.error, const Color(0xFFF07878));
    expect(c.decorativeBorder, Colors.transparent);
    expect(theme.textTheme.displaySmall?.fontFamily, 'Manrope');
    expect(theme.textTheme.displaySmall?.fontSize, 28);
    expect(theme.textTheme.displaySmall?.fontWeight, FontWeight.w700);
    expect(theme.textTheme.headlineSmall?.fontSize, 18);
    expect(theme.textTheme.headlineSmall?.fontWeight, FontWeight.w600);
    expect(theme.textTheme.titleMedium?.fontSize, 16);
    expect(theme.textTheme.titleMedium?.fontWeight, FontWeight.w600);
    expect(theme.textTheme.labelMedium?.fontSize, 13);
    expect(theme.textTheme.labelMedium?.fontWeight, FontWeight.w500);
  });
}
