// 基础 smoke test —— 验证 AppProvider 能正确加载种子数据

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:time_memory/data/seed_anniversaries.dart';
import 'package:time_memory/providers/app_provider.dart';
import 'package:time_memory/services/storage_service.dart';

void main() {
  testWidgets('AppProvider loads seed anniversaries', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final provider = AppProvider(storage);

    expect(provider.anniversaries, isNotEmpty);
    expect(provider.anniversaries.length, kSeedAnniversaries.length);
    expect(provider.settings.defaultView, isNotNull);
  });
}