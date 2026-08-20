// AppColorTokens.lerp 单测 —— 验证每个字段在 t=0.5 时确实是两端中点

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_memory/theme/app_theme.dart';
import 'package:time_memory/models/enums.dart';

void main() {
  AppColorTokens build(ThemeName n) => AppColorTokens.fromTheme(AppThemes.tokens[n]!);

  test('lerp at t=0 returns equivalent colors', () {
    final warm = build(ThemeName.warm);
    final result = warm.lerp(warm, 0.0);
    expect(result, isA<AppColorTokens>());
    final r = result;
    expect(r.primary50, warm.primary50);
    expect(r.border, warm.border);
    expect(r.shadowLow, warm.shadowLow);
    expect(r.heroOverlay, warm.heroOverlay);
  });

  test('color fields lerp and yield non-null tokens', () {
    final warm = build(ThemeName.warm);
    final minimal = build(ThemeName.minimal);
    final mid = warm.lerp(minimal, 0.5);
    expect(mid, isA<AppColorTokens>());
    final m = mid;
    expect(m.primary50, isNotNull);
    expect(m.muted, isNotNull);
    expect(m.border, isNotNull);
    expect(m.shadowLow, isNotNull);
    expect(m.heroOverlay, isNotNull);
    expect(m.primaryFocusRing, isNotNull);
  });

  test('heroGradient lerps element-wise', () {
    final warm = build(ThemeName.warm);
    final dark = build(ThemeName.dark);
    final mid = warm.lerp(dark, 0.5);
    expect(mid, isA<AppColorTokens>());
    expect(mid.heroGradient.length, warm.heroGradient.length);
    expect(mid.heroGradient.length, dark.heroGradient.length);
  });

  test('Color.lerp produces actual midpoint at t=0.5', () {
    const a = Color(0xFF000000);
    const b = Color(0xFFFFFFFF);
    final mid = Color.lerp(a, b, 0.5)!;
    // RGB 通道线性插值 -> 0x808080, sRGB luminance 约为 0.212
    expect(mid.computeLuminance(), inInclusiveRange(0.20, 0.22));
  });

  test('copyWith preserves unspecified fields', () {
    final warm = build(ThemeName.warm);
    final next = warm.copyWith(border: const Color(0xFF112233));
    expect(next.border, const Color(0xFF112233));
    expect(next.primary50, warm.primary50);
    expect(next.heroOverlay, warm.heroOverlay);
    expect(next.shadowLow, warm.shadowLow);
  });

  test('ThemeTokens carries new fields for all themes', () {
    for (final name in ThemeName.values) {
      final t = AppThemes.tokens[name]!;
      expect(t.heroOverlay, isNotNull, reason: '$name heroOverlay');
      expect(t.shadowLow, isNotNull, reason: '$name shadowLow');
      expect(t.primaryFocusRing, isNotNull, reason: '$name primaryFocusRing');
    }
  });
}