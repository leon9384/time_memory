// 全局应用状态 —— 纪念日 CRUD + 设置 + 主题 + 导入/恢复

import 'package:flutter/foundation.dart';

import '../data/seed_anniversaries.dart';
import '../data/seed_chinese_festivals.dart';
import '../models/anniversary.dart';
import '../models/enums.dart' as em;
import '../models/settings.dart';
import '../services/id_generator.dart';
import '../services/import_service.dart';
import '../services/storage_service.dart';
import '../utils/date_calculator.dart';

class AppProvider extends ChangeNotifier {
  AppProvider(this._storage)
      : _anniversaries = _storage.loadAnniversaries(),
        _settings = _storage.loadSettings(),
        _festivals = _storage.loadFestivals();

  final StorageService _storage;

  List<Anniversary> _anniversaries;
  List<FestivalItem> _festivals;
  AppSettings _settings;

  List<Anniversary> get anniversaries => List.unmodifiable(_anniversaries);
  List<FestivalItem> get festivals => List.unmodifiable(_festivals);
  AppSettings get settings => _settings;

  // -------- Anniversary CRUD --------

  String addAnniversary({
    required String name,
    required String date,
    required em.CalendarType calendarType,
    required em.DisplayMode displayMode,
    required em.Category category,
    required em.Repeat repeat,
    required bool reminder,
    required int reminderDays,
    required String notes,
    DateRule? dateRule,
  }) {
    // 防御性去重：seed-* 永远只保留一份；用户自定义条目按 (name+date+calendarType) 去重
    final dupKey = '$name|$date|${calendarType.value}';
    final hasDup = _anniversaries.any((a) =>
        a.id.startsWith('seed-') && '${a.name}|${a.date}|${a.calendarType.value}' == dupKey);
    if (hasDup) {
      _storage.markOnboarded();
      return _anniversaries.firstWhere((a) => a.id.startsWith('seed-') &&
          '${a.name}|${a.date}|${a.calendarType.value}' == dupKey).id;
    }

    final id = generateAnniversaryId();
    final createdAt = DateTime.now().millisecondsSinceEpoch;

    // 创建临时对象用于计算 nextDate
    final tempAnn = Anniversary(
      id: id,
      name: name,
      date: date,
      calendarType: calendarType,
      displayMode: displayMode,
      category: category,
      repeat: repeat,
      reminder: reminder,
      reminderDays: reminderDays,
      notes: notes,
      createdAt: createdAt,
      dateRule: dateRule,
    );

    final nextDate = getNextOccurrenceISO(tempAnn);

    // 使用计算出的 nextDate 创建最终对象
    final ann = Anniversary(
      id: id,
      name: name,
      date: date,
      calendarType: calendarType,
      displayMode: displayMode,
      category: category,
      repeat: repeat,
      reminder: reminder,
      reminderDays: reminderDays,
      notes: notes,
      createdAt: createdAt,
      dateRule: dateRule,
      nextDate: nextDate,
    );

    _anniversaries = [..._anniversaries, ann];
    _storage.saveAnniversaries(_anniversaries);
    _storage.markOnboarded();
    notifyListeners();
    return id;
  }

  void updateAnniversary(
    String id, {
    String? name,
    String? date,
    em.CalendarType? calendarType,
    em.DisplayMode? displayMode,
    em.Category? category,
    em.Repeat? repeat,
    bool? reminder,
    int? reminderDays,
    String? notes,
    DateRule? dateRule,
  }) {
    _anniversaries = _anniversaries.map((a) {
      if (a.id != id) return a;
      final updated = a.copyWith(
        name: name,
        date: date,
        calendarType: calendarType,
        displayMode: displayMode,
        category: category,
        repeat: repeat,
        reminder: reminder,
        reminderDays: reminderDays,
        notes: notes,
        dateRule: dateRule,
      );
      return updated.copyWith(nextDate: getNextOccurrenceISO(updated));
    }).toList();
    _storage.saveAnniversaries(_anniversaries);
    notifyListeners();
  }

  void deleteAnniversary(String id) {
    _anniversaries = _anniversaries.where((a) => a.id != id).toList();
    _storage.saveAnniversaries(_anniversaries);
    notifyListeners();
  }

  /// 对所有纪念日执行过期检查,把符合条件的标记为 expired 并持久化
  void refreshExpiredStatus() {
    var changed = false;
    _anniversaries = _anniversaries.map((a) {
      if (a.status == em.AnniversaryStatus.expired) return a;
      if (isExpired(a)) {
        changed = true;
        return a.copyWith(status: em.AnniversaryStatus.expired);
      }
      return a;
    }).toList();
    if (changed) {
      _storage.saveAnniversaries(_anniversaries);
      notifyListeners();
    }
  }

  Anniversary? getAnniversary(String id) {
    for (final a in _anniversaries) {
      if (a.id == id) return a;
    }
    return null;
  }

  // -------- Settings --------

  void updateSettings(AppSettings next) {
    _settings = next;
    _storage.saveSettings(next);
    notifyListeners();
  }

  void setTheme(em.ThemeName theme) {
    updateSettings(_settings.copyWith(theme: theme));
  }

  void updateNotifications(NotificationSettings ns) {
    updateSettings(_settings.copyWith(notifications: ns));
  }

  void setDefaultView(ViewMode mode) {
    updateSettings(_settings.copyWith(defaultView: mode));
  }

  void setShowPastTab(bool value) {
    updateSettings(_settings.copyWith(showPastTab: value));
  }

  // -------- Import / Restore --------

  ({int added, int total}) importAnniversaries(
    ImportPayload payload,
    ImportMode mode,
  ) {
    if (mode == ImportMode.replace) {
      final total = payload.anniversaries.length;
      _anniversaries = List<Anniversary>.from(payload.anniversaries);
      _storage.saveAnniversaries(_anniversaries);
      if (payload.settings != null) {
        updateSettings(payload.settings!);
      }
      _storage.markOnboarded();
      notifyListeners();
      return (added: total, total: total);
    }

    final existing = _anniversaries.map((a) => a.id).toSet();
    final toAdd = payload.anniversaries
        .where((a) => !existing.contains(a.id))
        .toList();
    _anniversaries = [..._anniversaries, ...toAdd];
    _storage.saveAnniversaries(_anniversaries);
    if (payload.settings != null) {
      updateSettings(payload.settings!);
    }
    _storage.markOnboarded();
    notifyListeners();
    return (added: toAdd.length, total: _anniversaries.length);
  }

  void restoreSeedData() {
    _anniversaries = List<Anniversary>.from(kSeedAnniversaries);
    _storage.saveAnniversaries(_anniversaries);
    _storage.clearOnboarded();
    notifyListeners();
  }

  /// 清除用户数据
  void clearUserData() {
    _anniversaries = [];
    _storage.saveAnniversaries(_anniversaries);
    notifyListeners();
  }

  /// 重新校准节日数据
  void calibrateFestivals() {
    final currentYear = DateTime.now().year;

    // 先清空
    _festivals = [];
    _storage.saveFestivals(_festivals);

    // 再重新生成
    final items = generateFestivalItems(currentYear);
    _festivals = items;
    _storage.saveFestivals(_festivals);
    _storage.saveFestivalsVersion(currentYear);
    notifyListeners();
  }

  // -------- NextDate & Festivals --------

  /// 重新计算所有纪念日的 nextDate（启动时和年份变更时触发）
  void recalculateAllNextDates() {
    _anniversaries = _anniversaries.map((a) {
      return a.copyWith(nextDate: getNextOccurrenceISO(a));
    }).toList();
    _storage.saveAnniversaries(_anniversaries);
    notifyListeners();
  }

  /// 刷新节日数据（新的一年时自动触发）
  Future<void> refreshFestivalsIfNeeded() async {
    final currentYear = DateTime.now().year;
    final storedYear = _storage.loadFestivalsVersion();
    if (storedYear != currentYear || _festivals.isEmpty) {
      final items = generateFestivalItems(currentYear);
      _festivals = items;
      await _storage.saveFestivals(_festivals);
      await _storage.saveFestivalsVersion(currentYear);
      notifyListeners();
    }
  }

  /// 初始化节日数据（启动时调用）
  void initFestivals() {
    _festivals = _storage.loadFestivals();
    notifyListeners();
  }
}

enum ImportMode { merge, replace }
