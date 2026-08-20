// 应用设置 —— 对应原 Settings 接口

import 'enums.dart';

class NotificationSettings {
  const NotificationSettings({this.systemNotification = true});

  final bool systemNotification;

  NotificationSettings copyWith({bool? systemNotification}) =>
      NotificationSettings(
        systemNotification: systemNotification ?? this.systemNotification,
      );

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      NotificationSettings(
        systemNotification: json['systemNotification'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {'systemNotification': systemNotification};
}

class AppSettings {
  const AppSettings({
    this.theme = ThemeName.warm,
    this.notifications = const NotificationSettings(),
    this.defaultView = ViewMode.list,
    this.showPastTab = false,
  });

  final ThemeName theme;
  final NotificationSettings notifications;
  final ViewMode defaultView;
  final bool showPastTab;

  AppSettings copyWith({
    ThemeName? theme,
    NotificationSettings? notifications,
    ViewMode? defaultView,
    bool? showPastTab,
  }) =>
      AppSettings(
        theme: theme ?? this.theme,
        notifications: notifications ?? this.notifications,
        defaultView: defaultView ?? this.defaultView,
        showPastTab: showPastTab ?? this.showPastTab,
      );

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final notif = json['notifications'];
    return AppSettings(
      theme: ThemeName.fromString(json['theme'] as String? ?? 'warm'),
      notifications: notif == null
          ? const NotificationSettings()
          : NotificationSettings.fromJson(
              Map<String, dynamic>.from(notif as Map),
            ),
      defaultView: json['defaultView'] == 'card'
          ? ViewMode.card
          : ViewMode.list,
      showPastTab: json['showPastTab'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'theme': theme.value,
        'notifications': notifications.toJson(),
        'defaultView': defaultView == ViewMode.card ? 'card' : 'list',
        'showPastTab': showPastTab,
      };
}

/// 列表/卡片视图模式（与原 defaultView 同义，仅 UI 层使用）
enum ViewMode {
  list,
  card;

  String get value => name;
}
