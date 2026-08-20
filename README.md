# 时忆 / TimeMemo

> 时间留存回忆，主打记录重要时刻

`time_memory` 是将 [memorial-day-app](https://reactjs.org) 从 React + TypeScript Web 应用改造而来的 Flutter 跨平台移动 App。

## 项目定位

记录重要时刻的纪念日 App：

- 支持阳历/农历双历法
- 自动计算倒计时、累计天数、按年/月重复
- 内置 4 套主题（暖色 / 简约 / 多彩 / 暗色）
- 内置 18 个中国传统节日
- JSON 格式的导入/导出，方便迁移到任意平台

## 功能特性

| 功能 | 说明 |
|---|---|
| 纪念日 | 名称、日期、类别、提醒、备注 |
| 双历法 | 阳历日期 / 农历日期，界面显示可切换 |
| 重复规则 | 按年 / 按月 / 不重复 |
| 跨月降级 | 月度重复遇到 2/30 时，自动落到 2/28/29 |
| 特殊日期 | 母亲节（5月第2周日）、父亲节（6月第3周日）、感恩节（11月第4周四） |
| 统计 | 已到来次数、距离下次天数 |
| 主题切换 | 4 套主题实时切换并持久化 |
| 数据导入导出 | JSON 格式与原 Web 版兼容 |

## 技术栈

- **Flutter 3.19+** / Dart 3.3+
- **状态管理**：`provider`
- **本地持久化**：`shared_preferences`
- **路径**：`path_provider`（导入/导出文件）
- **国际日期格式**：`intl`
- **农历算法**：自实现 `lib/utils/lunar_helper.dart`（不依赖第三方包）

## 目录结构

```
time_memory/
├── pubspec.yaml
├── analysis_options.yaml
├── PLATFORMS_SETUP.md
├── README.md
├── lib/
│   ├── main.dart                  # 入口
│   ├── app.dart                   # MaterialApp + MultiProvider
│   ├── models/
│   │   ├── anniversary.dart
│   │   ├── settings.dart
│   │   └── enums.dart
│   ├── data/
│   │   ├── seed_anniversaries.dart
│   │   └── seed_chinese_festivals.dart
│   ├── services/
│   │   ├── storage_service.dart
│   │   ├── import_service.dart
│   │   └── id_generator.dart
│   ├── providers/
│   │   ├── app_provider.dart
│   │   └── theme_controller.dart
│   ├── theme/
│   │   ├── tokens.dart
│   │   └── app_theme.dart
│   ├── utils/
│   │   ├── date_calculator.dart
│   │   └── lunar_helper.dart     # 自包含农历转换
│   ├── widgets/                   # 共享组件
│   │   ├── primitives.dart
│   │   ├── date_picker.dart
│   │   ├── bottom_nav.dart
│   │   ├── toast.dart
│   │   ├── nearest_hero.dart
│   │   └── timeline_view.dart (card_grid_view.dart / info_row.dart 同目录下)
│   └── screens/
│       ├── root_screen.dart
│       ├── home_screen.dart
│       ├── add_edit_screen.dart
│       ├── detail_screen.dart
│       ├── festivals_screen.dart
│       └── settings_screen.dart
└── test/
    ├── services/import_service_test.dart
    └── utils/
        ├── date_calculator_test.dart
        └── lunar_helper_test.dart
```

## 农历算法说明

`lib/utils/lunar_helper.dart` 是自包含的农历转换实现，不依赖任何第三方包。

实现要点：

- 使用 1900-2100 年的位编码信息表（17 bits 编码）
- 编码格式（以 `0x04bd8` 为例）：
  - bits 19-16：闰月大小（1=30 天, 0=29 天）
  - bits 15-4：12 个常规月大小月（bit 15=1月, bit 14=2月, ..., bit 4=12月）
  - bits 3-0：闰月月份（0=无闰月）
- 基线日期：公历 `1900-01-31` = 农历 `1900-01-01`
- 支持：`Solar.lunar`（阳历→农历）、`Lunar.solar`（农历→阳历）

API 与原 `src/lib/lunar.ts` 保持同名：

```dart
solarToLunarDisplay('2026-02-17')  // 丙午年 正月初一
solarToLunarShort('2026-02-17')    // 农历正月初一
lunarToSolarISO(2026, 1, 1)        // 2026-02-17
getLunarMonthDay('2026-02-17')     // (month: 1, day: 1)
```

## 支持的平台

`time_memory` 支持以下平台：

- **macOS**（桌面端）
- **iOS**（手机/平板）
- **Android**（手机/平板）

## 运行方式

### 1. 安装 Flutter SDK

> 参考 https://docs.flutter.dev/get-started/install

### 2. 安装依赖

```bash
cd time_memory
flutter pub get
```

### 3. 配置平台壳

参考 [`PLATFORMS_SETUP.md`](./PLATFORMS_SETUP.md) 生成 `macos/ ios/ android/` 目录：

```bash
flutter create --platforms=macos,ios,android .
```

### 4. 运行

```bash
# macOS
flutter run -d macos

# iOS Simulator
flutter run -d ios

# Android Emulator / 真机
flutter run -d android
```

### 5. 测试 & Lint

```bash
flutter test                # 单元测试
flutter analyze             # 代码静态分析
```

## 验证要点

以下功能已与原 Web 版逐项对应：

- [x] 4 个主屏幕（首页 / 节日 / 设置 / 详情 / 添加）
- [x] 阳历/农历、重复方式、分类、提醒、备注全字段可编辑
- [x] 4 套主题可即时切换并持久化
- [x] 倒计时、跨月降级、`dateRule`（母亲节等）计算与 Web 版一致
- [x] JSON 导出文件可被原 Web 版读取（共享 key 与结构）
- [x] 不触碰 `memorial-day-app/` 下任何文件

## 数据迁移

导出的 JSON 结构（与原 Web 版 100% 兼容）：

```json
{
  "anniversaries": [
    {
      "id": "ann-xxxxxxxx",
      "name": "恋爱纪念日",
      "date": "2021-05-20",
      "calendarType": "solar",
      "displayMode": "countdown",
      "category": "love",
      "repeat": "yearly",
      "reminder": false,
      "reminderDays": 0,
      "notes": "...",
      "createdAt": 1640000000000
    }
  ],
  "settings": {
    "theme": "warm",
    "notifications": { "enabled": false, "daysBefore": 0 },
    "defaultView": "timeline"
  },
  "exportedAt": "2025-01-01T00:00:00.000Z"
}
```

## License

MIT
