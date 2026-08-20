// 首页 / 详情页 Hero：PageView 翻页 + 内层 AnimatedSwitcher
// 背景装饰卡保留在 PageView 外层 Stack

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/anniversary.dart';
import '../models/enums.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';
import '../utils/app_strings.dart';
import '../utils/date_calculator.dart';
import '../utils/lunar_helper.dart';

class NearestHero extends StatefulWidget {
  const NearestHero({
    super.key,
    required this.items,
    required this.onTap,
  });

  final List<Anniversary> items;
  final ValueChanged<String> onTap;

  @override
  State<NearestHero> createState() => _NearestHeroState();
}

class _NearestHeroState extends State<NearestHero> {
  late PageController _pc;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _activeIndex = 0;
    _pc = PageController(viewportFraction: 0.94);
  }

  @override
  void didUpdateWidget(covariant NearestHero old) {
    super.didUpdateWidget(old);
    if (_activeIndex >= widget.items.length) {
      _activeIndex = 0;
      if (_pc.hasClients) _pc.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _onPageChanged(int i) {
    if (i != _activeIndex) {
      HapticFeedback.lightImpact();
    }
    setState(() => _activeIndex = i);
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    if (items.isEmpty) return const SizedBox.shrink();
    final isMultiple = items.length > 1;

    return Column(
      children: [
        SizedBox(
          height: 240,
          child: Stack(
            children: [
              // 背景装饰卡（L2/L3），保留堆叠卡片视觉风格
              if (isMultiple) ...[
                const _DecorCard(
                  offsetX: 32,
                  offsetY: 8,
                  scale: 0.94,
                ),
                const _DecorCard(
                  offsetX: 56,
                  offsetY: 16,
                  scale: 0.88,
                ),
              ],
              // PageView 主层
              PageView.builder(
                controller: _pc,
                itemCount: items.length,
                onPageChanged: _onPageChanged,
                itemBuilder: (_, i) {
                  final ann = items[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _HeroCard(
                      ann: ann,
                      index: i,
                      total: items.length,
                      isActive: i == _activeIndex,
                      onTap: () {
                        if (i == _activeIndex) widget.onTap(ann.id);
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        if (isMultiple)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < items.length; i++)
                  GestureDetector(
                    onTap: () {
                      _pc.animateToPage(
                        i,
                        duration: Duration(milliseconds: Spacing.animationNormal),
                        curve: Curves.easeOutCubic,
                      );
                    },
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: Spacing.animationNormal),
                      curve: Curves.easeOutCubic,
                      width: i == _activeIndex ? 20 : 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == _activeIndex
                            ? Theme.of(context).colorScheme.primary
                            : context.colors.border,
                        borderRadius: BorderRadius.circular(3),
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

/// 背景装饰卡（空容器，模拟原 L2/L3 堆叠视觉）
class _DecorCard extends StatelessWidget {
  const _DecorCard({
    required this.offsetX,
    required this.offsetY,
    required this.scale,
  });

  final double offsetX;
  final double offsetY;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Positioned(
      left: offsetX,
      right: 16,
      top: offsetY,
      height: 200,
      child: IgnorePointer(
        child: Transform.scale(
          scale: scale,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors.heroGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(ThemeTokens.radiusLg - 2),
            ),
          ),
        ),
      ),
    );
  }
}

/// 单张主 Hero 卡片
class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.ann,
    required this.index,
    required this.total,
    required this.isActive,
    required this.onTap,
  });

  final Anniversary ann;
  final int index;
  final int total;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final now = today();
    final nextDate = ann.nextDate != null
        ? parseISODate(ann.nextDate!)
        : getNextOccurrence(ann);
    final days = daysBetween(now, nextDate);
    final isToday = days == 0;
    final dc = DisplayCountdown(countdown: days, displayDate: nextDate);
    return GestureDetector(
      onTap: onTap,
        child: AnimatedScale(
        scale: isActive ? 1.0 : 0.96,
        duration: Duration(milliseconds: Spacing.animationNormal),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors.heroGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(ThemeTokens.radiusLg - 2),
          ),
          padding: const EdgeInsets.all(24),
          child: _HeroContent(ann: ann, dc: dc, index: index, total: total, isToday: isToday),
        ),
      ),
    );
  }
}

/// Hero 卡片内容 —— 各子组件独立包 AnimatedSwitcher，翻页时平滑过渡
class _HeroContent extends StatelessWidget {
  const _HeroContent({
    required this.ann,
    required this.dc,
    required this.index,
    required this.total,
    required this.isToday,
  });

  final Anniversary ann;
  final DisplayCountdown dc;
  final int index;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 顶部元信息行
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              isToday ? AppStrings.todayCountdown : '最近',
              style: TextStyle(fontSize: 13, color: colors.mutedForeground),
            ),
            if (total > 1 && !isToday) ...[
              const SizedBox(width: 8),
              Text(
                '${index + 1}/$total',
                style: TextStyle(fontSize: 13, color: colors.mutedForeground),
              ),
            ],
            const SizedBox(width: 8),
            AnimatedSwitcher(
              duration: Duration(milliseconds: Spacing.animationNormal),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: Container(
                key: ValueKey('cal-${ann.id}'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.heroOverlay,
                  borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
                ),
                child: Text(
                  ann.calendarType == CalendarType.solar ? '阳历' : '农历',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // 标题
        Center(
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: Spacing.animationNormal),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: isToday
                ? Text(
                    ann.name,
                    key: ValueKey('name-${ann.id}'),
                    style: GoogleFonts.notoSerifSc(
                      fontSize: 24,
                      fontWeight: FontWeight.w300,
                      color: theme.colorScheme.primary,
                    ),
                  )
                : Text(
                    ann.name,
                    key: ValueKey('name-${ann.id}'),
                    style: theme.textTheme.headlineMedium,
                  ),
          ),
        ),
        const SizedBox(height: 16),
        // 主指标：倒计时 / 总天数
        if (ann.displayMode == DisplayMode.countdown || getTotalDays(ann) == 0)
          Center(
            child: Column(
              children: [
                AnimatedSwitcher(
                  duration: Duration(milliseconds: Spacing.animationNormal),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: isToday
                      ? Text(
                          AppStrings.todayCountdown,
                          key: ValueKey('big-${ann.id}-today'),
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        )
                      : Text(
                          '${dc.countdown}',
                          key: ValueKey('big-${ann.id}-${dc.countdown}'),
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                ),
                Text(
                  isToday ? '' : '距下次纪念日',
                  style: TextStyle(fontSize: 13, color: colors.mutedForeground),
                ),
              ],
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    AnimatedSwitcher(
                      duration: Duration(milliseconds: Spacing.animationNormal),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: isToday
                          ? Text(
                              AppStrings.todayCountdown,
                              key: ValueKey('cd-${ann.id}-today'),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            )
                          : Text(
                              '${dc.countdown}',
                              key: ValueKey('cd-${ann.id}-${dc.countdown}'),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                    ),
                    Text(isToday ? '今日' : '距下次',
                        style:
                            TextStyle(fontSize: 13, color: colors.mutedForeground)),
                  ],
                ),
              ),
              Container(width: 1, height: 36, color: colors.border),
              Expanded(
                child: Column(
                  children: [
                    AnimatedSwitcher(
                      duration: Duration(milliseconds: Spacing.animationNormal),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: Text(
                        '${getTotalDays(ann)}',
                        key: ValueKey('total-${ann.id}-${getTotalDays(ann)}'),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    Text('总天数',
                        style:
                            TextStyle(fontSize: 13, color: colors.mutedForeground)),
                  ],
                ),
              ),
            ],
          ),
        // 主指标与底部日期行之间固定间距
        const SizedBox(height: 8),
        // 底部日期行
        if (ann.displayMode == DisplayMode.countdown || getTotalDays(ann) == 0)
          Center(
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: Spacing.animationNormal),
              child: Text(
                formatDateDisplay(toISODate(dc.displayDate), ann.calendarType),
                key: ValueKey('date-${ann.id}-${dc.displayDate}'),
                style: TextStyle(fontSize: 13, color: colors.mutedForeground),
              ),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: Spacing.animationNormal),
                  child: Text(
                    formatDateDisplay(toISODate(dc.displayDate), ann.calendarType),
                    key: ValueKey('date-next-${ann.id}-${dc.displayDate}'),
                    style: TextStyle(fontSize: 13, color: colors.mutedForeground),
                  ),
                ),
              ),
              Container(width: 1, height: 12, color: colors.border),
              Expanded(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: Spacing.animationNormal),
                  child: Text(
                    formatDateDisplay(ann.date, ann.calendarType),
                    key: ValueKey('date-orig-${ann.id}'),
                    style: TextStyle(fontSize: 13, color: colors.mutedForeground),
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
