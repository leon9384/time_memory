// NearestHero widget 测试 —— 验证 PageView 翻页与 AnimatedSwitcher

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
import 'package:time_memory/services/storage_service.dart';
import 'package:time_memory/widgets/nearest_hero.dart';

/// 构造一组"同倒计时"的多个 anniversary（让 _computeNearest 选多条）
List<Anniversary> _multipleNearest() {
  final base = DateTime.now();
  final sameDateIso =
      '${base.year}-${base.month.toString().padLeft(2, '0')}-${base.day.toString().padLeft(2, '0')}';
  return [
    Anniversary(
      id: 'n-1',
      name: '阿尔法纪念日',
      date: sameDateIso,
      calendarType: CalendarType.solar,
      displayMode: DisplayMode.countdown,
      category: Category.love,
      repeat: Repeat.none,
      reminder: false,
      reminderDays: 0,
      notes: '',
      createdAt: 0,
    ),
    Anniversary(
      id: 'n-2',
      name: '贝塔纪念日',
      date: sameDateIso,
      calendarType: CalendarType.solar,
      displayMode: DisplayMode.countdown,
      category: Category.birthday,
      repeat: Repeat.none,
      reminder: false,
      reminderDays: 0,
      notes: '',
      createdAt: 1,
    ),
    Anniversary(
      id: 'n-3',
      name: '伽马纪念日',
      date: sameDateIso,
      calendarType: CalendarType.solar,
      displayMode: DisplayMode.countdown,
      category: Category.work,
      repeat: Repeat.none,
      reminder: false,
      reminderDays: 0,
      notes: '',
      createdAt: 2,
    ),
  ];
}

Future<({StorageService storage, AppProvider provider, ThemeController theme})> _setup() async {
  SharedPreferences.setMockInitialValues({});
  final storage = await StorageService.create();
  await storage.saveAnniversaries(kSeedAnniversaries);
  final provider = AppProvider(storage);
  provider.updateSettings(
    provider.settings.copyWith(defaultView: ViewMode.list),
  );
  final theme = ThemeController(provider.settings.theme);
  return (storage: storage, provider: provider, theme: theme);
}

Widget _wrap({required AppProvider provider, required ThemeController theme, required StorageService storage, required List<Anniversary> items}) {
  return MultiProvider(
    providers: [
      Provider<StorageService>.value(value: storage),
      ChangeNotifierProvider<AppProvider>.value(value: provider),
      ChangeNotifierProvider<ThemeController>.value(value: theme),
    ],
    child: MaterialApp(
      theme: theme.themeData,
      home: Scaffold(
        body: NearestHero(
          items: items,
          onTap: (_) {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('NearestHero 单张时不渲染指示点', (tester) async {
    final s = await _setup();
    await tester.pumpWidget(_wrap(
      provider: s.provider, theme: s.theme, storage: s.storage,
      items: [kSeedAnniversaries.first],
    ));
    await tester.pumpAndSettle();
    // 单张不应有翻页指示点（>=2 个 AnimatedContainer）
    final indicators = find.byType(AnimatedContainer);
    expect(indicators.evaluate().length, lessThan(2));
  });

  testWidgets('NearestHero 多张时渲染 "1/3" 索引', (tester) async {
    final s = await _setup();
    await tester.pumpWidget(_wrap(
      provider: s.provider, theme: s.theme, storage: s.storage,
      items: _multipleNearest(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('NearestHero 翻页后索引变成 2/3', (tester) async {
    final s = await _setup();
    await tester.pumpWidget(_wrap(
      provider: s.provider, theme: s.theme, storage: s.storage,
      items: _multipleNearest(),
    ));
    await tester.pumpAndSettle();

    // 找到 PageView，drag 翻到第二页
    final pageView = find.byType(PageView);
    expect(pageView, findsOneWidget);
    await tester.drag(pageView, const Offset(-500, 0));
    await tester.pumpAndSettle();

    // 翻到第 2 张
    expect(find.text('2/3'), findsOneWidget);
  });

  testWidgets('NearestHero 翻页时主指标数字会切换', (tester) async {
    // 用不同倒计时的两个条目
    final base = DateTime.now();
    final a1 = Anniversary(
      id: 'a-1',
      name: 'A',
      date: '${base.year}-${base.month.toString().padLeft(2, '0')}-${base.day.toString().padLeft(2, '0')}',
      calendarType: CalendarType.solar,
      displayMode: DisplayMode.countdown,
      category: Category.love,
      repeat: Repeat.none,
      reminder: false,
      reminderDays: 0,
      notes: '',
      createdAt: 0,
    );
    // 创建一个 future 日期让 countdown 不一样
    final futureBase = base.add(const Duration(days: 10));
    final a2 = Anniversary(
      id: 'a-2',
      name: 'B',
      date: '${futureBase.year}-${futureBase.month.toString().padLeft(2, '0')}-${futureBase.day.toString().padLeft(2, '0')}',
      calendarType: CalendarType.solar,
      displayMode: DisplayMode.countdown,
      category: Category.love,
      repeat: Repeat.none,
      reminder: false,
      reminderDays: 0,
      notes: '',
      createdAt: 1,
    );

    final s = await _setup();
    await tester.pumpWidget(_wrap(
      provider: s.provider, theme: s.theme, storage: s.storage,
      items: [a1, a2],
    ));
    await tester.pumpAndSettle();

    // 翻页
    final pageView = find.byType(PageView);
    await tester.drag(pageView, const Offset(-500, 0));
    await tester.pumpAndSettle();

    // 第二张的主标题应展示 "B"
    expect(find.text('B'), findsOneWidget);
  });
}
