// 入口文件

import 'package:flutter/material.dart';

import 'app.dart';
import 'providers/app_provider.dart';
import 'providers/theme_controller.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  final appProvider = AppProvider(storage);
  appProvider.initFestivals();
  await appProvider.refreshFestivalsIfNeeded();
  appProvider.recalculateAllNextDates();
  appProvider.refreshExpiredStatus();
  final themeController = ThemeController(appProvider.settings.theme);
  // 监听设置变化，联动主题
  appProvider.addListener(() {
    themeController.setTheme(appProvider.settings.theme);
  });
  runApp(TimeMemoApp(
    storage: storage,
    appProvider: appProvider,
    themeController: themeController,
  ));
}
