// 主题 Provider —— 由 AppProvider 间接驱动，避免双重状态
// themeData 缓存同一引用，避免 AnimatedTheme 误判"主题变了"

import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/app_theme.dart';

class ThemeController extends ChangeNotifier {
  ThemeController(this._themeName);

  ThemeName _themeName;
  ThemeData? _cachedThemeData;

  ThemeName get themeName => _themeName;

  ThemeData get themeData {
    final cached = _cachedThemeData;
    if (cached != null) return cached;
    final t = AppThemes.themeData(_themeName);
    _cachedThemeData = t;
    return t;
  }

  void setTheme(ThemeName name) {
    if (_themeName == name) return;
    _themeName = name;
    _cachedThemeData = null; // 让 getter 重建并缓存新引用
    notifyListeners();
  }
}