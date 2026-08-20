// 节日页面 —— 中国法定/传统/国际节日

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/seed_chinese_festivals.dart';
import '../models/anniversary.dart';
import '../models/enums.dart';
import '../models/settings.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';
import '../utils/app_strings.dart';
import '../utils/date_calculator.dart';
import '../utils/lunar_helper.dart';
import '../widgets/anniversary_card.dart';
import '../widgets/anniversary_timeline.dart';
import '../widgets/primitives.dart';

class FestivalsScreen extends StatefulWidget {
  const FestivalsScreen({super.key});

  @override
  State<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends State<FestivalsScreen> {
  FestivalFilter _filter = FestivalFilter.all;
  late ViewMode _viewMode;

  @override
  void initState() {
    super.initState();
    _viewMode = context.read<AppProvider>().settings.defaultView;
  }

  /// 将 FestivalItem 转换为 Anniversary（用于统一渲染）
  Anniversary _asAnniversary(FestivalItem f) {
    return Anniversary(
      id: f.id,
      name: f.name,
      date: f.originalDate,
      calendarType: f.calendarType,
      displayMode: DisplayMode.both,
      category: Category.festival,
      repeat: Repeat.yearly,
      reminder: false,
      reminderDays: 0,
      notes: '',
      createdAt: 0,
      nextDate: f.nextDate,
    );
  }

  List<Anniversary> _filteredSorted(List<FestivalItem> source) {
    if (source.isEmpty) return [];
    final want = _filter == FestivalFilter.legal
        ? FestivalTypes.legal
        : _filter == FestivalFilter.traditional
            ? FestivalTypes.traditional
            : _filter == FestivalFilter.international
                ? FestivalTypes.international
                : null;

    final filtered = want == null
        ? source.toList()
        : source.where((f) => f.festivalTypesList.contains(want)).toList();

    // 先转换为 Anniversary 再排序，以便 nextDate 过期时能通过 originalDate 重算
    final now = today();
    final result = filtered.map(_asAnniversary).toList();
    result.sort((a, b) {
      // nextDate 未过期则直接使用；已过期则重新计算下次日期
      DateTime effectiveDate(Anniversary ann) {
        return (ann.nextDate != null &&
                !parseISODate(ann.nextDate!).isBefore(now))
            ? parseISODate(ann.nextDate!)
            : getNextOccurrence(ann);
      }

      final aDate = effectiveDate(a);
      final bDate = effectiveDate(b);
      return daysBetween(now, aDate) - daysBetween(now, bDate);
    });
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final provider = context.watch<AppProvider>();
    final festivalItems = provider.festivals;
    final filtered = _filteredSorted(festivalItems);
    final totalCount = festivalItems.length;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, Spacing.md, Spacing.pagePadding, Spacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: Text(AppStrings.festival, style: theme.textTheme.headlineMedium),
                ),
                Text('共 $totalCount 个节日',
                    style: TextStyle(fontSize: 13, color: colors.mutedForeground)),
                const SizedBox(width: Spacing.sm),
                IconButton(
                  icon: Icon(_viewMode == ViewMode.list
                      ? Icons.grid_view_rounded
                      : Icons.list_rounded),
                  color: colors.mutedForeground,
                  onPressed: () => setState(() {
                    _viewMode = _viewMode == ViewMode.list ? ViewMode.card : ViewMode.list;
                  }),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.pagePadding),
              scrollDirection: Axis.horizontal,
              children: [
                for (final opt in [
                  (FestivalFilter.all, AppStrings.allFestivals, Icons.calendar_view_month),
                  (FestivalFilter.legal, AppStrings.legalFestivals, Icons.shield_outlined),
                  (FestivalFilter.traditional, AppStrings.traditionalFestivals, Icons.celebration_outlined),
                  (FestivalFilter.international, AppStrings.intlFestivals, Icons.public),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: Spacing.sm),
                    child: _FilterChip(
                      icon: opt.$3,
                      label: opt.$2,
                      active: _filter == opt.$1,
                      onTap: () => setState(() => _filter = opt.$1),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text('暂无节日',
                        style: TextStyle(fontSize: 13, color: colors.mutedForeground)),
                  )
                : _viewMode == ViewMode.card
                    ? SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, Spacing.sm, Spacing.pagePadding, Spacing.xl),
                          child: Column(
                            children: [
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: Spacing.md,
                                  crossAxisSpacing: Spacing.md,
                                  childAspectRatio: 0.95,
                                ),
                                itemCount: filtered.length,
                                itemBuilder: (context, i) => AnniversaryCard(
                                  ann: filtered[i],
                                  onTap: (_) {},
                                  hideTotal: true,
                                ),
                              ),
                              const EndOfListHint(),
                            ],
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, Spacing.sm, Spacing.pagePadding, Spacing.xl),
                          child: Column(
                            children: [
                              TimelineByYear(
                                anniversaries: filtered,
                                onTap: (_) {},
                                showTotalDays: false,
                              ),
                              const EndOfListHint(),
                            ],
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.chipPaddingH, vertical: Spacing.chipPaddingV),
        decoration: BoxDecoration(
          color: active ? theme.colorScheme.primary : theme.cardColor,
          borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
          border: Border.all(color: active ? theme.colorScheme.primary : colors.border),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: Spacing.iconSm,
                color: active ? theme.colorScheme.onPrimary : colors.mutedForeground),
            const SizedBox(width: Spacing.xs),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: active ? theme.colorScheme.onPrimary : colors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
