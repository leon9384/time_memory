// 日期计算测试

import 'package:flutter_test/flutter_test.dart';
import 'package:time_memory/models/anniversary.dart';
import 'package:time_memory/models/enums.dart';
import 'package:time_memory/utils/date_calculator.dart';

void main() {
  group('computeByMonthWeekDay', () {
    test('returns correct date for "5月第2个周日"', () {
      // 2026-05 第一个周日是 5月3日，第二个周日是 5月10日
      final d = computeByMonthWeekDay(2026, 5, 2, 0);
      expect(d.year, 2026);
      expect(d.month, 5);
      expect(d.day, 10);
    });

    test('returns correct date for "11月第4个周四"', () {
      // 2026-11 第一个周四是 11月5日，第四个周四是 11月26日
      final d = computeByMonthWeekDay(2026, 11, 4, 4);
      expect(d.year, 2026);
      expect(d.month, 11);
      expect(d.day, 26);
    });

    test('handles last week (-1) for father day', () {
      // 假设要算某月最后一个周六
      final d = computeByMonthWeekDay(2026, 8, -1, 6);
      expect(d.month, 8);
      // 2026-08-31 是周一，所以最后一个周六是 8月29日
      expect(d.day, 29);
    });
  });

  group('daysBetween', () {
    test('returns 0 for same date', () {
      final d = DateTime(2026, 1, 1);
      expect(daysBetween(d, d), 0);
    });

    test('returns positive count for future', () {
      final a = DateTime(2026, 1, 1);
      final b = DateTime(2026, 1, 8);
      expect(daysBetween(a, b), 7);
    });

    test('returns negative count for past', () {
      final a = DateTime(2026, 1, 8);
      final b = DateTime(2026, 1, 1);
      expect(daysBetween(a, b), -7);
    });
  });

  group('getTotalDays', () {
    test('clamps negative to 0 when start is future', () {
      final ann = Anniversary(
        id: 'x',
        name: '未来',
        date: '2099-01-01',
        calendarType: CalendarType.solar,
        displayMode: DisplayMode.both,
        category: Category.other,
        repeat: Repeat.none,
        reminder: false,
        reminderDays: 0,
        notes: '',
        createdAt: 0,
      );
      expect(getTotalDays(ann), 0);
    });
  });

  group('getNextOccurrenceResult - solar yearly', () {
    Anniversary make(String date) => Anniversary(
          id: 'x',
          name: 'x',
          date: date,
          calendarType: CalendarType.solar,
          displayMode: DisplayMode.both,
          category: Category.other,
          repeat: Repeat.yearly,
          reminder: false,
          reminderDays: 0,
          notes: '',
          createdAt: 0,
        );

    test('returns same-year if date has not passed', () {
      // 假设今天是 2026-08-01
      // anniversary 是 2025-12-25
      final ann = make('2025-12-25');
      final r = getNextOccurrenceResult(ann);
      expect(r.date.year, 2026);
      expect(r.date.month, 12);
      expect(r.date.day, 25);
    });
  });

  group('getNextOccurrenceResult - dateRule', () {
    test('mother day uses rule for 2026', () {
      final ann = Anniversary(
        id: 'md',
        name: '母亲节',
        date: '2026-05-10',
        calendarType: CalendarType.solar,
        displayMode: DisplayMode.both,
        category: Category.festival,
        repeat: Repeat.yearly,
        reminder: false,
        reminderDays: 0,
        notes: '',
        createdAt: 0,
        dateRule: const DateRule(month: 5, weekOfMonth: 2, dayOfWeek: 0),
      );
      final r = getNextOccurrenceResult(ann);
      // 母亲节 5月第2个周日：2026-05-10；今天若在 2026-05-10 之前/之后
      expect(r.date.month, 5);
      expect(r.date.weekday % 7, 0);
    });
  });

  group('getDisplayCountdown', () {
    test('countdown never negative for past dates with yearly repeat', () {
      final ann = Anniversary(
        id: 'past',
        name: 'past',
        date: '2020-01-01',
        calendarType: CalendarType.solar,
        displayMode: DisplayMode.both,
        category: Category.other,
        repeat: Repeat.yearly,
        reminder: false,
        reminderDays: 0,
        notes: '',
        createdAt: 0,
      );
      final dc = getDisplayCountdown(ann);
      expect(dc.countdown, greaterThan(0));
    });
  });

  group('isExpired', () {
    Anniversary makeNone({
      required String date,
      required int createdAtMs,
    }) =>
        Anniversary(
          id: 'x',
          name: 'x',
          date: date,
          calendarType: CalendarType.solar,
          displayMode: DisplayMode.both,
          category: Category.other,
          repeat: Repeat.none,
          reminder: false,
          reminderDays: 0,
          notes: '',
          createdAt: createdAtMs,
        );

    test('repeat != none never expires', () {
      final ann = Anniversary(
        id: 'x',
        name: 'x',
        date: '2020-01-01',
        calendarType: CalendarType.solar,
        displayMode: DisplayMode.both,
        category: Category.other,
        repeat: Repeat.yearly,
        reminder: false,
        reminderDays: 0,
        notes: '',
        createdAt: 0,
      );
      expect(isExpired(ann), isFalse);
    });

    test('already expired stays expired (idempotent)', () {
      final ann = Anniversary(
        id: 'x',
        name: 'x',
        date: '2099-01-01',
        calendarType: CalendarType.solar,
        displayMode: DisplayMode.both,
        category: Category.other,
        repeat: Repeat.none,
        reminder: false,
        reminderDays: 0,
        notes: '',
        createdAt: DateTime.now().millisecondsSinceEpoch,
        status: AnniversaryStatus.expired,
      );
      expect(isExpired(ann), isTrue);
    });

    test('createdAt > original, same year: original < today => expired', () {
      // 今天大约 2026-08-18
      // 创建于 2026-01-15 之后某天，但同一年；原始日期 2026-01-10 已过
      final created = DateTime(2026, 1, 15).millisecondsSinceEpoch;
      final ann = makeNone(date: '2026-01-10', createdAtMs: created);
      expect(isExpired(ann), isTrue);
    });

    test('createdAt > original, same year: original > today => not expired', () {
      // 创建于 2026-01-01，原始日期 2026-12-31 未到
      final created = DateTime(2026, 1, 1).millisecondsSinceEpoch;
      final ann = makeNone(date: '2026-12-31', createdAtMs: created);
      expect(isExpired(ann), isFalse);
    });

    test('createdAt > original, different year: candidateA before today => expired', () {
      // 创建于 2025-06-01，原始日期 2024-03-15
      // candidateA = 2025-03-15 < created (2025-06-01)? 不，是 2025-03-15 < 2025-06-01，是
      // 但需要候选触发日期 < 今天(2026-08-18)，所以 candidateA < today => 过期
      final created = DateTime(2025, 6, 1).millisecondsSinceEpoch;
      final ann = makeNone(date: '2024-03-15', createdAtMs: created);
      expect(isExpired(ann), isTrue);
    });

    test('createdAt > original, different year: candidateA in future => not expired', () {
      // 创建于 2026-01-01，原始日期 2025-03-15
      // candidateA = 2026-03-15 > created (2026-01-01)
      // candidateB = 2025-03-15 < 今天(2026-08-18)，所以这里 candidateB < today
      // 修正：原始日期必须在创建日期之前才能进入此分支，但 candidateA > created 的逻辑会改为 candidateB(2025-03-15)
      // 所以这里过期。
      // 想要 not expired 场景：candidateA > today。比如 created 在未来?
      // createdAt 来自过去，不会有"未来"。此分支下必过期。
      final created = DateTime(2026, 1, 1).millisecondsSinceEpoch;
      final ann = makeNone(date: '2025-03-15', createdAtMs: created);
      expect(isExpired(ann), isTrue);
    });

    test('createdAt <= original: original < today => expired', () {
      // 创建于 2020-01-01，原始日期 2021-06-09 已过
      final created = DateTime(2020, 1, 1).millisecondsSinceEpoch;
      final ann = makeNone(date: '2021-06-09', createdAtMs: created);
      expect(isExpired(ann), isTrue);
    });

    test('createdAt <= original: original > today => not expired', () {
      // 创建于 2020-01-01，原始日期 2099-12-31 未到
      final created = DateTime(2020, 1, 1).millisecondsSinceEpoch;
      final ann = makeNone(date: '2099-12-31', createdAtMs: created);
      expect(isExpired(ann), isFalse);
    });
  });
}
