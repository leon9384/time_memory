// iOS 风格「年 / 月 / 日」三滚轮日期选择器
//
// 公历模式直接按公历年月取数;农历模式按 lunar_helper 取数(含闰月),
// 选中后转回阳历 DateTime 通过 Navigator.pop 回弹。
//
// 设计要点:
// 1. CupertinoPicker 把 children 包成 ListWheelChildListDelegate,
//    rebuild 时 ListWheelScrollView 自动重算 childCount 与总高度,
//    children 长度变化(29 ↔ 30、12 ↰ 13)不需要 Key。
// 2. controller 在 initState 创建一次,setState 内只 jumpToItem
//    把滚轮位置跳到合法 index,绝不 dispose+new(否则
//    scrollController 替换触发 ScrollUpdateNotification,死循环)。
// 3. jumpToItem 同步派发 onSelectedItemChanged —— _programmaticScroll
//    同步守卫在同帧内可靠,setState 完成后置回 false 即可。

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../utils/lunar_helper.dart';

const _kSolarMonthNames = [
  '1月', '2月', '3月', '4月', '5月', '6月',
  '7月', '8月', '9月', '10月', '11月', '12月',
];

const _kLunarMonthNames = [
  '正月', '二月', '三月', '四月', '五月', '六月',
  '七月', '八月', '九月', '十月', '冬月', '腊月',
];

class DatePickerDialog extends StatefulWidget {
  const DatePickerDialog({
    super.key,
    required this.initialDate,
    required this.calendarType,
  });

  final DateTime initialDate;
  final CalendarType calendarType;

  @override
  State<DatePickerDialog> createState() => _DatePickerDialogState();
}

class _DatePickerDialogState extends State<DatePickerDialog> {
  late int _year;
  late int _month; // 公历 1-12;农历 1-12 或负数表示闰月
  late int _day; // 公历 1-31;农历 1-30
  late final FixedExtentScrollController _yearCtrl;
  late final FixedExtentScrollController _monthCtrl;
  late final FixedExtentScrollController _dayCtrl;
  bool _programmaticScroll = false;

  static const int _yearRangePast = 100;
  static const int _yearRangeFuture = 20;

  int get _firstYear => DateTime.now().year - _yearRangePast;
  int get _yearSpan => _yearRangePast + _yearRangeFuture + 1;

  @override
  void initState() {
    super.initState();
    final init = widget.initialDate;
    final isLunar = widget.calendarType == CalendarType.lunar;
    if (isLunar) {
      final l = Solar.fromDate(init).lunar;
      _year = l.year;
      _month = l.month; // 负数表示闰月
      _day = l.day;
    } else {
      _year = init.year;
      _month = init.month;
      _day = init.day;
    }
    _yearCtrl = FixedExtentScrollController(
      initialItem: (_year - _firstYear).clamp(0, _yearSpan - 1),
    );
    _monthCtrl =
        FixedExtentScrollController(initialItem: _initialMonthIdx());
    _dayCtrl = FixedExtentScrollController(
      initialItem: (_day - 1).clamp(0, _maxDay() - 1),
    );
  }

  @override
  void dispose() {
    _yearCtrl.dispose();
    _monthCtrl.dispose();
    _dayCtrl.dispose();
    super.dispose();
  }

  int _initialMonthIdx() {
    if (!_isLunar) return _month - 1;
    return _month < 0 ? 12 + (_month.abs() - 1) : _month - 1;
  }

  int _monthCount() {
    if (!_isLunar) return _kSolarMonthNames.length;
    return _kLunarMonthNames.length + (leapMonthOf(_year) > 0 ? 1 : 0);
  }

  int _maxDay() {
    if (_isLunar) {
      if (_month < 0) return daysOfLunarLeapMonth(_year);
      return daysOfLunarMonth(_year, _month.abs());
    }
    final next = DateTime(_year, _month + 1, 1);
    return next.subtract(const Duration(days: 1)).day;
  }

  bool get _isLunar => widget.calendarType == CalendarType.lunar;

  void _onYearChanged(int i) {
    if (_programmaticScroll) return;
    _programmaticScroll = true;
    setState(() {
      _year = _firstYear + i;
      _monthCtrl.jumpToItem(
          _initialMonthIdx().clamp(0, _monthCount() - 1));
      _clampDay();
      _dayCtrl.jumpToItem((_day - 1).clamp(0, _maxDay() - 1));
    });
    _programmaticScroll = false;
  }

  void _onMonthChanged(int i) {
    if (_programmaticScroll) return;
    _programmaticScroll = true;
    setState(() {
      _month = _isLunar && i >= 12 ? -(i - 11) : i + 1;
      _clampDay();
      _dayCtrl.jumpToItem((_day - 1).clamp(0, _maxDay() - 1));
    });
    _programmaticScroll = false;
  }

  void _onDayChanged(int i) {
    if (_programmaticScroll) return;
    setState(() => _day = i + 1);
  }

  void _clampDay() {
    final max = _maxDay();
    if (_day > max) _day = max;
  }

  void _confirm() {
    final DateTime picked;
    if (_isLunar) {
      final s = Lunar.fromYmd(_year, _month, _day).solar;
      picked = DateTime(s.year, s.month, s.day);
    } else {
      picked = DateTime(_year, _month, _day);
    }
    Navigator.of(context).pop(picked);
  }

  Widget _buildWheel({
    required List<String> labels,
    required FixedExtentScrollController controller,
    required ValueChanged<int> onChanged,
    required int initialIndex,
  }) {
    final colors = context.colors;
    return CupertinoPicker(
      scrollController: controller,
      itemExtent: 36,
      useMagnifier: true,
      magnification: 1.15,
      onSelectedItemChanged: onChanged,
      children: [
        for (var i = 0; i < labels.length; i++)
          Center(
            child: Text(
              labels[i],
              style: TextStyle(
                fontSize: 16,
                fontWeight: i == initialIndex
                    ? FontWeight.w600
                    : FontWeight.normal,
                color: i == initialIndex
                    ? Theme.of(context).colorScheme.primary
                    : colors.mutedForeground,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final leap = _isLunar ? leapMonthOf(_year) : 0;
    final years = [for (var y = _firstYear; y < _firstYear + _yearSpan; y++) y];
    final monthLabels = _isLunar
        ? <String>[
            ..._kLunarMonthNames,
            if (leap > 0) '闰${_kLunarMonthNames[leap - 1]}',
          ]
        : _kSolarMonthNames;
    final maxDay = _maxDay();
    final dayLabels = _isLunar
        ? [
            for (var d = 1; d <= maxDay; d++)
              Lunar.fromYmd(_year, _month, d).dayInChinese,
          ]
        : [for (var d = 1; d <= maxDay; d++) '$d'];

    return Dialog(
      backgroundColor: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
      ),
      child: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              alignment: Alignment.center,
              child: Text(
                _hint(),
                style: TextStyle(
                  fontSize: 14,
                  color: colors.mutedForeground,
                ),
              ),
            ),
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  Expanded(
                    child: _buildWheel(
                      labels: years.map((y) => '$y年').toList(),
                      controller: _yearCtrl,
                      onChanged: _onYearChanged,
                      initialIndex: _year - _firstYear,
                    ),
                  ),
                  Expanded(
                    child: _buildWheel(
                      labels: monthLabels,
                      controller: _monthCtrl,
                      onChanged: _onMonthChanged,
                      initialIndex: _initialMonthIdx(),
                    ),
                  ),
                  Expanded(
                    child: _buildWheel(
                      labels: dayLabels,
                      controller: _dayCtrl,
                      onChanged: _onDayChanged,
                      initialIndex: _day - 1,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 10),
                      backgroundColor: colors.muted,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(ThemeTokens.radiusFull),
                      ),
                    ),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _confirm,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(ThemeTokens.radiusFull),
                      ),
                    ),
                    child: const Text('确定'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _hint() {
    if (_isLunar) {
      // 显示当前农历年月日对应的阳历日期
      try {
        final s = Lunar.fromYmd(_year, _month, _day).solar;
        return '${s.year}年${s.month}月${s.day}日';
      } catch (_) {
        return '';
      }
    } else {
      try {
        final l = Solar.fromYmd(_year, _month, _day).lunar;
        final m = l.month.abs();
        final mName = (m >= 1 && m <= 12) ? _kLunarMonthNames[m - 1] : '';
        return '农历 ${l.isLeap ? '闰' : ''}$mName${l.dayInChinese}';
      } catch (_) {
        return '农历';
      }
    }
  }
}

/// 显示 DatePicker 弹窗并返回所选日期(取消返回 null)
Future<DateTime?> showAppDatePicker(
  BuildContext context, {
  required DateTime initialDate,
  required CalendarType calendarType,
}) {
  return showDialog<DateTime>(
    context: context,
    barrierColor: Colors.black54,
    builder: (_) => DatePickerDialog(
      initialDate: initialDate,
      calendarType: calendarType,
    ),
  );
}