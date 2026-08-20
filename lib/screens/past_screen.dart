// 过往页面 —— 展示已过期的不重复纪念日

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/anniversary.dart';
import '../models/enums.dart';
import '../models/settings.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';
import '../utils/app_strings.dart';
import '../utils/date_calculator.dart';
import '../widgets/anniversary_timeline.dart';
import '../widgets/primitives.dart';
import 'detail_screen.dart';

class PastScreen extends StatefulWidget {
  const PastScreen({super.key});

  @override
  State<PastScreen> createState() => _PastScreenState();
}

class _PastScreenState extends State<PastScreen> {
  Category? _selectedCategory;
  late ViewMode _viewMode;

  @override
  void initState() {
    super.initState();
    _viewMode = context.read<AppProvider>().settings.defaultView;
  }

  List<Anniversary> _getExpiredItems(List<Anniversary> source) {
    final now = today();
    return source.where((a) {
      if (a.repeat != Repeat.none) return false;
      if (a.status != AnniversaryStatus.active) return false;
      final effectiveDate = getEffectiveNextDate(a);
      return effectiveDate.isBefore(now) ||
             daysBetween(now, effectiveDate) < 0;
    }).toList();
  }

  List<Anniversary> _filteredSorted(List<Anniversary> source) {
    final list = _selectedCategory == null
        ? List<Anniversary>.from(source)
        : source.where((a) => a.category == _selectedCategory).toList();
    list.sort((a, b) {
      final aDate = getEffectiveNextDate(a);
      final bDate = getEffectiveNextDate(b);
      return bDate.compareTo(aDate);
    });
    return list;
  }

  void _goDetail(String id) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(id: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final items = provider.anniversaries;
    final theme = Theme.of(context);
    final colors = context.colors;

    final expiredItems = _getExpiredItems(items);
    final filtered = _filteredSorted(expiredItems);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, Spacing.md, Spacing.pagePadding, Spacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(AppStrings.pastTitle, style: theme.textTheme.headlineMedium),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, Spacing.xs, Spacing.pagePadding, Spacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '已过期 ${expiredItems.length} 条',
                      style: TextStyle(fontSize: 13, color: colors.mutedForeground),
                    ),
                  ),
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
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, Spacing.xs, Spacing.pagePadding, Spacing.md),
              child: _CategoryFilter(
                selected: _selectedCategory,
                onChanged: (c) => setState(() => _selectedCategory = c),
              ),
            ),
          ),
          if (expiredItems.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: EmptyState(
                  icon: Icons.history,
                  title: AppStrings.noPastAnniversaries,
                  hint: AppStrings.noPastAnniversariesHint,
                ),
              ),
            )
          else if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  '该分类下暂无数据',
                  style: TextStyle(fontSize: 13, color: colors.mutedForeground),
                ),
              ),
            )
          else if (_viewMode == ViewMode.card)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, 0, Spacing.pagePadding, Spacing.xl),
                child: Column(
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: Spacing.gridMainSpacing,
                        crossAxisSpacing: Spacing.gridCrossSpacing,
                        childAspectRatio: 0.95,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) => _PastAnniversaryCard(
                        ann: filtered[i],
                        onTap: _goDetail,
                      ),
                    ),
                    const EndOfListHint(),
                  ],
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, 0, Spacing.pagePadding, Spacing.xl),
                child: Column(
                  children: [
                    TimelineByYear(
                      anniversaries: filtered,
                      onTap: _goDetail,
                      showTotalDays: false,
                      showCountdown: false,
                    ),
                    const EndOfListHint(),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({required this.selected, required this.onChanged});
  final Category? selected;
  final ValueChanged<Category?> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = <({Category? value, String label, IconData icon})>[
      (value: null, label: AppStrings.all, icon: Icons.grid_view_rounded),
      ...Category.values.map(
        (c) => (value: c, label: kCategoryMeta[c]!.label, icon: iconForCategory(c)),
      ),
    ];

    return SizedBox(
      height: 40,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final option in options)
              Padding(
                padding: const EdgeInsets.only(right: Spacing.sm),
                child: _CategoryChip(
                  label: option.label,
                  icon: option.icon,
                  isSelected: selected == option.value,
                  onTap: () => onChanged(option.value),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.chipPaddingH, vertical: Spacing.chipPaddingV),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.primary : colors.muted,
            borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: Spacing.iconMd,
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : colors.mutedForeground,
              ),
              const SizedBox(width: Spacing.chipIconGap),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : colors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 过往页面专用的纪念日卡片，不显示倒计时和总天数
class _PastAnniversaryCard extends StatelessWidget {
  const _PastAnniversaryCard({
    required this.ann,
    required this.onTap,
  });

  final Anniversary ann;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final isLunar = ann.calendarType == CalendarType.lunar;

    return InkWell(
      onTap: () => onTap(ann.id),
      borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
          border: Border.all(color: colors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colors.primary50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(iconForCategory(ann.category),
                        size: Spacing.iconMd, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: Text(
                      ann.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.md),
              Text(
                ann.date,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: colors.mutedForeground,
                ),
              ),
              if (isLunar) ...[
                const SizedBox(height: Spacing.xs),
                Text(
                  AppStrings.lunar,
                  style: TextStyle(fontSize: 12, color: colors.mutedForeground),
                ),
              ],
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.badgePaddingH,
                  vertical: Spacing.badgePaddingV,
                ),
                decoration: BoxDecoration(
                  color: colors.muted,
                  borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
                ),
                child: Text(
                  kCategoryMeta[ann.category]!.label,
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
