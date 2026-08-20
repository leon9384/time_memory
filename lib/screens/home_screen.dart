// 首页 —— 纪念日 Hero + 统计 + 筛选 + 时间轴 / 卡片视图 + onboarding

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/seed_anniversaries.dart';
import '../models/anniversary.dart';
import '../models/enums.dart';
import '../models/settings.dart';
import '../providers/app_provider.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';
import '../utils/app_strings.dart';
import '../utils/date_calculator.dart';
import '../utils/lunar_helper.dart';
import '../widgets/anniversary_card.dart';
import '../widgets/anniversary_timeline.dart';
import '../widgets/nearest_hero.dart';
import '../widgets/primitives.dart';
import 'add_edit_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Category? _selectedCategory; // null = 全部
  late ViewMode _viewMode;

  @override
  void initState() {
    super.initState();
    _viewMode = context.read<AppProvider>().settings.defaultView;
    context.read<AppProvider>().refreshExpiredStatus();
  }

  List<Anniversary> _filteredSorted(List<Anniversary> source) {
    final list = _selectedCategory == null
        ? List<Anniversary>.from(source)
        : source.where((a) => a.category == _selectedCategory).toList();
    list.sort((a, b) {
      final aNext = getEffectiveNextDate(a);
      final bNext = getEffectiveNextDate(b);
      return daysBetween(today(), aNext) - daysBetween(today(), bNext);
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

  void _goAdd() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AddEditScreen(),
      ),
    );
  }

  void _seedFromEmpty() {
    final provider = context.read<AppProvider>();
    for (final s in kSeedAnniversaries) {
      provider.addAnniversary(
        name: s.name,
        date: s.date,
        calendarType: s.calendarType,
        displayMode: s.displayMode,
        category: s.category,
        repeat: s.repeat,
        reminder: s.reminder,
        reminderDays: s.reminderDays,
        notes: s.notes,
        dateRule: s.dateRule,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final items = provider.anniversaries;
    final storage = context.read<StorageService>();
    final onboarding = items.isEmpty && !storage.isOnboarded();

    if (items.isEmpty) {
      return _EmptyHome(onboarding: onboarding, onSeed: _seedFromEmpty, onAdd: _goAdd);
    }

    final activeItems = items
        .where((a) => a.status == AnniversaryStatus.active)
        .toList();
    final filtered = _filteredSorted(activeItems);
    final nearest = _computeNearest(activeItems); // 从所有使用中的纪念日中计算
    final totalCount = activeItems.length;
    final thisMonth = activeItems.where(isNextThisMonth).length;
    final theme = Theme.of(context);
    final colors = context.colors;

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
                    child: Text(AppStrings.homeTitle, style: theme.textTheme.headlineMedium),
                  ),
                ],
              ),
            ),
          ),
          if (nearest.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, Spacing.xs, Spacing.pagePadding, Spacing.sm),
                child: NearestHero(items: nearest, onTap: _goDetail),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, Spacing.xs, Spacing.pagePadding, Spacing.sm),
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
                    border: Border.all(color: colors.border),
                  ),
                  child: Center(
                    child: Text('暂无纪念日数据 请去添加',
                        style: TextStyle(fontSize: 14, color: colors.mutedForeground)),
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, Spacing.md, Spacing.pagePadding, Spacing.md),
              child: Row(
                children: [
                  Expanded(child: _StatCard(label: AppStrings.totalAnniversaries, value: '$totalCount')),
                  const SizedBox(width: Spacing.md),
                  Expanded(child: _StatCard(label: AppStrings.thisMonthAnniversaries, value: '$thisMonth')),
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
                    child: Text(AppStrings.allAnniversaries, style: theme.textTheme.titleMedium),
                  ),
                  ElevatedButton.icon(
                    onPressed: _goAdd,
                    icon: const Icon(Icons.add, size: Spacing.iconSm),
                    label: const Text(AppStrings.add),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.buttonPaddingH, vertical: Spacing.buttonPaddingV),
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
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
          if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text('暂无纪念日数据 请去添加',
                    style: TextStyle(fontSize: 13, color: colors.mutedForeground)),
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
                      itemBuilder: (context, i) => AnniversaryCard(ann: filtered[i], onTap: _goDetail),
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
                      showTotalDays: true,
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

  List<Anniversary> _computeNearest(List<Anniversary> items) {
    if (items.isEmpty) return const [];
    final now = today();
    final sorted = List<Anniversary>.from(items)
      ..sort((a, b) {
        final aNext = getEffectiveNextDate(a);
        final bNext = getEffectiveNextDate(b);
        return daysBetween(now, aNext) - daysBetween(now, bNext);
      });
    final firstNext = getEffectiveNextDate(sorted.first);
    final min = daysBetween(now, firstNext);
    return sorted.where((a) {
      final aNext = getEffectiveNextDate(a);
      return daysBetween(now, aNext) == min;
    }).toList();
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(Spacing.pagePadding),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                fontSize: Spacing.statValueSize,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              )),
          const SizedBox(height: Spacing.xs),
          Text(label,
              style: TextStyle(fontSize: Spacing.statLabelSize, color: colors.mutedForeground)),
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
    final theme = Theme.of(context);
    final colors = context.colors;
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

class _EmptyHome extends StatelessWidget {
  const _EmptyHome({required this.onboarding, required this.onSeed, required this.onAdd});
  final bool onboarding;
  final VoidCallback onSeed;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, Spacing.xxl, Spacing.pagePadding, Spacing.xl),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(AppStrings.homeTitle, style: theme.textTheme.headlineMedium),
                  ),
                ],
              ),
            ),
            const Spacer(),
            EmptyState(
              icon: Icons.calendar_month_outlined,
              title: onboarding ? AppStrings.welcomeTitle : AppStrings.noAnniversaries,
              hint: onboarding
                  ? AppStrings.onboardingHint
                  : AppStrings.emptyHint,
            ),
            if (onboarding) ...[
              const SizedBox(height: Spacing.xl),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onSeed,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: Spacing.buttonPaddingLargeV),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
                    ),
                  ),
                  child: const Text(AppStrings.startFromExample),
                ),
              ),
            ] else ...[
              const SizedBox(height: Spacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onAdd,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: Spacing.buttonPaddingLargeV),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
                    ),
                  ),
                  child: const Text(AppStrings.add),
                ),
              ),
            ],
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}
