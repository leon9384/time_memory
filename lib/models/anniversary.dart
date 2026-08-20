// 纪念日记录 —— 对应原 Anniversary 接口

import 'enums.dart';
import '../data/seed_chinese_festivals.dart';

/// 规则化日期定义（用于「X月第N个星期X」类型的节日）
class DateRule {
  const DateRule({
    required this.month,
    required this.weekOfMonth,
    required this.dayOfWeek,
  });

  /// 月份 1-12
  final int month;

  /// 第几个星期 1-5（-1 表示最后一个星期）
  final int weekOfMonth;

  /// 星期几 0-6（0=周日）
  final int dayOfWeek;

  factory DateRule.fromJson(Map<String, dynamic> json) => DateRule(
        month: (json['month'] as num).toInt(),
        weekOfMonth: (json['weekOfMonth'] as num).toInt(),
        dayOfWeek: (json['dayOfWeek'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'month': month,
        'weekOfMonth': weekOfMonth,
        'dayOfWeek': dayOfWeek,
      };
}

class Anniversary {
  Anniversary({
    required this.id,
    required this.name,
    required this.date,
    required this.calendarType,
    required this.displayMode,
    required this.category,
    required this.repeat,
    required this.reminder,
    required this.reminderDays,
    required this.notes,
    required this.createdAt,
    this.dateRule,
    this.status = AnniversaryStatus.active,
    this.nextDate,
  });

  final String id;
  final String name;

  /// ISO 日期 YYYY-MM-DD（始终为阳历，原始纪念日的阳历日期）
  final String date;

  final CalendarType calendarType;
  final DisplayMode displayMode;
  final Category category;
  final Repeat repeat;
  final bool reminder;
  final int reminderDays;
  final String notes;
  final int createdAt;
  final DateRule? dateRule;
  final AnniversaryStatus status;

  /// 下次发生的日期（ISO YYYY-MM-DD），预计算后缓存于此
  final String? nextDate;

  Anniversary copyWith({
    String? id,
    String? name,
    String? date,
    CalendarType? calendarType,
    DisplayMode? displayMode,
    Category? category,
    Repeat? repeat,
    bool? reminder,
    int? reminderDays,
    String? notes,
    int? createdAt,
    DateRule? dateRule,
    AnniversaryStatus? status,
    String? nextDate,
  }) =>
      Anniversary(
        id: id ?? this.id,
        name: name ?? this.name,
        date: date ?? this.date,
        calendarType: calendarType ?? this.calendarType,
        displayMode: displayMode ?? this.displayMode,
        category: category ?? this.category,
        repeat: repeat ?? this.repeat,
        reminder: reminder ?? this.reminder,
        reminderDays: reminderDays ?? this.reminderDays,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
        dateRule: dateRule ?? this.dateRule,
        status: status ?? this.status,
        nextDate: nextDate ?? this.nextDate,
      );

  factory Anniversary.fromJson(Map<String, dynamic> json) {
    final rule = json['dateRule'];
    final statusRaw = json['status'];
    final nextDateRaw = json['nextDate'];
    return Anniversary(
      id: json['id'] as String,
      name: json['name'] as String,
      date: json['date'] as String,
      calendarType: CalendarType.fromString(json['calendarType'] as String),
      displayMode: DisplayMode.fromString(json['displayMode'] as String),
      category: Category.fromString(json['category'] as String),
      repeat: Repeat.fromString(json['repeat'] as String),
      reminder: json['reminder'] as bool,
      reminderDays: (json['reminderDays'] as num).toInt(),
      notes: json['notes'] as String? ?? '',
      createdAt: (json['createdAt'] as num).toInt(),
      dateRule: rule == null
          ? null
          : DateRule.fromJson(Map<String, dynamic>.from(rule as Map)),
      status: statusRaw is String
          ? AnniversaryStatus.fromString(statusRaw)
          : AnniversaryStatus.active,
      nextDate: nextDateRaw as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'date': date,
        'calendarType': calendarType.value,
        'displayMode': displayMode.value,
        'category': category.value,
        'repeat': repeat.value,
        'reminder': reminder,
        'reminderDays': reminderDays,
        'notes': notes,
        'createdAt': createdAt,
        if (dateRule != null) 'dateRule': dateRule!.toJson(),
        'status': status.value,
        if (nextDate != null) 'nextDate': nextDate,
      };
}

/// 节日持久化条目（轻量模型，比 Anniversary 字段少很多）
class FestivalItem {
  const FestivalItem({
    required this.id,
    required this.name,
    required this.originalDate,
    required this.nextDate,
    required this.festivalTypes,
    required this.calendarType,
  });

  final String id;
  final String name;

  /// 原始日期（ISO YYYY-MM-DD），即节日在当年的实际日期
  final String originalDate;

  /// 下次发生的日期（ISO YYYY-MM-DD）
  final String nextDate;

  /// 用逗号拼接的 festivalTypes 字符串
  final String festivalTypes;

  /// 历法类型
  final CalendarType calendarType;

  factory FestivalItem.fromJson(Map<String, dynamic> json) => FestivalItem(
        id: json['id'] as String,
        name: json['name'] as String,
        originalDate: (json['originalDate'] as String?) ?? (json['nextDate'] as String?) ?? '2026-01-01',
        nextDate: json['nextDate'] as String,
        festivalTypes: json['festivalTypes'] as String,
        calendarType: CalendarType.fromString(json['calendarType'] as String? ?? 'solar'),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'originalDate': originalDate,
        'nextDate': nextDate,
        'festivalTypes': festivalTypes,
        'calendarType': calendarType.value,
      };

  List<FestivalTypes> get festivalTypesList {
    if (festivalTypes.isEmpty) return [];
    return festivalTypes
        .split(',')
        .map((s) => FestivalTypes.values.firstWhere(
              (e) => e.name == s,
              orElse: () => FestivalTypes.traditional,
            ))
        .toList();
  }
}
