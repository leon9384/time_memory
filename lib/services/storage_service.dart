// localStorage 持久化（shared_preferences）+ 稳定种子 + onboarding 标记
// 沿用 Web 版 key（md_anniversaries_v1 / md_settings_v1 / md_onboarded_v1）保证 JSON 互通

import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_anniversaries.dart';
import '../models/enums.dart' as em;
import '../models/anniversary.dart';
import '../data/seed_chinese_festivals.dart' show FestivalTypes;
import '../models/settings.dart';

class StorageKeys {
  static const String anniversaries = 'md_anniversaries_v1';
  static const String settings = 'md_settings_v1';
  static const String onboarded = 'md_onboarded_v1';
  static const String festivals = 'md_festivals_v1';
  static const String festivalsVersion = 'md_festivals_version_v1';
}

const AppSettings kDefaultSettings = AppSettings();

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // ---- Anniversaries ----

  List<Anniversary> loadAnniversaries() {
    final raw = _prefs.getString(StorageKeys.anniversaries);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        return decoded
            .map((e) => Anniversary.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (_) {
        // 持久化损坏：清掉、重新灌种子并标记 onboarding
        _prefs.remove(StorageKeys.anniversaries);
      }
    }
    // 首次启动 / 受损回退：灌入种子并立即落地（保证后续启动幂等）
    _markOnboarded();
    final seeded = List<Anniversary>.from(kSeedAnniversaries);
    // best-effort: 立刻把种子写入持久层，避免内存与磁盘不一致
    _prefs.setString(
      StorageKeys.anniversaries,
      jsonEncode(seeded.map((e) => e.toJson()).toList()),
    );
    return seeded;
  }

  Future<void> saveAnniversaries(List<Anniversary> list) async {
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await _prefs.setString(StorageKeys.anniversaries, encoded);
  }

  // ---- Settings ----

  AppSettings loadSettings() {
    final raw = _prefs.getString(StorageKeys.settings);
    if (raw == null) return kDefaultSettings;
    try {
      final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      return AppSettings.fromJson(map);
    } catch (_) {
      return kDefaultSettings;
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(StorageKeys.settings, jsonEncode(settings.toJson()));
  }

  // ---- Onboarding ----

  bool _readOnboarded() => _prefs.getString(StorageKeys.onboarded) == '1';

  void _markOnboarded() {
    // 首次启动灌入种子时同步标记（best-effort，无须 await）
    _prefs.setString(StorageKeys.onboarded, '1');
  }

  bool isOnboarded() => _readOnboarded();

  Future<void> markOnboarded() async {
    await _prefs.setString(StorageKeys.onboarded, '1');
  }

  Future<void> clearOnboarded() async {
    await _prefs.remove(StorageKeys.onboarded);
  }

  // ---- Festivals ----

  List<FestivalItem> loadFestivals() {
    final raw = _prefs.getString(StorageKeys.festivals);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final festivals = decoded
          .map((e) => FestivalItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      // 数据迁移：如果传统节日缺少 calendarType，修正为 lunar
      bool needsMigration = false;
      final migrated = festivals.map((f) {
        if (f.festivalTypesList.contains(FestivalTypes.traditional) &&
            f.calendarType == em.CalendarType.solar) {
          needsMigration = true;
          return FestivalItem(
            id: f.id,
            name: f.name,
            originalDate: f.originalDate,
            nextDate: f.nextDate,
            festivalTypes: f.festivalTypes,
            calendarType: em.CalendarType.lunar,
          );
        }
        return f;
      }).toList();

      // 如果有迁移，重新保存
      if (needsMigration) {
        _prefs.setString(
          StorageKeys.festivals,
          jsonEncode(migrated.map((e) => e.toJson()).toList()),
        );
      }

      return migrated;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveFestivals(List<FestivalItem> list) async {
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await _prefs.setString(StorageKeys.festivals, encoded);
  }

  int loadFestivalsVersion() => _prefs.getInt(StorageKeys.festivalsVersion) ?? 0;

  Future<void> saveFestivalsVersion(int year) async {
    await _prefs.setInt(StorageKeys.festivalsVersion, year);
  }
}
