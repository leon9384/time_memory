// 日期计算工具 —— 倒计时、总天数、下次纪念日
// 完整复刻原 src/lib/date.ts

import '../models/anniversary.dart';
import '../models/enums.dart';
import 'lunar_helper.dart';

/// 按「X月第N个星期X」计算具体阳历日期
/// - month: 1-12
/// - weekOfMonth: 1-5（-1 表示最后一个）
/// - dayOfWeek: 0-6（0=周日）
DateTime computeByMonthWeekDay(int year, int month, int weekOfMonth, int dayOfWeek) {
  final firstOfMonth = DateTime(year, month, 1);
  final firstDayOfWeek = firstOfMonth.weekday % 7; // Sun=0
  final firstOccur = 1 + ((dayOfWeek - firstDayOfWeek + 7) % 7);

  if (weekOfMonth == -1) {
    final lastOfMonth = DateTime(year, month + 1, 0);
    final lastDayOfWeek = lastOfMonth.weekday % 7;
    final lastOccur = lastOfMonth.day - ((lastDayOfWeek - dayOfWeek + 7) % 7);
    return DateTime(year, month, lastOccur);
  }

  return DateTime(year, month, firstOccur + 7 * (weekOfMonth - 1));
}

/// 下次纪念日计算结果（带跨月降级标记）
class AnniversaryNextResult {
  const AnniversaryNextResult({
    required this.date,
    required this.crossMonthClamped,
    required this.originalDay,
  });

  final DateTime date;

  /// solar + monthly 时，若原始日 > 目标月 dim，是否发生"提前一天"
  final bool crossMonthClamped;

  /// 原始纪念日中的"日"（1-31），用于提示
  final int originalDay;
}

/// 获取今天（去掉时分秒）
DateTime today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

/// 两个日期相差的天数（b - a，向下取整，忽略时分秒）
int daysBetween(DateTime a, DateTime b) {
  final a0 = DateTime(a.year, a.month, a.day);
  final b0 = DateTime(b.year, b.month, b.day);
  return (b0.difference(a0).inHours / 24).floor();
}

/// 总天数：从原始纪念日到今天（最小为 0）
int getTotalDays(Anniversary ann) {
  final start = parseISODate(ann.date);
  final t = today();
  final diff = daysBetween(start, t);
  return diff < 0 ? 0 : diff;
}

/// 计算下次纪念日（>= 今天）的完整结果
AnniversaryNextResult getNextOccurrenceResult(Anniversary ann) {
  final start = parseISODate(ann.date);
  final t = today();
  final originalDay = start.day;

  // 规则化日期（内置节日专用）
  if (ann.dateRule != null) {
    final rule = ann.dateRule!;
    for (var y = t.year; y <= t.year + 1; y++) {
      final candidate = computeByMonthWeekDay(
          y, rule.month, rule.weekOfMonth, rule.dayOfWeek);
      if (!candidate.isBefore(t)) {
        return AnniversaryNextResult(
          date: candidate,
          crossMonthClamped: false,
          originalDay: candidate.day,
        );
      }
    }
  }

  if (ann.calendarType == CalendarType.solar) {
    final day = start.day;
    final month = start.month;

    if (ann.repeat == Repeat.yearly) {
      for (var y = t.year; y <= t.year + 1; y++) {
        final candidate = DateTime(y, month, day);
        if (!candidate.isBefore(t)) {
          return AnniversaryNextResult(
            date: candidate,
            crossMonthClamped: false,
            originalDay: originalDay,
          );
        }
      }
      final fallback = DateTime(t.year + 1, month, day);
      return AnniversaryNextResult(
        date: fallback,
        crossMonthClamped: false,
        originalDay: originalDay,
      );
    } else if (ann.repeat == Repeat.monthly) {
      for (var offset = 0; offset <= 2; offset++) {
        final base = DateTime(t.year, t.month + offset, 1);
        final nextMonthFirst = DateTime(base.year, base.month + 1, 1);
        final dim = nextMonthFirst.subtract(const Duration(days: 1)).day;
        final d = day < dim ? day : dim;
        final candidate = DateTime(base.year, base.month, d);
        if (!candidate.isBefore(t)) {
          return AnniversaryNextResult(
            date: candidate,
            crossMonthClamped: day > dim,
            originalDay: day,
          );
        }
      }
      final next = DateTime(t.year, t.month + 2, 1);
      final dim = DateTime(next.year, next.month + 1, 0).day;
      final d = day < dim ? day : dim;
      return AnniversaryNextResult(
        date: DateTime(next.year, next.month, d),
        crossMonthClamped: day > dim,
        originalDay: day,
      );
    } else {
      if (!start.isBefore(t)) {
        return AnniversaryNextResult(
          date: start,
          crossMonthClamped: false,
          originalDay: day,
        );
      }
      final next = DateTime(t.year + 1, month, day);
      return AnniversaryNextResult(
        date: next,
        crossMonthClamped: false,
        originalDay: day,
      );
    }
  }

  // 不重复
  if (ann.repeat == Repeat.none) {
    if (ann.calendarType == CalendarType.lunar) {
      final lm = getLunarMonthDay(ann.date);
      // 尝试今年
      try {
        final isoThisYear = lunarToSolarISO(t.year, lm.month, lm.day);
        final candidateThisYear = parseISODate(isoThisYear);
        if (!candidateThisYear.isBefore(t)) {
          return AnniversaryNextResult(
            date: candidateThisYear,
            crossMonthClamped: false,
            originalDay: lm.day,
          );
        }
      } catch (_) {
        // 闰月或无效，跳过
      }
      // 尝试明年
      try {
        final isoNextYear = lunarToSolarISO(t.year + 1, lm.month, lm.day);
        final candidateNextYear = parseISODate(isoNextYear);
        return AnniversaryNextResult(
          date: candidateNextYear,
          crossMonthClamped: false,
          originalDay: lm.day,
        );
      } catch (_) {
        return AnniversaryNextResult(
          date: start,
          crossMonthClamped: false,
          originalDay: lm.day,
        );
      }
    } else {
      final day = start.day;
      final month = start.month;
      final thisYear = DateTime(t.year, month, day);
      if (!thisYear.isBefore(t)) {
        return AnniversaryNextResult(
          date: thisYear,
          crossMonthClamped: false,
          originalDay: day,
        );
      }
      final nextYear = DateTime(t.year + 1, month, day);
      return AnniversaryNextResult(
        date: nextYear,
        crossMonthClamped: false,
        originalDay: day,
      );
    }
  }

  // 农历
  final lm = getLunarMonthDay(ann.date);

  if (ann.repeat == Repeat.yearly) {
    for (var y = t.year; y <= t.year + 1; y++) {
      try {
        final iso = lunarToSolarISO(y, lm.month, lm.day);
        final candidate = parseISODate(iso);
        if (!candidate.isBefore(t)) {
          return AnniversaryNextResult(
            date: candidate,
            crossMonthClamped: false,
            originalDay: lm.day,
          );
        }
      } catch (_) {
        continue;
      }
    }
    return AnniversaryNextResult(
      date: start,
      crossMonthClamped: false,
      originalDay: lm.day,
    );
  }

  // 农历每月：从今天起遍历接下来 24 个农历月
  for (var offset = 0; offset <= 24; offset++) {
    final baseSolarYear = t.year;
    final baseSolarMonthIdx = t.month - 1 + offset;
    final tryYear = baseSolarYear + (baseSolarMonthIdx ~/ 12);
    final tryMonth = ((baseSolarMonthIdx % 12) + 12) % 12;
    for (var dayOffset = 0; dayOffset <= 30; dayOffset++) {
      for (final sign in [1, -1]) {
        final probe = DateTime(tryYear, tryMonth, 15 + sign * dayOffset);
        if (probe.isBefore(t)) continue;
        final probeISO = toISODate(probe);
        final probeLunar = getLunarMonthDay(probeISO);
        if (probeLunar.month == lm.month && probeLunar.day == lm.day) {
          return AnniversaryNextResult(
            date: probe,
            crossMonthClamped: false,
            originalDay: lm.day,
          );
        }
      }
    }
  }
  return AnniversaryNextResult(
    date: start,
    crossMonthClamped: false,
    originalDay: lm.day,
  );
}

/// 计算下次纪念日日期（兼容旧调用）
DateTime getNextOccurrence(Anniversary ann) =>
    getNextOccurrenceResult(ann).date;

/// 倒计时：今天到下次纪念日的天数（最小为 0）
int getCountdown(Anniversary ann) {
  final next = getNextOccurrence(ann);
  final diff = daysBetween(today(), next);
  return diff < 0 ? 0 : diff;
}

/// 下次纪念日的 ISO 日期
String getNextOccurrenceISO(Anniversary ann) => toISODate(getNextOccurrence(ann));

/// 判断下次纪念日是否在本月
bool isNextThisMonth(Anniversary ann) {
  final next = getNextOccurrence(ann);
  final t = today();
  return next.year == t.year && next.month == t.month;
}

/// 已过次数（按年重复，从开始年到今年的次数）
int getTimesPassed(Anniversary ann) {
  final start = parseISODate(ann.date);
  final t = today();
  if (start.isAfter(t)) return 0;
  if (ann.repeat == Repeat.yearly) {
    final v = t.year - start.year;
    return v < 0 ? 0 : v;
  }
  // monthly
  final v = (t.year - start.year) * 12 + (t.month - start.month);
  return v < 0 ? 0 : v;
}

/// 判断纪念日今天是否到达（即倒计时为0）
bool isTodayArrival(Anniversary ann) => getCountdown(ann) == 0;

/// 判断「不重复」纪念日是否已过期（应标记为 expired）
///
/// 规则：
/// - 仅对 `repeat == Repeat.none` 生效
/// - 已标记为 expired 的纪念日保持幂等返回 true
/// - 当前日期严格大于下一次应触发日期即视为过期
bool isExpired(Anniversary ann) {
  if (ann.status == AnniversaryStatus.expired) return true;
  if (ann.repeat != Repeat.none) return false;

  final original = parseISODate(ann.date);
  final created = DateTime.fromMillisecondsSinceEpoch(ann.createdAt);
  final t = today();

  if (created.isAfter(original)) {
    if (created.year == original.year) {
      // 同一年：下次触发即原始日期本身
      return original.isBefore(t);
    }
    // 跨年：先取 created.year + (original.month, original.day)
    var candidate = DateTime(created.year, original.month, original.day);
    if (candidate.isAfter(created)) {
      // candidate 已过，取前一年
      candidate = DateTime(created.year - 1, original.month, original.day);
    }
    return candidate.isBefore(t);
  }

  // created <= original：直接看原始日期
  return original.isBefore(t);
}

/// 展示用倒计时结果
class DisplayCountdown {
  const DisplayCountdown({required this.countdown, required this.displayDate});
  final int countdown;
  final DateTime displayDate;
}

/// 计算"展示用倒计时"：yearly/monthly 过期后显示下一年/月的倒计时
DisplayCountdown getDisplayCountdown(Anniversary ann) {
  final now = today();
  final countdown = getCountdown(ann);

  if (countdown > 0) {
    return DisplayCountdown(
      countdown: countdown,
      displayDate: getNextOccurrence(ann),
    );
  }

  if (ann.repeat == Repeat.yearly) {
    final nextYear = now.year + 1;
    DateTime nextDate;
    if (ann.dateRule != null) {
      final rule = ann.dateRule!;
      nextDate = computeByMonthWeekDay(
          nextYear, rule.month, rule.weekOfMonth, rule.dayOfWeek);
    } else if (ann.calendarType == CalendarType.lunar) {
      final lm = getLunarMonthDay(ann.date);
      final iso = lunarToSolarISO(nextYear, lm.month, lm.day);
      nextDate = parseISODate(iso);
    } else {
      final start = parseISODate(ann.date);
      nextDate = DateTime(nextYear, start.month, start.day);
    }
    return DisplayCountdown(
      countdown: daysBetween(now, nextDate),
      displayDate: nextDate,
    );
  }

  if (ann.repeat == Repeat.monthly) {
    final start = parseISODate(ann.date);
    final day = start.day;
    var year = now.year;
    var month = now.month + 1;
    if (month > 12) {
      month = 1;
      year += 1;
    }
    final dim = DateTime(year, month + 1, 0).day;
    final d = day < dim ? day : dim;
    final nextDate = DateTime(year, month, d);
    return DisplayCountdown(
      countdown: daysBetween(now, nextDate),
      displayDate: nextDate,
    );
  }

  if (ann.repeat == Repeat.none) {
    return DisplayCountdown(countdown: 0, displayDate: now);
  }

  return DisplayCountdown(countdown: 0, displayDate: now);
}

// ===== Anniversary 扩展方法 =====

/// Anniversary 的日期计算扩展
extension AnniversaryDateExt on Anniversary {
  /// 获取下次发生的日期（优先使用缓存的 nextDate）
  DateTime get nextOccurrenceDate {
    if (nextDate != null) return parseISODate(nextDate!);
    return getNextOccurrence(this);
  }
}

/// 获取有效的下次纪念日日期
/// - 若 nextDate 缓存存在且未过期，返回缓存值
/// - 否则重新计算（适用于已过期需要显示下一年的场景）
DateTime getEffectiveNextDate(Anniversary ann) {
  final now = today();
  if (ann.nextDate != null) {
    final cached = parseISODate(ann.nextDate!);
    if (!cached.isBefore(now)) {
      return cached;
    }
  }
  return getNextOccurrence(ann);
}
