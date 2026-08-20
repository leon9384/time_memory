// 应用根 Widget

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_provider.dart';
import 'providers/theme_controller.dart';
import 'screens/root_screen.dart';
import 'services/storage_service.dart';
import 'widgets/toast.dart';

class TimeMemoApp extends StatelessWidget {
  const TimeMemoApp({
    super.key,
    required this.storage,
    required this.appProvider,
    required this.themeController,
  });

  final StorageService storage;
  final AppProvider appProvider;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider<AppProvider>.value(value: appProvider),
        ChangeNotifierProvider<ThemeController>.value(value: themeController),
      ],
      child: Consumer<ThemeController>(
        builder: (context, controller, _) {
          return MaterialApp(
            title: '时忆',
            debugShowCheckedModeBanner: false,
            theme: controller.themeData,
            themeAnimationDuration: const Duration(milliseconds: 320),
            themeAnimationCurve: Curves.easeOutCubic,
            home: const ToastHost(child: RootScreen()),
          );
        },
      ),
    );
  }
}
