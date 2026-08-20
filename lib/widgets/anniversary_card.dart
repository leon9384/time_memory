// 纪念日卡片组件 —— 首页与节日页面共享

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

/// 自适应天数字号，确保不同位数（1-4位）都能完整显示
class _CountdownDisplay extends StatelessWidget {
  const _CountdownDisplay({required this.days, this.isToday = false});

  final int days;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    if (isToday) {
      return Text(
        AppStrings.todayCountdown,
        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: theme.colorScheme.primary),
      );
    }

    final digits = days.abs().toString().length;
    final fontSize = digits >= 4 ? Spacing.countdownDigits4 : digits >= 3 ? Spacing.countdownDigits3 : Spacing.countdownDigits2;
    final prefix = days < 0 ? '已过' : '距下次';

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(prefix, style: TextStyle(fontSize: 11, color: colors.mutedForeground)),
        Text('$days', style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
        Text(AppStrings.dayUnit, style: TextStyle(fontSize: 11, color: colors.mutedForeground)),
      ],
    );
  }
}

IconData _iconForCategory(Category c) {
  switch (c) {
    case Category.love:
      return Icons.favorite;
    case Category.birthday:
      return Icons.cake;
    case Category.festival:
      return Icons.celebration;
    case Category.study:
      return Icons.menu_book;
    case Category.work:
      return Icons.work;
    case Category.entertainment:
      return Icons.sports_esports;
    case Category.other:
      return Icons.star;
  }
}

class AnniversaryCard extends StatelessWidget {
  const AnniversaryCard({
    super.key,
    required this.ann,
    required this.onTap,
    this.hideTotal = false,
  });
  final Anniversary ann;
  final ValueChanged<String> onTap;
  final bool hideTotal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final now = today();
    // 如果 nextDate 存在且未过期，使用它；否则重新计算
    final nextDate = (ann.nextDate != null)
        ? (!parseISODate(ann.nextDate!).isBefore(now)
            ? parseISODate(ann.nextDate!)
            : getNextOccurrence(ann))
        : getNextOccurrence(ann);
    final days = daysBetween(now, nextDate);
    final displayDate = nextDate;
    final isLunar = ann.calendarType == CalendarType.lunar;
    final isToday = days == 0;
    final showCountdown = ann.displayMode != DisplayMode.total;
    final originalSolarDate = parseISODate(ann.date);
    final originalDateText = ann.calendarType == CalendarType.solar
        ? '${originalSolarDate.year}年${originalSolarDate.month}月${originalSolarDate.day}日'
        : (() {
            final l = getLunarInfo(originalSolarDate);
            final leap = l.isLeapMonth ? '闰' : '';
            return '${l.year}年$leap${l.monthName}${l.dayName}';
          })();

    final cardRadius = isToday ? ThemeTokens.radiusXxl : ThemeTokens.radiusMd;

    return InkWell(
      onTap: () => onTap(ann.id),
      borderRadius: BorderRadius.circular(cardRadius),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(cardRadius),
        ),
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
                  child: _buildCardContent(context, isToday: true),
                ),
              )
            : Container(
                decoration: BoxDecoration(
                  border: Border.all(color: colors.border),
                  borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
                ),
                padding: const EdgeInsets.all(Spacing.cardPaddingSm),
                child: _buildCardContent(context, isToday: false),
              ),
      ),
    );
  }

  Widget _buildCardContent(BuildContext context, {required bool isToday}) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final now = today();
    // 如果 nextDate 存在且未过期，使用它；否则重新计算
    final nextDate = (ann.nextDate != null)
        ? (!parseISODate(ann.nextDate!).isBefore(now)
            ? parseISODate(ann.nextDate!)
            : getNextOccurrence(ann))
        : getNextOccurrence(ann);
    final days = daysBetween(now, nextDate);
    final displayDate = nextDate;
    final isLunar = ann.calendarType == CalendarType.lunar;
    final showCountdown = ann.displayMode != DisplayMode.total;
    final originalSolarDate = parseISODate(ann.date);
    final originalDateText = ann.calendarType == CalendarType.solar
        ? '${originalSolarDate.year}年${originalSolarDate.month}月${originalSolarDate.day}日'
        : (() {
            final l = getLunarInfo(originalSolarDate);
            final leap = l.isLeapMonth ? '闰' : '';
            return '${l.year}年$leap${l.monthName}${l.dayName}';
          })();

    return Column(
      crossAxisAlignment: isToday ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        // 顶部：图标
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              width: Spacing.categoryIconSm,
              height: Spacing.categoryIconSm,
              decoration: BoxDecoration(
                color: colors.primary50,
                shape: BoxShape.circle,
              ),
              child: Icon(iconForCategory(ann.category),
                  size: Spacing.iconMd, color: theme.colorScheme.primary),
            ),
          ],
        ),
        const SizedBox(height: Spacing.xs),
        // 名称居中 + 分隔线
        Column(
          children: [
            Center(
              child: Text(
                ann.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: isToday
                    ? GoogleFonts.notoSerifSc(
                        fontSize: 16, fontWeight: FontWeight.w300,
                        color: theme.colorScheme.primary,
                      )
                    : const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 6),
            Container(height: 1.0, color: colors.border),
          ],
        ),
        const SizedBox(height: Spacing.md),
        if (showCountdown)
          _CountdownDisplay(days: days, isToday: isToday)
        else
          const SizedBox.shrink(),
        const SizedBox(height: Spacing.xs),
        if (ann.displayMode == DisplayMode.countdown || getTotalDays(ann) == 0)
          Center(
            child: Text(
              originalDateText,
              style: TextStyle(fontSize: 12, color: colors.mutedForeground),
            ),
          )
        else
          LayoutBuilder(
            builder: (ctx, constraints) {
              final dateText = isLunar
                  ? '${getLunarMonthName(originalSolarDate)}${getLunarDayName(originalSolarDate)}'
                  : '${displayDate.month.toString().padLeft(2, '0')}月${displayDate.day.toString().padLeft(2, '0')}日';
              final style = TextStyle(fontSize: 12, color: colors.mutedForeground);

              if (hideTotal) {
                return Center(child: Text(originalDateText, style: style));
              }

              final totalText = '总${getTotalDays(ann)}${AppStrings.dayUnit}';
              final singleText = '$dateText · $totalText';

              final singlePainter = TextPainter(
                text: TextSpan(text: singleText, style: style),
                textDirection: TextDirection.ltr,
                maxLines: 1,
              )..layout(maxWidth: constraints.maxWidth);

              final fits = !singlePainter.didExceedMaxLines &&
                  singlePainter.width <= constraints.maxWidth;

              if (fits) {
                return Center(child: Text(singleText, style: style));
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(child: Text(dateText, style: style)),
                  const SizedBox(height: 2),
                  Center(child: Text(totalText, style: style)),
                ],
              );
            },
          ),
      ],
    );
  }
}
