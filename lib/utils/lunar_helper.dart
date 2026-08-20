// 自包含的农历转换实现 —— 替代 package:lunar
//
// 算法说明：
// 1) 维护一个 1900-2100 年的「农历信息」表，编码方式如下（以 0x04bd8 为例）：
//    - bits 19-16：闰月大/小月标记（1=大月30天, 0=小月29天）。仅当有闰月时有意义。
//    - bits 15-4 ：12 个常规月大小月标记（bit 15=1月, bit 14=2月, ..., bit 4=12月）
//    - bits 3-0  ：闰月月份（0=无闰月；否则为 1-12）
// 2) 阳历→农历：根据 1900-01-31（=农历 1900-01-01）作为基准，用位编码表逐年逐月推进
// 3) 农历→阳历：根据基准日期 + 累计天数定位阳历日
//
// 数据来源：chinese-days / lunar-typescript 公开数据表（1900-2100）

import '../models/enums.dart';

/// 农历 1900-2100 年每月大小月 & 闰月信息
const List<int> _lunarInfo = [
  0x04bd8, 0x04ae0, 0x0a570, 0x054d5, 0x0d260, 0x0d950, 0x16554, 0x056a0, 0x09ad0, 0x055d2, // 1900-1909
  0x04ae0, 0x0a5b6, 0x0a4d0, 0x0d250, 0x1d255, 0x0b540, 0x0d6a0, 0x0ada2, 0x095b0, 0x14977, // 1910-1919
  0x04970, 0x0a4b0, 0x0b4b5, 0x06a50, 0x06d40, 0x1ab54, 0x02b60, 0x09570, 0x052f2, 0x04970, // 1920-1929
  0x06566, 0x0d4a0, 0x0ea50, 0x06e95, 0x05ad0, 0x02b60, 0x186e3, 0x092e0, 0x1c8d7, 0x0c950, // 1930-1939
  0x0d4a0, 0x1d8a6, 0x0b550, 0x056a0, 0x1a5b4, 0x025d0, 0x092d0, 0x0d2b2, 0x0a950, 0x0b557, // 1940-1949
  0x06ca0, 0x0b550, 0x15355, 0x04da0, 0x0a5b0, 0x14573, 0x052b0, 0x0a9a8, 0x0e950, 0x06aa0, // 1950-1959
  0x0aea6, 0x0ab50, 0x04b60, 0x0aae4, 0x0a570, 0x05260, 0x0f263, 0x0d950, 0x05b57, 0x056a0, // 1960-1969
  0x096d0, 0x04dd5, 0x04ad0, 0x0a4d0, 0x0d4d4, 0x0d250, 0x0d558, 0x0b540, 0x0b6a0, 0x195a6, // 1970-1979
  0x095b0, 0x049b0, 0x0a974, 0x0a4b0, 0x0b27a, 0x06a50, 0x06d40, 0x0af46, 0x0ab60, 0x09570, // 1980-1989
  0x04af5, 0x04970, 0x064b0, 0x074a3, 0x0ea50, 0x06b58, 0x055c0, 0x0ab60, 0x096d5, 0x092e0, // 1990-1999
  0x0c960, 0x0d954, 0x0d4a0, 0x0da50, 0x07552, 0x056a0, 0x0abb7, 0x025d0, 0x092d0, 0x0cab5, // 2000-2009
  0x0a950, 0x0b4a0, 0x0baa4, 0x0ad50, 0x055d9, 0x04ba0, 0x0a5b0, 0x15176, 0x052b0, 0x0a930, // 2010-2019
  0x07954, 0x06aa0, 0x0ad50, 0x05b52, 0x04b60, 0x0a6e6, 0x0a4e0, 0x0d260, 0x0ea65, 0x0d530, // 2020-2029
  0x05aa0, 0x076a3, 0x096d0, 0x04afb, 0x04ad0, 0x0a4d0, 0x1d0b6, 0x0d250, 0x0d520, 0x0dd45, // 2030-2039
  0x0b5a0, 0x056d0, 0x055b2, 0x049b0, 0x0a577, 0x0a4b0, 0x0aa50, 0x1b255, 0x06d20, 0x0ada0, // 2040-2049
  0x14b63, 0x09370, 0x049f8, 0x04970, 0x064b0, 0x168a6, 0x0ea50, 0x06b20, 0x1a6c4, 0x0aae0, // 2050-2059
  0x0a2e0, 0x0d2e3, 0x0c960, 0x0d557, 0x0d4a0, 0x0da50, 0x05d55, 0x056a0, 0x0a6d0, 0x055d4, // 2060-2069
  0x052d0, 0x0a9b8, 0x0a950, 0x0b4a0, 0x0b6a6, 0x0ad50, 0x055a0, 0x0aba4, 0x0a5b0, 0x052b0, // 2070-2079
  0x0b273, 0x06930, 0x07337, 0x06aa0, 0x0ad50, 0x14b55, 0x04b60, 0x0a570, 0x054e4, 0x0d160, // 2080-2089
  0x0e968, 0x0d520, 0x0daa0, 0x16aa6, 0x056d0, 0x04ae0, 0x0a9d4, 0x0a2d0, 0x0d150, 0x0f252, // 2090-2099
  0x0d520, // 2100
];

const int _lunarStartYear = 1900;

/// 获取某个农历年的闰月月份（0 表示无闰月）
int leapMonthOf(int year) => _lunarInfo[year - _lunarStartYear] & 0xf;

/// 获取闰月大/小月标记
bool _isLeapBig(int year) =>
    ((_lunarInfo[year - _lunarStartYear] >> 16) & 0x1) == 1;

/// 获取某个月（1-12）的大/小月标记
bool _monthBig(int year, int month) =>
    ((_lunarInfo[year - _lunarStartYear] >> (16 - month)) & 0x1) == 1;

int _daysOfMonth(int year, int month) =>
    _monthBig(year, month) ? 30 : 29;

int _daysOfLeapMonth(int year) => _isLeapBig(year) ? 30 : 29;

/// 获取某农历年某月(1-12)的天数(29 或 30)
int daysOfLunarMonth(int year, int month) => _daysOfMonth(year, month);

/// 获取某农历年闰月天数(29 或 30)
int daysOfLunarLeapMonth(int year) => _daysOfLeapMonth(year);

/// 计算某农历年的总天数（包括闰月）
int _daysOfYear(int year) {
  var sum = 348; // 12 * 29
  for (var i = 0x8000; i > 0x8; i >>= 1) {
    if ((_lunarInfo[year - _lunarStartYear] & i) != 0) sum++;
  }
  if (leapMonthOf(year) != 0) sum += _daysOfLeapMonth(year);
  return sum;
}

/// 已知基准日：公历 1900-01-31 = 农历 1900-01-01
final DateTime _baseSolar = DateTime(1900, 1, 31);

class Solar {
  Solar._(this.year, this.month, this.day)
      : _dt = DateTime(year, month, day);

  factory Solar.fromYmd(int y, int m, int d) => Solar._(y, m, d);
  factory Solar.fromDate(DateTime d) => Solar._(d.year, d.month, d.day);

  final int year;
  final int month;
  final int day;
  final DateTime _dt;

  Lunar get lunar {
    if (year < 1900 || year > 2100) {
      throw RangeError('Lunar table only supports 1900-2100 (got $year)');
    }
    var offset = _dt.difference(_baseSolar).inDays;

    // 1. 累加农历年天数定位年份
    var lunarYear = _lunarStartYear;
    var yearDays = 0;
    while (lunarYear < 2100 && offset >= (yearDays = _daysOfYear(lunarYear))) {
      offset -= yearDays;
      lunarYear++;
    }

    // 2. 在该农历年内按月推进
    final leap = leapMonthOf(lunarYear);
    var month = 1;
    var monthDays = 0;
    while (month <= 12) {
      // 闰月插在 month=leap 之后（即 month=leap+1 时插入）
      if (leap > 0 && month == leap + 1) {
        monthDays = _daysOfLeapMonth(lunarYear);
        if (offset < monthDays) {
          return Lunar(year: lunarYear, month: -leap, day: offset + 1);
        }
        offset -= monthDays;
        // 注意：month 不递增——闰月插在原月和下月之间
      }
      monthDays = _daysOfMonth(lunarYear, month);
      if (offset < monthDays) {
        return Lunar(year: lunarYear, month: month, day: offset + 1);
      }
      offset -= monthDays;
      month++;
    }
    throw StateError('Unreachable: solar=$_dt');
  }
}

class Lunar {
  Lunar({required this.year, required this.month, required this.day});

  final int year;

  /// 1-12；负数表示闰月
  final int month;

  final int day;

  bool get isLeap => month < 0;

  String get yearInGanZhi {
    // 农历 1900 = 庚子（stem=6, branch=0）
    final offset = year - 1900;
    final stemIdx = ((offset + 6) % 10 + 10) % 10;
    final branchIdx = ((offset + 0) % 12 + 12) % 12;
    return '${_heavenlyStems[stemIdx]}${_earthlyBranches[branchIdx]}';
  }

  String get monthInChinese {
    final m = month.abs();
    if (m < 1 || m > 12) return '';
    return '${_monthChinese[m - 1]}月';
  }

  String get dayInChinese {
    if (day == 10) return '初十';
    if (day == 20) return '二十';
    if (day == 30) return '三十';
    if (day < 1 || day > 30) return '';
    final tens = (day ~/ 10).clamp(0, 3);
    final ones = day % 10;
    return '${_dayPrefix[tens]}${_digits[ones]}';
  }

  Solar get solar {
    if (year < 1900 || year > 2100) {
      throw RangeError('Lunar table only supports 1900-2100 (got $year)');
    }
    // 累加前一年的农历总天数
    var days = 0;
    for (var y = _lunarStartYear; y < year; y++) {
      days += _daysOfYear(y);
    }
    // 在目标年内累加到目标月前一天的偏移
    // 月份顺序（带闰月）：1月, 2月, ..., leap月, (leap+1)月, ..., 12月
    final leap = leapMonthOf(year);
    if (month.isNegative) {
      // 目标是闰月 month.abs()；需把前面所有常规月（含原月）全部计入
      for (var m = 1; m <= month.abs(); m++) {
        days += _daysOfMonth(year, m);
      }
    } else {
      // 目标是正常月 N
      for (var m = 1; m < month; m++) {
        days += _daysOfMonth(year, m);
        // 闰月若在 m 之后（即 m == leap），且目标月在闰月之后（month > leap+1 不算，这里 m==leap → 目标月至少 leap+1），需算上
        if (leap > 0 && m == leap && month > leap) {
          days += _daysOfLeapMonth(year);
        }
      }
    }
    return _toSolar(_baseSolar.add(Duration(days: days + day - 1)));
  }

  static Lunar fromDate(DateTime d) => Solar.fromDate(d).lunar;
  static Lunar fromYmd(int y, int m, int d) => Lunar(year: y, month: m, day: d);
}

Solar _toSolar(DateTime d) => Solar.fromYmd(d.year, d.month, d.day);

const _heavenlyStems = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
const _earthlyBranches = [
  '子', '丑', '寅', '卯', '辰', '巳',
  '午', '未', '申', '酉', '戌', '亥',
];
const _monthChinese = [
  '正', '二', '三', '四', '五', '六',
  '七', '八', '九', '十', '冬', '腊',
];
const _dayPrefix = ['初', '十', '廿', '三'];
const _digits = ['〇', '一', '二', '三', '四', '五', '六', '七', '八', '九'];

// ============================================================
// 顶层 helper API（与原 src/lib/lunar.ts 同名）
// ============================================================

/// 格式化为 YYYY-MM-DD
String toISODate(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

/// 解析 YYYY-MM-DD 为 DateTime（本地时区，午夜）
DateTime parseISODate(String iso) {
  final parts = iso.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// 阳历日期 → 农历中文显示，如 "丙午年 七月廿七"
String solarToLunarDisplay(String iso) {
  final parts = iso.split('-');
  final solar = Solar.fromYmd(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
  final lunar = solar.lunar;
  final gz = lunar.yearInGanZhi;
  final rawMonth = lunar.month;
  final isLeap = rawMonth < 0;
  final m = rawMonth.abs();
  final monthName = (m >= 1 && m <= 12) ? _monthChinese[m - 1] : '';
  final leap = isLeap ? '闰' : '';
  return '$gz年 $leap$monthName月${lunar.dayInChinese}';
}

/// 阳历日期 → 简短农历显示，如 "农历五月初五"
String solarToLunarShort(String iso) {
  final parts = iso.split('-');
  final solar = Solar.fromYmd(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
  final lunar = solar.lunar;
  final m = lunar.month.abs();
  final monthName = (m >= 1 && m <= 12) ? _monthChinese[m - 1] : '';
  final leap = lunar.isLeap ? '闰' : '';
  return '农历$leap$monthName月${lunar.dayInChinese}';
}

/// 获取农历的月、日数字（用于按年重复计算）
///
/// 返回的 month 为负数表示闰月
({int month, int day}) getLunarMonthDay(String iso) {
  final solar = Solar.fromYmd(
    int.parse(iso.split('-')[0]),
    int.parse(iso.split('-')[1]),
    int.parse(iso.split('-')[2]),
  );
  final lunar = solar.lunar;
  return (month: lunar.month, day: lunar.day);
}

/// 农历年月日 → 阳历 ISO 日期
String lunarToSolarISO(int lunarYear, int lunarMonth, int lunarDay) {
  final solar = Lunar.fromYmd(lunarYear, lunarMonth, lunarDay).solar;
  return toISODate(DateTime(solar.year, solar.month, solar.day));
}

/// 根据历法类型格式化日期显示
String formatDateDisplay(String iso, CalendarType calendarType) {
  if (calendarType == CalendarType.lunar) {
    return solarToLunarShort(iso);
  }
  final parts = iso.split('-');
  return '${parts[0]}年${int.parse(parts[1])}月${int.parse(parts[2])}日';
}

/// 完整日期显示（带农历），如 "2026年9月8日 · 丙午年七月廿七"
String formatDateFull(String iso) {
  final parts = iso.split('-');
  final solar = '${parts[0]}年${int.parse(parts[1])}月${int.parse(parts[2])}日';
  final lunar = solarToLunarDisplay(iso);
  return '$solar · $lunar';
}

/// 获取阳历日期对应的农历日中文名，如 "廿七"
String getLunarDayName(DateTime date) => Solar.fromDate(date).lunar.dayInChinese;

/// 获取阳历日期对应的农历月中文名，如 "七月" 或 "闰五月"
String getLunarMonthName(DateTime date) {
  final lunar = Solar.fromDate(date).lunar;
  final m = lunar.month.abs();
  if (m < 1 || m > 12) return '';
  final name = '${_monthChinese[m - 1]}月';
  return lunar.isLeap ? '闰$name' : name;
}

class LunarInfo {
  const LunarInfo({
    required this.year,
    required this.month,
    required this.day,
    required this.monthName,
    required this.dayName,
    required this.isLeapMonth,
  });

  final int year;
  final int month;
  final int day;
  final String monthName;
  final String dayName;
  final bool isLeapMonth;
}

/// 获取指定阳历日期对应的农历年月日信息
LunarInfo getLunarInfo(DateTime date) {
  final lunar = Solar.fromDate(date).lunar;
  final m = lunar.month.abs();
  final monthName = (m >= 1 && m <= 12)
      ? (lunar.isLeap ? '闰${_monthChinese[m - 1]}月' : '${_monthChinese[m - 1]}月')
      : '';
  return LunarInfo(
    year: lunar.year,
    month: m,
    day: lunar.day,
    monthName: monthName,
    dayName: lunar.dayInChinese,
    isLeapMonth: lunar.isLeap,
  );
}