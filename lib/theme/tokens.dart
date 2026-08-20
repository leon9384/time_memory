// 主题 token —— 颜色/字体/圆角

import 'package:flutter/material.dart';

class ThemeTokens {
  const ThemeTokens({
    required this.name,
    required this.primary,
    required this.primaryForeground,
    required this.primary50,
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.muted,
    required this.mutedForeground,
    required this.border,
    required this.input,
    required this.ring,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.isDark,
    required this.heroGradient,
    required this.heroOverlay,
    required this.shadowLow,
    required this.primaryFocusRing,
  });

  final String name;
  final Color primary;
  final Color primaryForeground;
  final Color primary50;
  final Color background;
  final Color foreground;
  final Color card;
  final Color cardForeground;
  final Color popover;
  final Color popoverForeground;
  final Color muted;
  final Color mutedForeground;
  final Color border;
  final Color input;
  final Color ring;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final bool isDark;

  /// 首页 / 详情页 Hero 渐变
  final List<Color> heroGradient;

  /// Hero 上覆盖在渐变背景上的"半透白"徽章底（dark 主题下自动变深）
  final Color heroOverlay;

  /// 阴影色（低强度 6% 不透明黑/白，dark 主题下适配为深色版）
  final Color shadowLow;

  /// 主题卡 active 阴影环 / 选中态泛光
  final Color primaryFocusRing;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXxl = 24;
  static const double radiusFull = 999;
}
