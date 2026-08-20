// 时间轴组件 —— 首页与节日页面共享

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/anniversary.dart';
import '../models/enums.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';
import '../utils/app_strings.dart';
import '../utils/date_calculator.dart';
import '../utils/lunar_helper.dart';
import 'primitives.dart';

/// 按年份分组的时间轴列表
class TimelineByYear extends StatelessWidget {
  const TimelineByYear({
    super.key,
    required this.anniversaries,
    required this.onTap,
    this.showTotalDays = true,
    this.showCountdown = true,
  });
  final List<Anniversary> anniversaries;
  final ValueChanged<String> onTap;
  final bool showTotalDays;
  final bool showCountdown;

  @override
  Widget build(BuildContext context) {
    final groups = <int, List<Anniversary>>{};
    for (final a in anniversaries) {
      final y = getEffectiveNextDate(a).year;
      groups.putIfAbsent(y, () => []).add(a);
    }
    final years = groups.keys.toList()..sort();
    final currentYear = DateTime.now().year;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final year in years)
          TimelineYearGroup(
            year: year,
            currentYear: currentYear,
            items: groups[year]!,
            onTap: onTap,
            showTotalDays: showTotalDays,
            showCountdown: showCountdown,
          ),
      ],
    );
  }
}

/// 单个年份的时间轴分组
class TimelineYearGroup extends StatelessWidget {
  const TimelineYearGroup({
    super.key,
    required this.year,
    required this.currentYear,
    required this.items,
    required this.onTap,
    this.showTotalDays = true,
    this.showCountdown = true,
  });
  final int year;
  final int currentYear;
  final List<Anniversary> items;
  final ValueChanged<String> onTap;
  final bool showTotalDays;
  final bool showCountdown;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.yearBadgePaddingH,
                    vertical: Spacing.yearBadgePaddingV),
                decoration: BoxDecoration(
                  color: year == currentYear ? colors.primary50 : colors.muted,
                  borderRadius: BorderRadius.circular(Spacing.badgeRadius),
                ),
                child: Text(
                  '$year${AppStrings.yearUnit}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: year == currentYear
                        ? theme.colorScheme.primary
                        : colors.mutedForeground,
                  ),
                ),
              ),
              if (year == currentYear) ...[
                const SizedBox(width: Spacing.sm),
                Text(AppStrings.today,
                    style: TextStyle(fontSize: 12, color: colors.mutedForeground)),
              ],
            ],
          ),
          const SizedBox(height: Spacing.sm),
          for (final a in items)
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.sm),
              child: TimelineItem(ann: a, onTap: onTap, showTotalDays: showTotalDays, showCountdown: showCountdown),
            ),
        ],
      ),
    );
  }
}

/// 时间轴单行条目
class TimelineItem extends StatelessWidget {
  const TimelineItem({
    super.key,
    required this.ann,
    required this.onTap,
    this.showTotalDays = true,
    this.showCountdown = true,
  });
  final Anniversary ann;
  final ValueChanged<String> onTap;
  final bool showTotalDays;
  final bool showCountdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final now = today();
    final nextDate = getEffectiveNextDate(ann);
    final days = daysBetween(now, nextDate);
    final isToday = days == 0;

    final cardRadius = isToday ? ThemeTokens.radiusXxl : ThemeTokens.radiusMd;

    return InkWell(
      onTap: () => onTap(ann.id),
      borderRadius: BorderRadius.circular(cardRadius),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(cardRadius),
          child: isToday
              ? CustomPaint(
                  painter: DashedBorderPainter(
                    color: theme.colorScheme.primary,
                    strokeWidth: 1.5,
                    dashWidth: 4,
                    dashSpace: 3,
                    radius: ThemeTokens.radiusXxl,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(Spacing.cardPaddingSm),
                    child: _buildItemContent(context, isToday: true),
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.border),
                    borderRadius: BorderRadius.circular(cardRadius),
                  ),
                  padding: const EdgeInsets.all(Spacing.cardPaddingSm),
                  child: _buildItemContent(context, isToday: false),
                ),
        ),
      ),
    );
  }

  Widget _buildItemContent(BuildContext context, {required bool isToday}) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final now = today();
    final nextDate = getEffectiveNextDate(ann);
    final days = daysBetween(now, nextDate);
    final displayDate = nextDate;
    final isLunar = ann.calendarType == CalendarType.lunar;
    final shouldShowCountdown = showCountdown && ann.displayMode != DisplayMode.total;

    return Row(
      children: [
        SizedBox(
          width: 56,
          child: Column(
            children: [
              Text(
                '${displayDate.month.toString().padLeft(2, '0')}/${displayDate.day.toString().padLeft(2, '0')}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isToday ? theme.colorScheme.primary : null,
                ),
              ),
              if (isLunar)
                Text(AppStrings.lunar,
                    style: TextStyle(fontSize: 10, color: colors.mutedForeground)),
            ],
          ),
        ),
        TimelineLine(colors: colors),
        Expanded(
          child: Row(
            children: [
              Container(
                width: Spacing.categoryIconSize,
                height: Spacing.categoryIconSize,
                decoration: BoxDecoration(
                  color: colors.primary50,
                  shape: BoxShape.circle,
                ),
                child: Icon(iconForCategory(ann.category),
                    size: Spacing.iconMd, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isToday)
                      Text(
                        ann.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.notoSerifSc(
                          fontSize: 15,
                          fontWeight: FontWeight.w300,
                          color: theme.colorScheme.primary,
                        ),
                      )
                    else
                      Text(
                        ann.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                    Text(
                      '${formatDateDisplay(ann.date, ann.calendarType)}${showTotalDays && ann.displayMode != DisplayMode.countdown && getTotalDays(ann) > 0 ? ' · 总${getTotalDays(ann)}${AppStrings.dayUnit}' : ''}',
                      style:
                          TextStyle(fontSize: 12, color: colors.mutedForeground),
                    ),
                  ],
                ),
              ),
              if (shouldShowCountdown)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.badgePaddingH,
                      vertical: Spacing.badgePaddingV),
                  decoration: BoxDecoration(
                    color: colors.primary50,
                    borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
                  ),
                  child: isToday
                      ? Text(
                          AppStrings.todayCountdown,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.primary,
                          ),
                        )
                      : Text(
                          '$days${AppStrings.dayUnit}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 时间轴连接线
class TimelineLine extends StatelessWidget {
  const TimelineLine({super.key, required this.colors});
  final AppColorTokens colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 1,
            height: 28,
            margin: const EdgeInsets.only(top: 2),
            color: colors.border,
          ),
        ],
      ),
    );
  }
}
