// 农历工具测试
//
// 测试用例来源：
// - Chinese Fortune Calendar 公开整理 (https://www.chinesefortunecalendar.com/TDB/NewYearDays.asp)
// - 香港天文台 HKO 历法对照表

import 'package:flutter_test/flutter_test.dart';
import 'package:time_memory/models/enums.dart';
import 'package:time_memory/utils/lunar_helper.dart';

void main() {
  group('lunar_helper', () {
    test('parseISODate / toISODate roundtrip', () {
      final d = DateTime(2026, 5, 10);
      final iso = toISODate(d);
      expect(iso, '2026-05-10');
      final back = parseISODate(iso);
      expect(back.year, 2026);
      expect(back.month, 5);
      expect(back.day, 10);
    });

    test('solarToLunarShort returns formatted lunar', () {
      final s = solarToLunarShort('2026-02-17');
      expect(s, startsWith('农历'));
      expect(s, contains('月'));
    });

    test('solarToLunarDisplay includes 年/月/日', () {
      final s = solarToLunarDisplay('2026-02-17');
      expect(s, contains('年'));
      expect(s, contains('月'));
    });

    test('lunarToSolarISO roundtrip is stable for non-leap month', () {
      final iso = lunarToSolarISO(2026, 5, 5);
      expect(iso, isNotEmpty);
      final lm = getLunarMonthDay(iso);
      expect(lm.month == 5 || lm.month == -5, isTrue);
      expect(lm.day, 5);
    });

    test('known date: 2024-02-10 is lunar 2024-01-01 (春节)', () {
      final lm = getLunarMonthDay('2024-02-10');
      expect(lm.month, 1);
      expect(lm.day, 1);
    });

    test('solarToLunarDisplay for 2026-02-17 (春节) is 丙午年', () {
      final s = solarToLunarDisplay('2026-02-17');
      expect(s, contains('丙午'));
    });

    test('getLunarInfo returns expected fields', () {
      final info = getLunarInfo(DateTime(2026, 2, 17));
      expect(info.year, 2026);
      expect(info.month, 1);
      expect(info.day, 1);
      expect(info.isLeapMonth, isFalse);
      expect(info.monthName, contains('正月'));
    });

    test('formatDateDisplay solar vs lunar', () {
      final solar = formatDateDisplay('2026-02-17', CalendarType.solar);
      expect(solar, '2026年2月17日');
      final lunar = formatDateDisplay('2026-02-17', CalendarType.lunar);
      expect(lunar, startsWith('农历'));
    });

    test('formatDateFull includes both solar and lunar', () {
      final s = formatDateFull('2026-02-17');
      expect(s, contains('2026年'));
      expect(s, contains('丙午'));
    });

    // 春节基准日测试（基于权威 chinesefortunecalendar 数据）
    group('春节点基准（1900-2050）', () {
      final cases = <String, String>{
        '1900-01-31': 'lunar 1900 春节',
        '2000-02-05': 'lunar 2000 春节',
        '2024-02-10': 'lunar 2024 春节',
        '2025-01-29': 'lunar 2025 春节',
        '2026-02-17': 'lunar 2026 春节',
        '2027-02-06': 'lunar 2027 春节',
        '2033-01-31': 'lunar 2033 春节',
        '2038-02-04': 'lunar 2038 春节',
        '2050-01-23': 'lunar 2050 春节',
      };
      cases.forEach((iso, _) {
        test('$iso 是正月初一', () {
          final lm = getLunarMonthDay(iso);
          expect(lm.month, 1);
          expect(lm.day, 1);
        });
      });
    });

    // 闰月测试（2020 闰4月，与数据表一致）
    test('lunarToSolarISO handles 2020 leap 4 month', () {
      // 2020 闰四月，2020-05-23 = 闰四月初一 (per HKO data)
      final solar = lunarToSolarISO(2020, -4, 1);
      expect(solar, '2020-05-23');
    });

    test('lunarToSolarISO handles 2020 month after leap', () {
      // 2020 年 5月（闰四月之后），应该是 2020-06-21 (per HKO data)
      final solar = lunarToSolarISO(2020, 5, 1);
      expect(solar, '2020-06-21');
    });

    test('Solar.lunar round-trips for 2020 leap 4', () {
      // 2020 solar 5/23 → lunar 2020/-4/1
      final lm = getLunarMonthDay('2020-05-23');
      expect(lm.month, -4);
      expect(lm.day, 1);
    });

    test('Solar/lunar roundtrip preserves info for non-leap dates', () {
      // round-trip: solar → lunar → solar
      const orig = '2026-08-15';
      final lm = getLunarMonthDay(orig);
      final back = lunarToSolarISO(2026, lm.month, lm.day);
      expect(back, orig);
    });

    test('dayInChinese handles 10/20/30', () {
      // 农历 初十 / 二十 / 三十
      final l10 = Lunar.fromYmd(2026, 1, 10);
      expect(l10.dayInChinese, '初十');
      final l20 = Lunar.fromYmd(2026, 1, 20);
      expect(l20.dayInChinese, '二十');
      final l30 = Lunar.fromYmd(2026, 1, 30);
      expect(l30.dayInChinese, '三十');
    });

    test('monthInChinese for normal vs leap', () {
      final lnormal = Lunar.fromYmd(2026, 5, 1);
      expect(lnormal.monthInChinese, '五月');
      expect(lnormal.isLeap, isFalse);
      final lleap = Lunar.fromYmd(2025, -6, 1);
      expect(lleap.isLeap, isTrue);
    });
  });
}
