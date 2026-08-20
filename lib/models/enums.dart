// 纪念日 App 枚举与常量 —— 对应原 src/types.ts
// 历法类型 / 显示模式 / 分类 / 重复方式 / 主题

enum CalendarType {
  solar,
  lunar;

  static CalendarType fromString(String value) {
    switch (value) {
      case 'lunar':
        return CalendarType.lunar;
      case 'solar':
      default:
        return CalendarType.solar;
    }
  }

  String get value => name;

  String get label => this == CalendarType.solar ? '阳历' : '农历';
}

enum DisplayMode {
  countdown,
  total,
  both;

  static DisplayMode fromString(String value) {
    switch (value) {
      case 'countdown':
        return DisplayMode.countdown;
      case 'total':
        return DisplayMode.total;
      case 'both':
      default:
        return DisplayMode.both;
    }
  }

  String get value => name;
}

enum Category {
  love,
  birthday,
  festival,
  study,
  work,
  entertainment,
  other;

  static Category fromString(String value) {
    for (final c in Category.values) {
      if (c.name == value) return c;
    }
    return Category.other;
  }

  String get value => name;
}

class CategoryMeta {
  const CategoryMeta({required this.label, required this.icon});
  final String label;
  final String icon;
}

const Map<Category, CategoryMeta> kCategoryMeta = {
  Category.love: CategoryMeta(label: '恋爱', icon: 'heart'),
  Category.birthday: CategoryMeta(label: '生日', icon: 'cake'),
  Category.festival: CategoryMeta(label: '节日', icon: 'party-popper'),
  Category.study: CategoryMeta(label: '学习', icon: 'book-open'),
  Category.work: CategoryMeta(label: '工作', icon: 'briefcase'),
  Category.entertainment: CategoryMeta(label: '娱乐', icon: 'gamepad-2'),
  Category.other: CategoryMeta(label: '其他', icon: 'star'),
};

enum Repeat {
  yearly,
  monthly,
  none;

  static Repeat fromString(String value) {
    switch (value) {
      case 'monthly':
        return Repeat.monthly;
      case 'none':
        return Repeat.none;
      case 'yearly':
      default:
        return Repeat.yearly;
    }
  }

  String get value => name;
}

const Map<Repeat, String> kRepeatLabel = {
  Repeat.yearly: '每年',
  Repeat.monthly: '每月',
  Repeat.none: '不重复',
};

enum ThemeName {
  warm,
  minimal,
  colorful,
  dark;

  static ThemeName fromString(String value) {
    switch (value) {
      case 'minimal':
        return ThemeName.minimal;
      case 'colorful':
        return ThemeName.colorful;
      case 'dark':
        return ThemeName.dark;
      case 'warm':
      default:
        return ThemeName.warm;
    }
  }

  String get value => name;
}

enum AnniversaryStatus {
  active,
  expired;

  static AnniversaryStatus fromString(String value) {
    switch (value) {
      case 'expired':
        return AnniversaryStatus.expired;
      case 'active':
      default:
        return AnniversaryStatus.active;
    }
  }

  String get value => name;
}
