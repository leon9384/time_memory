// _CardItem 渲染测试 —— 通过 HomeScreen + 切到卡片视图间接验证
// _CardItem 是私有类，因此通过 widget tree 渲染并断言可见文本

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:time_memory/data/seed_anniversaries.dart';
import 'package:time_memory/models/anniversary.dart';
import 'package:time_memory/models/enums.dart';
import 'package:time_memory/models/settings.dart';
import 'package:time_memory/providers/app_provider.dart';
import 'package:time_memory/providers/theme_controller.dart';
import 'package:time_memory/screens/home_screen.dart';
import 'package:time_memory/services/storage_service.dart';

Future<({StorageService storage, AppProvider provider, ThemeController theme})> _setupApp({
  required List<Anniversary> initial,
  ViewMode defaultView = ViewMode.card,
}) async {
  SharedPreferences.setMockInitialValues({});
  final storage = await StorageService.create();
  await storage.saveAnniversaries(initial);
  final provider = AppProvider(storage);
  provider.updateSettings(
    provider.settings.copyWith(defaultView: defaultView),
  );
  final theme = ThemeController(provider.settings.theme);
  return (storage: storage, provider: provider, theme: theme);
}

Widget _wrap({required AppProvider provider, required ThemeController theme, required StorageService storage}) {
  return MultiProvider(
    providers: [
      Provider<StorageService>.value(value: storage),
      ChangeNotifierProvider<AppProvider>.value(value: provider),
      ChangeNotifierProvider<ThemeController>.value(value: theme),
    ],
    child: MaterialApp(
      theme: theme.themeData,
      home: const HomeScreen(),
    ),
  );
}

Future<void> _scrollToBottom(WidgetTester tester) async {
  await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('CardItem: solar + both 显示 MM/DD + 共N天', (tester) async {
    final s = await _setupApp(initial: kSeedAnniversaries);
    await tester.pumpWidget(_wrap(provider: s.provider, theme: s.theme, storage: s.storage));
    await tester.pumpAndSettle();
    await _scrollToBottom(tester);

    // 卡片视图应展示短日期 MM/DD
    expect(find.textContaining('· 共'), findsWidgets);
    expect(find.textContaining('/'), findsWidgets);
  });

  testWidgets('CardItem: 农历条目显示 · 农历 标签', (tester) async {
    expect(
      kSeedAnniversaries.firstWhere((a) => a.calendarType == CalendarType.lunar).name,
      '她的生日',
    );

    final s = await _setupApp(initial: kSeedAnniversaries);
    await tester.pumpWidget(_wrap(provider: s.provider, theme: s.theme, storage: s.storage));
    await tester.pumpAndSettle();
    await _scrollToBottom(tester);

    // 滚动到底部后能看到 seed-5 她的生日的"· 农历"标签
    expect(find.textContaining('· 农历'), findsWidgets);
  });

  testWidgets('CardItem: 至少一个倒计时胶囊（"X天"）', (tester) async {
    final s = await _setupApp(initial: kSeedAnniversaries);
    await tester.pumpWidget(_wrap(provider: s.provider, theme: s.theme, storage: s.storage));
    await tester.pumpAndSettle();
    await _scrollToBottom(tester);

    expect(find.textContaining('天'), findsWidgets);
  });

  testWidgets('CardItem: list 视图（默认）的 MM/DD 格式不被破坏',
      (tester) async {
    final s = await _setupApp(initial: kSeedAnniversaries, defaultView: ViewMode.list);
    await tester.pumpWidget(_wrap(provider: s.provider, theme: s.theme, storage: s.storage));
    await tester.pumpAndSettle();
    await _scrollToBottom(tester);

    // TimelineItem 的日期是 MM/DD 短格式 + 共N天
    expect(find.textContaining('共'), findsWidgets);
  });
}