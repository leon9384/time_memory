// 导入校验测试

import 'package:flutter_test/flutter_test.dart';
import 'package:time_memory/models/anniversary.dart';
import 'package:time_memory/models/enums.dart';
import 'package:time_memory/models/settings.dart';
import 'package:time_memory/services/import_service.dart';

void main() {
  group('validateImportPayload', () {
    test('rejects non-object root', () {
      final r = validateImportPayload('hello');
      expect(r, isA<ValidateError>());
      expect((r as ValidateError).error, contains('JSON 对象'));
    });

    test('rejects missing anniversaries array', () {
      final r = validateImportPayload({'foo': 1});
      expect(r, isA<ValidateError>());
    });

    test('rejects record missing required fields', () {
      final payload = {
        'anniversaries': [
          {'id': 'a', 'name': 'x'}
        ]
      };
      final r = validateImportPayload(payload);
      expect(r, isA<ValidateError>());
    });

    test('accepts well-formed payload', () {
      final ann = Anniversary(
        id: 'a-1',
        name: '测试',
        date: '2024-01-01',
        calendarType: CalendarType.solar,
        displayMode: DisplayMode.both,
        category: Category.other,
        repeat: Repeat.yearly,
        reminder: true,
        reminderDays: 3,
        notes: '',
        createdAt: 0,
      );
      final payload = {
        'anniversaries': [ann.toJson()],
        'settings': const AppSettings().toJson(),
        'exportedAt': '2024-01-01T00:00:00.000',
      };
      final r = validateImportPayload(payload);
      expect(r, isA<ValidateOk>());
      final ok = r as ValidateOk;
      expect(ok.data.anniversaries.length, 1);
      expect(ok.data.anniversaries.first.name, '测试');
      expect(ok.data.exportedAt, isNotNull);
      expect(ok.data.settings, isNotNull);
    });

    test('tolerates settings with partial fields', () {
      final ann = Anniversary(
        id: 'a-1',
        name: '测试',
        date: '2024-01-01',
        calendarType: CalendarType.solar,
        displayMode: DisplayMode.both,
        category: Category.other,
        repeat: Repeat.yearly,
        reminder: true,
        reminderDays: 3,
        notes: '',
        createdAt: 0,
      );
      final payload = {
        'anniversaries': [ann.toJson()],
        'settings': {'theme': 'minimal'}
      };
      final r = validateImportPayload(payload);
      expect(r, isA<ValidateOk>());
      final ok = r as ValidateOk;
      expect(ok.data.settings!.theme, ThemeName.minimal);
    });
  });

  group('Anniversary fromJson status fallback', () {
    Map<String, dynamic> baseJson(String date) => {
          'id': 'a-1',
          'name': '测试',
          'date': date,
          'calendarType': 'solar',
          'displayMode': 'both',
          'category': 'other',
          'repeat': 'none',
          'reminder': false,
          'reminderDays': 0,
          'notes': '',
          'createdAt': 0,
        };

    test('missing status defaults to active', () {
      final json = baseJson('2099-01-01');
      final ann = Anniversary.fromJson(json);
      expect(ann.status, AnniversaryStatus.active);
    });

    test('explicit expired is parsed', () {
      final json = baseJson('2099-01-01')..['status'] = 'expired';
      final ann = Anniversary.fromJson(json);
      expect(ann.status, AnniversaryStatus.expired);
    });

    test('unknown status string defaults to active', () {
      final json = baseJson('2099-01-01')..['status'] = 'bogus';
      final ann = Anniversary.fromJson(json);
      expect(ann.status, AnniversaryStatus.active);
    });
  });
}
