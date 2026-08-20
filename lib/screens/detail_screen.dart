// 纪念日详情 —— 倒计时 Hero + 信息卡 + 编辑/删除

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/enums.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';
import '../utils/app_strings.dart';
import '../utils/date_calculator.dart';
import '../utils/lunar_helper.dart';
import '../widgets/primitives.dart';
import '../widgets/toast.dart';
import '../widgets/today_detail_view.dart';
import 'add_edit_screen.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final ann = provider.getAnniversary(id);
    if (ann == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(AppStrings.anniversaryNotFound, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: Spacing.sm),
              Text(AppStrings.mayBeDeleted,
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: Spacing.xl),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(AppStrings.backToHome),
              ),
            ],
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final colors = context.colors;
    final countdown = getCountdown(ann);
    final totalDays = getTotalDays(ann);
    final timesPassed = getTimesPassed(ann);
    final isLunar = ann.calendarType == CalendarType.lunar;
    final showCountdown = ann.displayMode != DisplayMode.total;
    final showTotal = ann.displayMode != DisplayMode.countdown;
    final nextResult = getNextOccurrenceResult(ann);
    final crossMonthHint = nextResult.crossMonthClamped
        ? AppStrings.crossMonthHint
            .replaceAll('{originalDay}', '${nextResult.originalDay}')
            .replaceAll('{day}', '${nextResult.date.day}')
        : null;

    if (isTodayArrival(ann)) {
      return TodayDetailView(ann: ann);
    }

    return PopScope(
      canPop: true,
      child: Scaffold(
        body: Column(
          children: [
            // Hero
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                Spacing.sm,
                MediaQuery.of(context).padding.top + Spacing.sm,
                Spacing.sm,
                Spacing.heroPaddingBottom,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors.heroGradient,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  // Top action bar: Back + Delete
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Container(
                          width: Spacing.heroBackButtonSize,
                          height: Spacing.heroBackButtonSize,
                          decoration: BoxDecoration(
                            color: colors.heroOverlay,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.arrow_back,
                              color: theme.colorScheme.primary, size: Spacing.iconXl),
                        ),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      IconButton(
                        icon: Container(
                          width: Spacing.heroBackButtonSize,
                          height: Spacing.heroBackButtonSize,
                          decoration: BoxDecoration(
                            color: colors.heroOverlay,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.delete_outline,
                              color: colors.error, size: Spacing.iconLg),
                        ),
                        onPressed: () async {
                          final ok = await ConfirmDialog.show(
                            context,
                            title: AppStrings.deleteAnniversary,
                            message: AppStrings.confirmDelete.replaceAll('{name}', ann.name),
                            confirmText: AppStrings.deleteConfirm,
                            danger: true,
                          );
                          if (ok) {
                            provider.deleteAnniversary(ann.id);
                            ToastManager.instance.show(AppStrings.anniversaryDeleted);
                            if (context.mounted) Navigator.of(context).pop();
                          }
                        },
                      ),
                    ],
                  ),
                  // Countdown content
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.pagePadding),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: Spacing.badgePaddingH, vertical: 2),
                          decoration: BoxDecoration(
                            color: colors.heroOverlay,
                            borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
                          ),
                          child: Text(
                            isLunar ? AppStrings.lunar : AppStrings.solar,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: Spacing.sm),
                        Text('距离 ${ann.name}',
                            style: TextStyle(fontSize: 13, color: colors.mutedForeground)),
                        const SizedBox(height: Spacing.xs),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${showCountdown ? countdown : totalDays}',
                              style: TextStyle(
                                fontSize: Spacing.countdownLarge,
                                fontWeight: FontWeight.w700,
                                height: 1,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            Text(
                              AppStrings.dayUnit,
                              style: TextStyle(
                                fontSize: Spacing.countdownUnit,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Spacing.sm),
                        Text(
                          formatDateFull(ann.date),
                          style: TextStyle(fontSize: 13, color: colors.mutedForeground),
                        ),
                        if (showTotal) ...[
                          const SizedBox(height: Spacing.xs),
                          Center(
                            child: Text(
                              '${AppStrings.totalDays} $totalDays ${AppStrings.dayUnit}',
                              style: TextStyle(fontSize: 13, color: colors.mutedForeground),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Info card
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.pagePadding, 0, Spacing.pagePadding, Spacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Transform.translate(
                      offset: const Offset(0, Spacing.heroCardOffset),
                      child: Container(
                        padding: const EdgeInsets.all(Spacing.cardPaddingLg),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(ThemeTokens.radiusLg - 2),
                          boxShadow: [
                            BoxShadow(
                              color: colors.shadowLow,
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(AppStrings.anniversaryInfo, style: theme.textTheme.titleMedium),
                            const SizedBox(height: Spacing.sm),
                            Container(height: 1, color: colors.border),
                            const SizedBox(height: Spacing.sm),
                            InfoRow(label: AppStrings.anniversaryName, value: ann.name),
                            InfoRow(
                              label: isLunar ? AppStrings.lunarDate : AppStrings.solarDate,
                              value: formatDateDisplay(ann.date, ann.calendarType),
                              hint: crossMonthHint,
                            ),
                            InfoRow(
                              label: AppStrings.calendar,
                              badge: isLunar ? AppStrings.lunar : AppStrings.solar,
                            ),
                            InfoRow(
                              label: AppStrings.category,
                              badge: kCategoryMeta[ann.category]!.label,
                            ),
                            InfoRow(label: AppStrings.repeatLabel, value: kRepeatLabel[ann.repeat]!),
                            InfoRow(label: AppStrings.timesPassed, value: '$timesPassed ${AppStrings.timesUnit}'),
                            if (ann.notes.isNotEmpty) InfoRow(label: AppStrings.notes, value: ann.notes),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: Spacing.xl),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AddEditScreen(editId: ann.id),
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text(AppStrings.edit),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: Spacing.buttonPaddingLargeV),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
