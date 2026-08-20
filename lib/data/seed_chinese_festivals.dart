// 中国节日定义 —— 按月日存储，运行时计算实际日期
// 法定 / 传统 / 国际节日混合

import '../models/anniversary.dart';
import '../models/enums.dart';
import '../utils/date_calculator.dart';
import '../utils/lunar_helper.dart';

/// 节日类型
enum FestivalType { legal, traditional, international }

/// 节日可能属于的类型组合
enum FestivalTypes {
  legal,
  traditional,
  international,
  legalTraditional,
  traditionalInternational,
  all,
}

/// 农历节日定义（按月日存储）
class LunarFestivalDef {
  const LunarFestivalDef({
    required this.id,
    required this.name,
    required this.lunarMonth,
    required this.lunarDay,
    required this.festivalTypes,
    this.notes = '',
  });

  final String id;
  final String name;
  final int lunarMonth;   // 农历月 (1-12)
  final int lunarDay;     // 农历日 (1-30)
  final List<FestivalTypes> festivalTypes;
  final String notes;

  /// 转换为 Anniversary（使用指定年份计算阳历日期）
  Anniversary toAnniversary(int year) {
    final isoDate = lunarToSolarISO(year, lunarMonth, lunarDay);
    return _buildAnniversary(
      id: '$id-$year',
      name: name,
      date: isoDate,
      calendarType: CalendarType.lunar,
      notes: notes.isNotEmpty ? notes : _defaultNotes,
    );
  }

  String get _defaultNotes {
    if (lunarMonth == 1 && lunarDay == 1) return '农历正月初一';
    if (lunarMonth == 1 && lunarDay == 15) return '农历正月十五';
    if (lunarMonth == 5 && lunarDay == 5) return '农历五月初五';
    if (lunarMonth == 7 && lunarDay == 7) return '农历七月初七';
    if (lunarMonth == 8 && lunarDay == 15) return '农历八月十五';
    if (lunarMonth == 9 && lunarDay == 9) return '农历九月初九';
    if (lunarMonth == 12 && lunarDay == 8) return '农历腊月初八';
    return notes;
  }
}

/// 阳历节日定义（按月日存储）
class SolarFestivalDef {
  const SolarFestivalDef({
    required this.id,
    required this.name,
    required this.month,
    required this.day,
    required this.festivalTypes,
    this.notes = '',
    this.dateRule,
  });

  final String id;
  final String name;
  final int month;  // 阳历月 (1-12)
  final int day;    // 阳历日 (1-31)
  final List<FestivalTypes> festivalTypes;
  final String notes;
  final DateRule? dateRule;  // 用于"第N个星期X"类型的节日

  /// 转换为 Anniversary
  Anniversary toAnniversary(int year) {
    String isoDate;
    if (dateRule != null) {
      // 使用规则计算日期（如母亲节、父亲节）
      isoDate = _computeByRule(year, dateRule!);
    } else {
      isoDate = '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
    }
    return _buildAnniversary(
      id: '$id-$year',
      name: name,
      date: isoDate,
      calendarType: CalendarType.solar,
      notes: notes,
    );
  }

  String _computeByRule(int year, DateRule rule) {
    // 复用 date_calculator 中的 computeByMonthWeekDay 逻辑
    final firstOfMonth = DateTime(year, rule.month, 1);
    final firstDayOfWeek = firstOfMonth.weekday % 7;
    final firstOccur = 1 + ((rule.dayOfWeek - firstDayOfWeek + 7) % 7);

    int d;
    if (rule.weekOfMonth == -1) {
      final lastOfMonth = DateTime(year, rule.month + 1, 0);
      final lastDayOfWeek = lastOfMonth.weekday % 7;
      d = lastOfMonth.day - ((lastDayOfWeek - rule.dayOfWeek + 7) % 7);
    } else {
      d = firstOccur + 7 * (rule.weekOfMonth - 1);
    }
    return '${year.toString().padLeft(4, '0')}-${rule.month.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
  }
}

/// 节日纪念日包装类
class FestivalAnniversary {
  const FestivalAnniversary({
    required this.anniversary,
    required this.festivalTypes,
  });

  final Anniversary anniversary;
  final List<FestivalTypes> festivalTypes;
}

/// 稳定 createdAt 基准
final DateTime _stableBase = DateTime.utc(2024, 1, 1, 0, 0, 0);
int _stable(int offsetMs) => _stableBase.millisecondsSinceEpoch + offsetMs;

Anniversary _buildAnniversary({
  required String id,
  required String name,
  required String date,
  required CalendarType calendarType,
  String notes = '',
}) =>
    Anniversary(
      id: id,
      name: name,
      date: date,
      calendarType: calendarType,
      displayMode: DisplayMode.both,
      category: Category.festival,
      repeat: Repeat.yearly,
      reminder: false,
      reminderDays: 0,
      notes: notes,
      createdAt: _stable(0),
    );

// ===== 法定节假日（阳历）=====
const List<SolarFestivalDef> _legalSolarFestivals = [
  SolarFestivalDef(
    id: 'festival-legal-1',
    name: '元旦',
    month: 1,
    day: 1,
    festivalTypes: [FestivalTypes.legal],
    notes: '新年第一天',
  ),
  SolarFestivalDef(
    id: 'festival-legal-2',
    name: '劳动节',
    month: 5,
    day: 1,
    festivalTypes: [FestivalTypes.legal],
    notes: '国际劳动节',
  ),
  SolarFestivalDef(
    id: 'festival-legal-3',
    name: '国庆节',
    month: 10,
    day: 1,
    festivalTypes: [FestivalTypes.legal],
    notes: '中华人民共和国国庆',
  ),
];

// ===== 传统节日（农历）=====
const List<LunarFestivalDef> _traditionalFestivals = [
  LunarFestivalDef(
    id: 'festival-trad-1',
    name: '春节',
    lunarMonth: 1,
    lunarDay: 1,
    festivalTypes: [FestivalTypes.traditional, FestivalTypes.legal],
  ),
  LunarFestivalDef(
    id: 'festival-trad-2',
    name: '元宵节',
    lunarMonth: 1,
    lunarDay: 15,
    festivalTypes: [FestivalTypes.traditional],
  ),
  LunarFestivalDef(
    id: 'festival-trad-4',
    name: '端午节',
    lunarMonth: 5,
    lunarDay: 5,
    festivalTypes: [FestivalTypes.traditional, FestivalTypes.legal],
  ),
  LunarFestivalDef(
    id: 'festival-trad-5',
    name: '七夕节',
    lunarMonth: 7,
    lunarDay: 7,
    festivalTypes: [FestivalTypes.traditional],
    notes: '中国情人节',
  ),
  LunarFestivalDef(
    id: 'festival-trad-6',
    name: '中秋节',
    lunarMonth: 8,
    lunarDay: 15,
    festivalTypes: [FestivalTypes.traditional, FestivalTypes.legal],
  ),
  LunarFestivalDef(
    id: 'festival-trad-7',
    name: '重阳节',
    lunarMonth: 9,
    lunarDay: 9,
    festivalTypes: [FestivalTypes.traditional],
  ),
  LunarFestivalDef(
    id: 'festival-trad-8',
    name: '腊八节',
    lunarMonth: 12,
    lunarDay: 8,
    festivalTypes: [FestivalTypes.traditional],
  ),
  LunarFestivalDef(
    id: 'festival-trad-9',
    name: '除夕',
    lunarMonth: 12,
    lunarDay: 30,
    festivalTypes: [FestivalTypes.traditional],
  ),
];

// ===== 清明节（特殊：二十四节气，阳历但不固定日期）=====
// 清明节通常在4月4日-6日之间，这里简化为4月5日
const SolarFestivalDef _qingmingFestival = SolarFestivalDef(
  id: 'festival-trad-3',
  name: '清明节',
  month: 4,
  day: 5,
  festivalTypes: [FestivalTypes.traditional, FestivalTypes.legal],
  notes: '二十四节气之一',
);

// ===== 国际节日（阳历）=====
const List<SolarFestivalDef> _internationalFestivals = [
  SolarFestivalDef(
    id: 'festival-intl-1',
    name: '情人节',
    month: 2,
    day: 14,
    festivalTypes: [FestivalTypes.international],
    notes: "Valentine's Day",
  ),
  SolarFestivalDef(
    id: 'festival-intl-3',
    name: '母亲节',
    month: 5,
    day: 1,
    festivalTypes: [FestivalTypes.international],
    notes: '5月第2个周日',
    dateRule: DateRule(month: 5, weekOfMonth: 2, dayOfWeek: 0),
  ),
  SolarFestivalDef(
    id: 'festival-intl-4',
    name: '父亲节',
    month: 6,
    day: 1,
    festivalTypes: [FestivalTypes.international],
    notes: '6月第3个周日',
    dateRule: DateRule(month: 6, weekOfMonth: 3, dayOfWeek: 0),
  ),
  SolarFestivalDef(
    id: 'festival-intl-5',
    name: '万圣节',
    month: 10,
    day: 31,
    festivalTypes: [FestivalTypes.international],
    notes: 'Halloween',
  ),
  SolarFestivalDef(
    id: 'festival-intl-6',
    name: '感恩节',
    month: 11,
    day: 1,
    festivalTypes: [FestivalTypes.international],
    notes: '11月第4个周四',
    dateRule: DateRule(month: 11, weekOfMonth: 4, dayOfWeek: 4),
  ),
  SolarFestivalDef(
    id: 'festival-intl-7',
    name: '圣诞节',
    month: 12,
    day: 25,
    festivalTypes: [FestivalTypes.international],
    notes: 'Christmas',
  ),
];

/// 生成指定年份的所有节日 Anniversary 列表
List<FestivalAnniversary> generateFestivalsForYear(int year) {
  final result = <FestivalAnniversary>[];

  // 法定节日（阳历）
  for (final f in _legalSolarFestivals) {
    result.add(FestivalAnniversary(
      anniversary: f.toAnniversary(year),
      festivalTypes: f.festivalTypes,
    ));
  }

  // 传统节日（农历）
  for (final f in _traditionalFestivals) {
    result.add(FestivalAnniversary(
      anniversary: f.toAnniversary(year),
      festivalTypes: f.festivalTypes,
    ));
  }

  // 清明节（特殊）
  result.add(FestivalAnniversary(
    anniversary: _qingmingFestival.toAnniversary(year),
    festivalTypes: _qingmingFestival.festivalTypes,
  ));

  // 国际节日（阳历）
  for (final f in _internationalFestivals) {
    result.add(FestivalAnniversary(
      anniversary: f.toAnniversary(year),
      festivalTypes: f.festivalTypes,
    ));
  }

  return result;
}

/// 获取当前年份的所有节日（供筛选使用）
List<FestivalAnniversary> get kSeedChineseFestivals => generateFestivalsForYear(DateTime.now().year);

/// 生成节日列表（带 nextDate）
/// 对于已过的节日，会查找并使用明年的节日数据
List<FestivalItem> generateFestivalItems(int year) {
  final todayStr = toISODate(today());
  final festivals = generateFestivalsForYear(year);
  final nextYearFestivals = generateFestivalsForYear(year + 1);
  final seen = <String>{};
  final result = <FestivalItem>[];

  for (final f in festivals) {
    if (seen.contains(f.anniversary.name)) continue;
    seen.add(f.anniversary.name);

    String id = f.anniversary.id;
    String originalDate = f.anniversary.date;
    String nextDate = getNextOccurrenceISO(f.anniversary);
    CalendarType calendarType = f.anniversary.calendarType;

    // 如果今年日期已过，查找明年对应的节日
    if (nextDate.compareTo(todayStr) < 0) {
      final fNext = nextYearFestivals.firstWhere(
        (nf) => nf.anniversary.name == f.anniversary.name,
        orElse: () => f,
      );
      id = fNext.anniversary.id;
      originalDate = fNext.anniversary.date;
      nextDate = getNextOccurrenceISO(fNext.anniversary);
      calendarType = fNext.anniversary.calendarType;
    } else if (originalDate != nextDate && nextDate.compareTo(todayStr) >= 0) {
      // 如果 originalDate 和 nextDate 不一致，且 nextDate 还未到，更新 originalDate
      originalDate = nextDate;
    }

    result.add(FestivalItem(
      id: id,
      name: f.anniversary.name,
      originalDate: originalDate,
      nextDate: nextDate,
      festivalTypes: f.festivalTypes.map((e) => e.name).join(','),
      calendarType: calendarType,
    ));
  }
  return result;
}

/// 检查是否需要刷新节日数据（新的一年）
Future<void> refreshFestivalsIfNeeded(
  List<FestivalItem> Function() loadFestivals,
  Future<void> Function(List<FestivalItem>) saveFestivals,
  int Function() loadFestivalsVersion,
  Future<void> Function(int) saveFestivalsVersion,
) async {
  final currentYear = DateTime.now().year;
  final storedYear = loadFestivalsVersion();
  if (storedYear != currentYear) {
    final items = generateFestivalItems(currentYear);
    await saveFestivals(items);
    await saveFestivalsVersion(currentYear);
  }
}

/// 节日筛选枚举
enum FestivalFilter { all, legal, traditional, international }
