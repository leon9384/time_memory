// 添加 / 编辑纪念日表单 —— 阳历/农历 + 跨月降级预览 + 提醒开关

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/anniversary.dart';
import '../models/enums.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';
import '../utils/app_strings.dart';
import '../utils/date_calculator.dart';
import '../utils/lunar_helper.dart';
import '../widgets/date_picker.dart';
import '../widgets/primitives.dart';
import '../widgets/toast.dart';
import 'detail_screen.dart';

class AddEditScreen extends StatefulWidget {
  const AddEditScreen({super.key, this.editId});

  final String? editId;

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _notesCtrl;
  late String _solarDate;
  late CalendarType _calendarType;
  late DisplayMode _displayMode;
  late Category _category;
  late Repeat _repeat;
  late bool _reminder;
  late int _reminderDays;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _notesCtrl = TextEditingController();
    _solarDate = toISODate(DateTime.now());
    _calendarType = CalendarType.solar;
    _displayMode = DisplayMode.both;
    _category = Category.love;
    _repeat = Repeat.yearly;
    _reminder = true;
    _reminderDays = 3;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.editId != null && _nameCtrl.text.isEmpty) {
      final editing = context.read<AppProvider>().getAnniversary(widget.editId!);
      if (editing != null) {
        _nameCtrl.text = editing.name;
        _notesCtrl.text = editing.notes;
        _solarDate = editing.date;
        _calendarType = editing.calendarType;
        _displayMode = editing.displayMode;
        _category = editing.category;
        _repeat = editing.repeat;
        _reminder = editing.reminder;
        _reminderDays = editing.reminderDays;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String _formatDateForField() {
    if (_calendarType == CalendarType.lunar) {
      return solarToLunarShort(_solarDate);
    }
    final d = parseISODate(_solarDate);
    return '${d.year}${AppStrings.yearMonthDay}${d.month}${AppStrings.monthDay}${d.day}${AppStrings.day}';
  }

  String? _crossMonthPreview() {
    if (_calendarType != CalendarType.solar || _repeat != Repeat.monthly) {
      return null;
    }
    final probe = Anniversary(
      id: 'probe',
      name: 'probe',
      date: _solarDate,
      calendarType: CalendarType.solar,
      displayMode: DisplayMode.countdown,
      category: Category.other,
      repeat: Repeat.monthly,
      reminder: false,
      reminderDays: 0,
      notes: '',
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    final r = getNextOccurrenceResult(probe);
    if (!r.crossMonthClamped) return null;
    final t = today();
    final targetMonth = DateTime(t.year, t.month + 1, 1);
    final monthLabel = '${targetMonth.month} 月';
    return '原始日期「${r.originalDay} 日」在 $monthLabel 不存在，将以 ${r.date.day} 日触发';
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ToastManager.instance.show(AppStrings.pleaseEnterName, type: ToastType.error);
      return;
    }
    final provider = context.read<AppProvider>();
    if (widget.editId != null) {
      provider.updateAnniversary(
        widget.editId!,
        name: name,
        date: _solarDate,
        calendarType: _calendarType,
        displayMode: _displayMode,
        category: _category,
        repeat: _repeat,
        reminder: _reminder,
        reminderDays: _reminderDays,
        notes: _notesCtrl.text.trim(),
      );
      ToastManager.instance.show(AppStrings.anniveraryUpdated);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DetailScreen(id: widget.editId!),
        ),
      );
    } else {
      final id = provider.addAnniversary(
        name: name,
        date: _solarDate,
        calendarType: _calendarType,
        displayMode: _displayMode,
        category: _category,
        repeat: _repeat,
        reminder: _reminder,
        reminderDays: _reminderDays,
        notes: _notesCtrl.text.trim(),
      );
      ToastManager.instance.show(AppStrings.anniveraryAdded);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DetailScreen(id: id),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final editing = widget.editId != null;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(editing ? AppStrings.editAnniversary : AppStrings.addAnniversary),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Spacing.pagePadding),
          children: [
            _SectionCard(
              title: AppStrings.anniversaryName,
              child: TextField(
                controller: _nameCtrl,
                maxLength: 30,
                decoration: const InputDecoration(
                  hintText: AppStrings.nameHint,
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(height: Spacing.md),
            _SectionCard(
              title: AppStrings.date,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: SegmentedControl<CalendarType>(
                      size: SegmentedSize.sm,
                      value: _calendarType,
                      onChanged: (v) => setState(() => _calendarType = v),
                      segments: const [
                        (value: CalendarType.solar, label: AppStrings.solar),
                        (value: CalendarType.lunar, label: AppStrings.lunar),
                      ],
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  InkWell(
                    onTap: () async {
                      final picked = await showAppDatePicker(
                        context,
                        initialDate: parseISODate(_solarDate),
                        calendarType: _calendarType,
                      );
                      if (picked != null) {
                        setState(() => _solarDate = toISODate(picked));
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_formatDateForField()),
                          const Icon(Icons.calendar_today_outlined, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Spacing.md),
            _SectionCard(
              title: AppStrings.repeat,
              child: SegmentedControl<Repeat>(
                equal: true,
                value: _repeat,
                onChanged: (v) {
                  setState(() {
                    _repeat = v;
                    if (v == Repeat.none) {
                      _displayMode = DisplayMode.countdown;
                    } else if (_displayMode == DisplayMode.countdown) {
                      _displayMode = DisplayMode.both;
                    }
                  });
                },
                segments: const [
                  (value: Repeat.yearly, label: AppStrings.yearly),
                  (value: Repeat.monthly, label: AppStrings.monthly),
                  (value: Repeat.none, label: AppStrings.noRepeat),
                ],
              ),
            ),
            const SizedBox(height: Spacing.md),
            _SectionCard(
              title: AppStrings.category,
              child: Row(
                children: [
                  for (final c in Category.values) ...[
                    if (c != Category.values.first)
                      const SizedBox(width: Spacing.sm),
                    Expanded(
                      flex: 1,
                      child: CategoryChip(
                        label: kCategoryMeta[c]!.label,
                        selected: _category == c,
                        onTap: () => setState(() => _category = c),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Spacing.md),
            _SectionCard(
              title: AppStrings.reminder,
              child: Column(
                children: [
                  SwitchRow(
                    title: AppStrings.enableReminder,
                    value: _reminder,
                    onChanged: (v) => setState(() => _reminder = v),
                  ),
                  if (_reminder)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.cardPaddingSm),
                      child: Row(
                        children: [
                          const Text(AppStrings.advanceReminder),
                          const SizedBox(width: Spacing.sm),
                          Expanded(
                            child: ReminderDaysSelect(
                              value: _reminderDays,
                              onChanged: (v) => setState(() => _reminderDays = v),
                            ),
                          ),
                          const SizedBox(width: Spacing.sm),
                          const Text(AppStrings.reminderUnit),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Spacing.md),
            _SectionCard(
              title: AppStrings.notes,
              child: TextField(
                controller: _notesCtrl,
                maxLength: 200,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: AppStrings.notesHint,
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(height: Spacing.md),
            ElevatedButton(
              onPressed: _save,
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(Spacing.pagePadding),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(ThemeTokens.radiusLg - 2),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: colors.mutedForeground)),
          const SizedBox(height: Spacing.md),
          child,
        ],
      ),
    );
  }
}
