// 数据导入校验 —— 复刻 validateImportPayload 逻辑
// 不做内容合并，由调用方按 merge / replace 模式应用

import '../models/anniversary.dart';
import '../models/settings.dart';

class ImportPayload {
  ImportPayload({
    required this.anniversaries,
    this.settings,
    this.exportedAt,
  });

  final List<Anniversary> anniversaries;
  final AppSettings? settings;
  final String? exportedAt;

  Map<String, dynamic> toJson() => {
        'anniversaries': anniversaries.map((a) => a.toJson()).toList(),
        if (settings != null) 'settings': settings!.toJson(),
        if (exportedAt != null) 'exportedAt': exportedAt,
      };

  factory ImportPayload.fromJson(Map<String, dynamic> json) =>
      ImportPayload(
        anniversaries: (json['anniversaries'] as List<dynamic>)
            .map((e) => Anniversary.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        settings: json['settings'] == null
            ? null
            : AppSettings.fromJson(
                Map<String, dynamic>.from(json['settings'] as Map),
              ),
        exportedAt: json['exportedAt'] as String?,
      );
}

sealed class ValidateResult {
  const ValidateResult();
}

class ValidateOk extends ValidateResult {
  const ValidateOk(this.data);
  final ImportPayload data;
}

class ValidateError extends ValidateResult {
  const ValidateError(this.error);
  final String error;
}

const _requiredAnnKeys = <String>[
  'id',
  'name',
  'date',
  'calendarType',
  'displayMode',
  'category',
  'repeat',
  'reminder',
  'reminderDays',
  'notes',
  'createdAt',
];

ValidateResult validateImportPayload(dynamic raw) {
  if (raw is! Map) {
    return const ValidateError('文件不是有效的 JSON 对象');
  }
  final list = raw['anniversaries'];
  if (list is! List) {
    return const ValidateError('缺少 anniversaries 数组');
  }

  for (var i = 0; i < list.length; i++) {
    final item = list[i];
    if (item is! Map) {
      return ValidateError('第 ${i + 1} 条记录不是对象');
    }
    for (final key in _requiredAnnKeys) {
      if (!item.containsKey(key)) {
        return ValidateError('第 ${i + 1} 条记录缺少字段 $key');
      }
    }
  }

  AppSettings? settings;
  final rawSettings = raw['settings'];
  if (rawSettings != null) {
    if (rawSettings is! Map) {
      return const ValidateError('settings 不是有效对象');
    }
    settings =
        AppSettings.fromJson(Map<String, dynamic>.from(rawSettings));
  }

  return ValidateOk(ImportPayload(
    anniversaries: list
        .map((e) => Anniversary.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    settings: settings,
    exportedAt: raw['exportedAt'] is String ? raw['exportedAt'] as String : null,
  ));
}
