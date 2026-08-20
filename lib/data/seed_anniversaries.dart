// 用户纪念日种子数据 —— 对应原 SEED_ANNIVERSARIES

import '../models/anniversary.dart';
import '../models/enums.dart';

/// 稳定 createdAt 基准：2024-01-01 00:00:00 UTC
final DateTime _stableBase =
    DateTime.utc(2024, 1, 1, 0, 0, 0);

int _stable(int offsetMs) => _stableBase.millisecondsSinceEpoch + offsetMs;

final List<Anniversary> kSeedAnniversaries = [
  Anniversary(
    id: 'seed-1',
    name: '第一次旅行',
    date: '2024-11-11',
    calendarType: CalendarType.solar,
    displayMode: DisplayMode.both,
    category: Category.love,
    repeat: Repeat.yearly,
    reminder: true,
    reminderDays: 3,
    notes: '海边的第一次旅行，记忆犹新。',
    createdAt: _stable(0),
  ),
  Anniversary(
    id: 'seed-2',
    name: '结婚纪念日',
    date: '2023-10-01',
    calendarType: CalendarType.solar,
    displayMode: DisplayMode.both,
    category: Category.love,
    repeat: Repeat.yearly,
    reminder: true,
    reminderDays: 7,
    notes: '',
    createdAt: _stable(60 * 1000),
  ),
  Anniversary(
    id: 'seed-3',
    name: '认识纪念日',
    date: '2020-10-14',
    calendarType: CalendarType.solar,
    displayMode: DisplayMode.both,
    category: Category.love,
    repeat: Repeat.yearly,
    reminder: true,
    reminderDays: 3,
    notes: '',
    createdAt: _stable(120 * 1000),
  ),
  Anniversary(
    id: 'seed-4',
    name: '恋爱纪念日',
    date: '2024-03-15',
    calendarType: CalendarType.solar,
    displayMode: DisplayMode.both,
    category: Category.love,
    repeat: Repeat.yearly,
    reminder: true,
    reminderDays: 3,
    notes: '',
    createdAt: _stable(180 * 1000),
  ),
  Anniversary(
    id: 'seed-5',
    name: '她的生日',
    date: '2016-06-09',
    calendarType: CalendarType.lunar,
    displayMode: DisplayMode.both,
    category: Category.birthday,
    repeat: Repeat.yearly,
    reminder: true,
    reminderDays: 14,
    notes: '记得提前准备礼物。',
    createdAt: _stable(240 * 1000),
  ),
  Anniversary(
    id: 'seed-6',
    name: '领证纪念日',
    date: '2023-10-01',
    calendarType: CalendarType.solar,
    displayMode: DisplayMode.both,
    category: Category.love,
    repeat: Repeat.yearly,
    reminder: true,
    reminderDays: 3,
    notes: '',
    createdAt: _stable(300 * 1000),
  ),
  Anniversary(
    id: 'seed-7',
    name: '求婚纪念日',
    date: '2023-10-01',
    calendarType: CalendarType.solar,
    displayMode: DisplayMode.both,
    category: Category.love,
    repeat: Repeat.yearly,
    reminder: true,
    reminderDays: 3,
    notes: '',
    createdAt: _stable(360 * 1000),
  ),
];
